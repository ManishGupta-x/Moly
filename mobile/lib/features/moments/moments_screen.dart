import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/appearance.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';
import '../../shared/components/live_time.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/my_moment.dart';
import '../../shared/components/names.dart';
import '../../shared/components/needs_partner.dart';
import '../../shared/components/sections.dart';
import 'own_moment_screen.dart';

/// Every moment, and how long it lasts. Opening this or choosing something never shares by itself.
class MomentsScreen extends ConsumerStatefulWidget {
  const MomentsScreen({this.kind, super.key});

  /// Already chosen, when coming from a favourite.
  final StatusKind? kind;

  @override
  ConsumerState<MomentsScreen> createState() => _MomentsScreenState();
}

class _MomentsScreenState extends ConsumerState<MomentsScreen> {
  late Moment? _kind = widget.kind;

  /// Just made, and chosen since. How it gets to Home is said once.
  OwnMoment? _made;
  final _madeTile = GlobalKey();
  Duration? _duration;
  bool _custom = false;
  final _minutes = TextEditingController();
  final _bar = GlobalKey();
  final _times = <int, GlobalKey>{};

  static const _short = [15, 30, 45, 60, 90];
  static const _long = [30, 60, 120, 240, 480];

  @override
  void dispose() {
    _minutes.dispose();
    super.dispose();
  }

  Duration _usual(Moment kind) => ref.read(appearanceProvider).usual(kind);

  /// Null while the custom field holds nothing the server would take.
  Duration? get _chosen {
    if (!_custom) return _duration ?? _usual(_kind!);
    final minutes = int.tryParse(_minutes.text);
    return minutes == null || minutes < shortestMoment.inMinutes || minutes > longestMoment.inMinutes
        ? null
        : Duration(minutes: minutes);
  }

  void _select(Moment? kind) => setState(() {
    _kind = kind;
    _made = null;
    _duration = null;
    _custom = false;
  });

  /// Makes a moment of one's own, or changes one. It is chosen straight away, ready to be shared.
  Future<void> _name([OwnMoment? before]) async {
    final own = await nameMoment(context, before);
    if (!mounted) return;
    if (own == null) {
      if (before != null && !ref.read(ownMomentsProvider).contains(before)) _select(null); // deleted
      return;
    }
    if (own == before) return;
    _select(own);
    if (before == null) setState(() => _made = own);
    _uncover(() => _madeTile.currentContext);
  }

  void _choose(Moment kind, BuildContext tile) {
    _select(kind);
    _uncover(() => tile.mounted ? tile : null);
  }

  /// Brings the usual time into view, and the chosen moment out from under the card with the button.
  void _uncover(BuildContext? Function() where) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tile = mounted ? where() : null;
      if (tile == null) return;
      final usual = _times[_usual(_kind!).inMinutes]?.currentContext;
      if (usual != null) unawaited(Scrollable.ensureVisible(usual, alignment: 0.5));
      // On a low screen the button may cover what was just chosen.
      Rect? place(BuildContext? part) => switch (part?.findRenderObject()) {
        final RenderBox box when box.hasSize => box.localToGlobal(Offset.zero) & box.size,
        _ => null,
      };
      final (chosen, bar) = (place(tile), place(_bar.currentContext));
      if (chosen == null || bar == null || chosen.bottom <= bar.top - 8) return;
      final page = Scrollable.of(tile).position;
      final to = min(page.pixels + chosen.bottom - bar.top + 8, page.maxScrollExtent);
      if (MediaQuery.disableAnimationsOf(context)) return page.jumpTo(to);
      unawaited(page.animateTo(to, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic));
    });
  }

  Future<void> _share() async {
    final (kind, duration) = (_kind!, _chosen!);
    if (!await mayReplace(context, ref, kind, always: true) || !mounted) return;
    final shared = await attempt(context, ref, () => ref.read(molyProvider.notifier).share(kind, duration: duration));
    if (shared && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final pair = ref.watch(molyProvider).pair;
    if (pair == null) return const Scaffold();
    final kind = _kind;
    final usual = kind == null ? null : _usual(kind);
    final own = ref.watch(ownMomentsProvider);
    final choices = kind == null
        ? const <int>{}
        : ({...(kind.usual > const Duration(minutes: 60) ? _long : _short), usual!.inMinutes}.toList()..sort());
    return MolyPage(
      title: s.momentsTitle,
      bar: kind == null
          ? null
          : FloatingBar(
              key: _bar,
              child: ListenableBuilder(
                listenable: _minutes,
                builder: (context, _) {
                  final chosen = _chosen;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_made != null) _pinHint(s),
                      _timesRow(s, choices, usual!),
                      if (_custom)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, MolyTokens.spaceXs, 4, MolyTokens.spaceSm),
                          child: TextField(
                            key: const ValueKey('custom-minutes'),
                            controller: _minutes,
                            autofocus: true,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            decoration: InputDecoration(labelText: s.customMinutes, fillColor: _quiet(context).plain),
                          ),
                        ),
                      if (chosen != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: MolyTokens.spaceSm),
                          child: LiveLabel(
                            key: ValueKey(chosen),
                            (context, now) => s.visibleTo(clockTime(context, now.add(chosen)), pair.partner.nickname),
                            lasts: (now) => Duration(seconds: 60 - now.second),
                            style: context.text.labelSmall,
                            align: TextAlign.center,
                          ),
                        ),
                      MolyButton(
                        s.share,
                        key: const ValueKey('share'),
                        onPressed: pair.paused || chosen == null ? null : _share,
                      ),
                    ],
                  );
                },
              ),
            ),
      children: [
        if (pair.paused) MolyPanel(child: Text(s.pausedBanner)),
        const MyMoment(brief: true),
        for (final group in MomentGroup.values)
          if (pair.kinds.where((k) => k.group == group).toList() case final kinds when kinds.isNotEmpty) ...[
            MolyHeading(groupName(s, group)),
            TileGrid(
              perRow: 5, // so that all of them stay in sight above the bar
              children: [
                for (final option in kinds)
                  Builder(
                    builder: (tile) => MomentTile(
                      key: ValueKey('moment-${option.wire}'),
                      kind: option,
                      label: option.action(s),
                      selected: option == kind,
                      onTap: pair.paused ? null : () => _choose(option, tile),
                    ),
                  ),
              ],
            ),
          ],
        if (pair.takesOwn) ...[
          MolyHeading(s.ownTitle),
          TileGrid(
            perRow: 5,
            children: [
              for (final option in own)
                Builder(
                  key: option == kind ? _madeTile : null,
                  builder: (tile) => MomentTile(
                    key: ValueKey('moment-${option.id}'),
                    kind: option,
                    label: option.title,
                    selected: option == kind,
                    onTap: pair.paused ? null : () => _choose(option, tile),
                    onEdit: () => _name(option),
                  ),
                ),
              if (own.length < Appearance.mostOwn) NewMomentTile(key: const ValueKey('own-new'), onTap: _name),
            ],
          ),
          if (_made != null) const SizedBox(height: 56), // for the line that is on the bar now
        ],
      ],
    );
  }

  Widget _pinHint(Strings s) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(12, 0, MolyTokens.spaceXs, MolyTokens.spaceXs),
    child: Row(
      spacing: MolyTokens.spaceSm,
      children: [
        Icon(Icons.push_pin_rounded, size: 18, color: context.colors.primary),
        Expanded(child: Text(s.ownMade, style: context.text.labelSmall)),
        TextButton(
          key: const ValueKey('own-pin'),
          style: TextButton.styleFrom(textStyle: buttonFont(14)),
          onPressed: () => context.go('/personalize?shortcuts=${DateTime.now().millisecondsSinceEpoch}'),
          child: Text(s.personalizeOpen),
        ),
      ],
    ),
  );

  /// What lies on the bar and shouldn't look like a button of its own.
  Color _quiet(BuildContext context) => Color.lerp(context.colors.surface, context.moly.glow, 0.45)!;

  /// All durations in one row, so that nothing has to be scrolled to reach them.
  Widget _timesRow(Strings s, Iterable<int> choices, Duration usual) {
    Widget chip(Widget label, {required bool selected, required VoidCallback onSelected, Key? key, String? tooltip}) =>
        ChoiceChip(
          key: key,
          // All at least as wide as what can be tapped, or the gaps between them would differ.
          label: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 31),
            child: Center(widthFactor: 1, heightFactor: 1, child: label),
          ),
          tooltip: tooltip,
          selected: selected,
          onSelected: (_) => setState(onSelected),
          labelStyle: context.text.labelMedium!.copyWith(
            fontWeight: FontWeight.w600,
            color: selected ? context.colors.onPrimary : context.colors.onSurface,
          ),
          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.all(5),
          color: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? context.moly.fill : _quiet(context),
          ),
        );
    return Semantics(
      label: s.howLong,
      container: true,
      explicitChildNodes: true,
      child: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 5,
            children: [
              for (final minutes in choices)
                KeyedSubtree(
                  key: _times.putIfAbsent(minutes, GlobalKey.new),
                  child: chip(
                    key: ValueKey('minutes-$minutes'),
                    Text(durationShort(s, minutes), semanticsLabel: durationName(s, Duration(minutes: minutes))),
                    selected: !_custom && (_duration ?? usual).inMinutes == minutes,
                    onSelected: () {
                      _custom = false;
                      _duration = Duration(minutes: minutes);
                    },
                  ),
                ),
              chip(
                key: const ValueKey('minutes-custom'),
                Icon(
                  Icons.edit_rounded,
                  size: 17,
                  color: _custom ? context.colors.onPrimary : context.colors.onSurface,
                ),
                tooltip: s.custom,
                selected: _custom,
                onSelected: () => _custom = true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
