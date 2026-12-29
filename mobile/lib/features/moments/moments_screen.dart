import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/appearance.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/live_time.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/my_moment.dart';
import '../../shared/components/names.dart';
import '../../shared/components/needs_partner.dart';

/// Every moment, and how long it lasts. Opening this or choosing something never shares by itself.
class MomentsScreen extends ConsumerStatefulWidget {
  const MomentsScreen({this.kind, super.key});

  /// Already chosen, when coming from a favourite.
  final StatusKind? kind;

  @override
  ConsumerState<MomentsScreen> createState() => _MomentsScreenState();
}

class _MomentsScreenState extends ConsumerState<MomentsScreen> {
  late StatusKind? _kind = widget.kind;
  Duration? _duration;
  bool _custom = false;
  final _minutes = TextEditingController();
  final _times = GlobalKey();

  static const _short = [15, 30, 45, 60, 90];
  static const _long = [30, 60, 120, 240, 480];

  @override
  void dispose() {
    _minutes.dispose();
    super.dispose();
  }

  Duration _usual(StatusKind kind) => ref.read(appearanceProvider).usual(kind);

  /// Null while the custom field holds nothing the server would take.
  Duration? get _chosen {
    if (!_custom) return _duration ?? _usual(_kind!);
    final minutes = int.tryParse(_minutes.text);
    return minutes == null || minutes < shortestMoment.inMinutes || minutes > longestMoment.inMinutes
        ? null
        : Duration(minutes: minutes);
  }

  void _choose(StatusKind kind) {
    setState(() {
      _kind = kind;
      _duration = null;
      _custom = false;
    });
    // Brings the durations into view on a short screen, without scrolling by itself anywhere else.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _times.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(target, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
      }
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
    final choices = kind == null
        ? const <int>{}
        : ({...(kind.usual > const Duration(minutes: 60) ? _long : _short), usual!.inMinutes}.toList()..sort());
    return MolyPage(
      title: s.momentsTitle,
      actions: [
        if (kind != null)
          ListenableBuilder(
            listenable: _minutes,
            builder: (context, _) {
              final chosen = _chosen;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: MolyTokens.spaceSm,
                children: [
                  if (chosen != null)
                    LiveLabel(
                      key: ValueKey(chosen),
                      (context, now) => s.visibleTo(clockTime(context, now.add(chosen)), pair.partner.nickname),
                      lasts: (now) => Duration(seconds: 60 - now.second),
                      align: TextAlign.center,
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
      ],
      children: [
        if (pair.paused) MolyPanel(child: Text(s.pausedBanner)),
        if (pair.me.status != null) const MyMoment(),
        for (final group in MomentGroup.values)
          if (pair.kinds.where((k) => k.group == group).toList() case final kinds when kinds.isNotEmpty) ...[
            MolyHeading(groupName(s, group)),
            TileGrid(
              children: [
                for (final option in kinds)
                  MomentTile(
                    key: ValueKey('moment-${option.wire}'),
                    icon: MomentIcon(option.icon, size: 40),
                    label: option.label(s),
                    selected: option == kind,
                    onTap: pair.paused ? null : () => _choose(option),
                  ),
              ],
            ),
          ],
        if (kind != null) ...[
          MolyHeading(s.howLong, key: _times),
          Wrap(
            spacing: MolyTokens.spaceSm,
            runSpacing: MolyTokens.spaceSm,
            children: [
              for (final minutes in choices)
                ChoiceChip(
                  key: ValueKey('minutes-$minutes'),
                  label: Text(durationName(s, Duration(minutes: minutes))),
                  selected: !_custom && (_duration ?? usual)!.inMinutes == minutes,
                  onSelected: (_) => setState(() {
                    _custom = false;
                    _duration = Duration(minutes: minutes);
                  }),
                ),
              ChoiceChip(
                key: const ValueKey('minutes-custom'),
                label: Text(s.custom),
                selected: _custom,
                onSelected: (_) => setState(() => _custom = true),
              ),
            ],
          ),
          if (_custom) ...[
            const SizedBox(height: MolyTokens.spaceMd),
            TextField(
              key: const ValueKey('custom-minutes'),
              controller: _minutes,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
              decoration: InputDecoration(labelText: s.customMinutes, helperText: s.customInvalid, helperMaxLines: 3),
            ),
          ],
        ],
      ],
    );
  }
}
