import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog.g.dart';
import '../../core/localization/strings.dart';
import '../../core/platform/widget_bridge.dart';
import '../../core/state/access.dart';
import '../../core/state/appearance.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/decide_bar.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/names.dart';
import '../../shared/components/needs_partner.dart';
import '../../shared/components/room_header.dart';
import '../../shared/components/sections.dart';
import '../../shared/components/sliding_choice.dart';
import '../../shared/components/soft_room.dart';
import '../../shared/components/together.dart';
import '../../shared/components/widget_picture.dart';
import '../guide/guide_steps.dart';
import '../shell/tab_top_bar.dart';

/// Choose a design, see it with your own partner, then add it or change one that is already placed.
class WidgetsScreen extends ConsumerStatefulWidget {
  const WidgetsScreen({super.key});

  @override
  ConsumerState<WidgetsScreen> createState() => _WidgetsScreenState();
}

class _WidgetsScreenState extends ConsumerState<WidgetsScreen> {
  WidgetLook _look = const WidgetLook();
  WidgetSize _size = WidgetSize.medium;

  /// The placed widget being changed, or null for a new one.
  int? _editing;
  bool _manual = false;
  final _steps = GlobalKey();
  bool _hidden = false;
  bool _asked = false;
  bool _touched = false;

  /// The look came from the widgets. The rows then begin again, with what is chosen in view.
  bool _known = false;

  bool get _iPhone => Theme.of(context).platform == TargetPlatform.iOS;

  /// Keeps messages clear of the bar.
  double get _lift => _iPhone ? 0 : BottomBar.room;
  WidgetBridge get _bridge => ref.read(widgetBridgeProvider);

  @override
  void initState() {
    super.initState();
    _bridge.hidden.then((hidden) {
      if (mounted) setState(() => _hidden = hidden);
    });
    _bridge.chosen.then((look) {
      if (look == null || !mounted || _touched) return;
      setState(() {
        _look = look;
        _known = true;
      });
    });
  }

  /// Everything on an iPhone is saved as soon as it is chosen, because the widgets there follow this page. On Android
  /// each widget is changed by itself, with a button.
  void _change(WidgetLook look) {
    setState(() {
      _touched = true;
      _look = look;
    });
    final open = _needed(look).index <= ref.read(accessProvider).level.index;
    if (_iPhone && open && !ref.read(molyProvider).previewing) unawaited(_bridge.choose(look));
  }

  /// The plan that a look belongs to.
  static PlanLevel _needed(WidgetLook look) {
    final design = Catalog.widgets.firstWhere((d) => d.id == look.design, orElse: () => Catalog.widgets.first).level;
    final color = Catalog.themes[look.color] ?? PlanLevel.fond;
    return design.index > color.index ? design : color;
  }

  void _edit(PlacedWidget? widget) => setState(() {
    _editing = widget?.id;
    _look = widget?.look ?? const WidgetLook();
    _size = widget?.size ?? WidgetSize.medium;
  });

  Future<void> _save() async {
    final s = Strings.of(context);
    if (ref.read(molyProvider).previewing) return showNeedsPartner(context);
    if (_editing case final id?) {
      await _bridge.setLook(id, _look);
      ref.invalidate(placedWidgetsProvider);
      if (mounted) showNote(context, s.widgetApplied, kind: NoteKind.done, lift: _lift);
      return;
    }
    final asked = await _bridge.offerToPlace(_size, _look);
    if (!mounted) return;
    setState(() {
      _asked = asked;
      _manual = !asked;
    });
    if (asked) {
      showNote(context, s.widgetAsked, lift: _lift);
    } else if (!_iPhone) {
      _showManual();
    } else {
      // An iPhone can't ask. Its widgets are added by hand, and pictures show how.
      unawaited(context.push('/guide?part=steps'));
    }
  }

  /// Gives the look on this page to a widget that is on the home screen already.
  Future<void> _update(List<PlacedWidget> placed) async {
    final s = Strings.of(context);
    if (ref.read(molyProvider).previewing) return showNeedsPartner(context);
    var chosen = placed;
    if (placed.length > 1) {
      final id = await pickOne(
        context,
        title: s.widgetWhich,
        options: {
          for (final widget in placed)
            widget.id: s.widgetNumber(designName(s, widget.look.design), _sizeName(s, widget.size)),
          -1: s.widgetAll,
        },
      );
      if (id == null) return;
      if (id != -1) chosen = [...placed.where((widget) => widget.id == id)];
    }
    for (final widget in chosen) {
      await _bridge.setLook(widget.id, _look);
    }
    ref.invalidate(placedWidgetsProvider);
    if (mounted) showNote(context, s.widgetApplied, kind: NoteKind.done, lift: _lift);
  }

  /// The steps stand at the end of the page, and the button that leads to them doesn't.
  void _showManual() {
    setState(() => _manual = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_steps.currentContext case final steps?) {
        unawaited(
          Scrollable.ensureVisible(
            steps,
            alignment: 0.4,
            duration: MediaQuery.disableAnimationsOf(steps) ? Duration.zero : const Duration(milliseconds: 420),
            curve: Curves.easeInOutCubic,
          ),
        );
      }
    });
  }

  Future<void> _hide(bool hidden) async {
    if (ref.read(molyProvider).previewing) return showNeedsPartner(context);
    await _bridge.setHidden(hidden);
    if (mounted) setState(() => _hidden = hidden);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final pair = ref.watch(molyProvider).pair;
    final partner = pair?.partner;
    if (partner == null) return const Scaffold();
    final level = ref.watch(accessProvider).level;
    final placed = ref.watch(placedWidgetsProvider).value ?? const <PlacedWidget>[];
    // The phone's own dialog only says that it asked. A new widget in the list is the proof.
    ref.listen(placedWidgetsProvider, (before, after) {
      if (_asked && (after.value?.length ?? 0) > (before?.value?.length ?? 0)) {
        _asked = false;
        showNote(context, s.widgetPlaced, kind: NoteKind.done, lift: _lift);
      }
    });
    final design = Catalog.widgets.firstWhere((d) => d.id == _look.design, orElse: () => Catalog.widgets.first);
    final needed = _needed(_look);
    final locked = needed.index > level.index;
    final themes = Catalog.themes.keys.toList();
    final own = [WidgetLook.signature, WidgetLook.matchApp, WidgetLook.matchMoment];
    final room = ref.watch(styleProvider).roomAt(MediaQuery.platformBrightnessOf(context), DateTime.now());
    final small = context.text.labelSmall!.copyWith(fontWeight: FontWeight.w400);

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            key: const PageStorageKey('widgets'),
            slivers: [
              RoomHeader(
                bar: const TabTopBar(),
                builder: (context, _) => InRoom(
                  room: room,
                  child: AnimatedSwitcher(
                    duration: context.feedback,
                    child: ConstrainedBox(
                      key: ValueKey(_size),
                      constraints: BoxConstraints(maxWidth: _size == WidgetSize.small ? 190 : 344),
                      child: WidgetPicture(
                        key: const ValueKey('widget-preview'),
                        partner: partner,
                        look: _look,
                        size: _size,
                        hidden: _hidden,
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // The size of a placed widget is changed on the home screen itself.
                        SoftRoom(
                          child: _editing != null
                              ? null
                              : Inset(
                                  child: SlidingChoice(
                                    name: 'size',
                                    selected: _size,
                                    options: {for (final size in WidgetSize.values) size: _sizeName(s, size)},
                                    onChoose: (size) => setState(() => _size = size),
                                  ),
                                ),
                        ),
                        const SizedBox(height: MolyTokens.spaceLg),
                        Inset(
                          child: Semantics(
                            header: true,
                            child: Text(s.widgetsTitle, style: context.text.headlineMedium),
                          ),
                        ),
                        if (placed.isNotEmpty) ...[
                          Inset(child: MolyHeading(s.widgetOnHome)),
                          // As they look there, next to each other. A tap changes one, another tap leaves it alone.
                          SingleChildScrollView(
                            key: const PageStorageKey('shelf-placed'),
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 12,
                              children: [
                                for (final widget in placed)
                                  SizedBox(
                                    width: widget.size == WidgetSize.small ? 100 : 192,
                                    child: PictureChoice(
                                      key: ValueKey('placed-${widget.id}'),
                                      label: designName(s, widget.look.design),
                                      spoken: s.widgetNumber(
                                        designName(s, widget.look.design),
                                        _sizeName(s, widget.size),
                                      ),
                                      // Both are equally high.
                                      aspectRatio: widget.size == WidgetSize.small ? 1 : 1.92,
                                      signBelow: true,
                                      editable: true,
                                      selected: widget.id == _editing,
                                      onTap: () => _edit(widget.id == _editing ? null : widget),
                                      picture: WidgetPicture(
                                        partner: partner,
                                        look: widget.look,
                                        size: widget.size,
                                        hidden: _hidden,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Inset(child: MolyHeading(_editing == null ? s.widgetNew : s.widgetDesign)),
                        ] else
                          const SizedBox(height: MolyTokens.spaceMd),
                        Shelf(
                          key: ValueKey(('designs', _known)),
                          name: 'designs',
                          tile: 152,
                          selected: Catalog.widgets.indexOf(design),
                          children: [
                            for (final option in Catalog.widgets)
                              PictureChoice(
                                key: ValueKey('design-${option.id}'),
                                label: designName(s, option.id),
                                aspectRatio: 1.9,
                                signBelow: true,
                                selected: option.id == _look.design,
                                locked: option.level.index > level.index ? option.level : null,
                                namesPlan: false,
                                onTap: () => _change(_look.copyWith(design: option.id)),
                                picture: WidgetPicture(
                                  partner: partner,
                                  look: _look.copyWith(design: option.id),
                                  hidden: _hidden,
                                ),
                              ),
                          ],
                        ),
                        Inset(child: MolyHeading(s.widgetColor)),
                        Shelf(
                          key: ValueKey(('colors', _known)),
                          name: 'widget-colors',
                          selected: [...own, ...themes].indexOf(_look.color),
                          children: [
                            for (final (id, label, sign) in [
                              (WidgetLook.signature, s.widgetSignature, Icons.brush_rounded),
                              (WidgetLook.matchApp, s.widgetMatchApp, Icons.phone_iphone_rounded),
                              (WidgetLook.matchMoment, s.widgetMatchMoment, Icons.auto_awesome_rounded),
                            ])
                              PictureChoice(
                                key: ValueKey('color-$id'),
                                label: label,
                                selected: id == _look.color,
                                onTap: () => _change(_look.copyWith(color: id)),
                                picture: ColoredBox(
                                  color: context.colors.secondary,
                                  child: Icon(sign, color: context.colors.primary, size: 28),
                                ),
                              ),
                            for (final MapEntry(key: id, value: needs) in Catalog.themes.entries)
                              PictureChoice(
                                key: ValueKey('color-$id'),
                                label: themeName(s, id),
                                selected: id == _look.color,
                                locked: needs.index > level.index ? needs : null,
                                namesPlan: false,
                                onTap: () => _change(_look.copyWith(color: id)),
                                picture: ThemeSwatch(molyPalettes[id]!),
                              ),
                          ],
                        ),
                        const SizedBox(height: MolyTokens.spaceLg),
                        CardList(
                          children: [
                            SwitchListTile(
                              title: Text(s.widgetName, style: context.text.labelLarge),
                              value: _look.showName,
                              onChanged: (on) => _change(_look.copyWith(showName: on)),
                            ),
                            // Nothing to show or hide before the day is known.
                            if (pair?.togetherSince != null)
                              SwitchListTile(
                                key: const ValueKey('show-days'),
                                title: Text(s.widgetDays, style: context.text.labelLarge),
                                subtitle: Text(s.widgetDaysBody, style: small),
                                value: _look.showDays,
                                onChanged: (on) => _change(_look.copyWith(showDays: on)),
                              )
                            else if ((pair?.canCount ?? false) && !ref.watch(molyProvider).previewing)
                              AddRow(
                                s.anniversaryAdd,
                                key: const ValueKey('add-anniversary'),
                                onTap: () => changeAnniversary(context, ref),
                              ),
                            SwitchListTile(
                              title: Text(s.widgetCalm, style: context.text.labelLarge),
                              value: _look.calm,
                              onChanged: (on) => _change(_look.copyWith(calm: on)),
                            ),
                            SwitchListTile(
                              key: const ValueKey('hide'),
                              title: Text(s.widgetHide, style: context.text.labelLarge),
                              subtitle: Text(s.widgetHideBody, style: small),
                              value: _hidden,
                              onChanged: _hide,
                            ),
                          ],
                        ),
                        const SizedBox(height: MolyTokens.spaceLg),
                        Inset(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: MolyTokens.spaceSm,
                            children: [
                              if (_iPhone && locked) ...[
                                Text(s.includedIn(planName(s, needed.name)), textAlign: TextAlign.center),
                                MolyButton(s.seePlans, onPressed: () => context.push('/plans?plan=${needed.name}')),
                              ] else if (_iPhone)
                                MolyButton(s.widgetAdd, key: const ValueKey('add-widget'), onPressed: _save),
                              Text(s.widgetsBody(partner.nickname), style: small, textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                        if (_iPhone) ...[
                          Inset(child: MolyHeading(s.widgetManualTitle)),
                          GuideShelf(GuideStep.of(s, iPhone: true)),
                          const SizedBox(height: MolyTokens.spaceMd),
                          Inset(
                            child: Text(s.widgetManualIos, style: small, textAlign: TextAlign.center),
                          ),
                        ] else if (_manual) ...[
                          Inset(child: MolyHeading(s.widgetManualTitle)),
                          CardList(key: _steps, children: [_Steps(s.widgetManual)]),
                        ] else
                          Center(
                            child: TextButton(onPressed: _showManual, child: Text(s.widgetManualTitle)),
                          ),
                        SizedBox(
                          height:
                              MediaQuery.paddingOf(context).bottom +
                              MolyTokens.spaceLg +
                              (_iPhone ? 0 : MediaQuery.textScalerOf(context).scale(BottomBar.room)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const ClockFade(),
          // On Android each widget is added or changed by itself. That is always in reach.
          if (!_iPhone)
            BottomBar(
              bar: DecideBar(
                key: ValueKey((_editing != null, locked, placed.isNotEmpty)),
                label: _editing == null ? s.widgetAdd : s.widgetUpdate,
                keepKey: const ValueKey('add-widget'),
                hint: locked ? s.includedIn(planName(s, needed.name)) : null,
                plan: locked ? needed : null,
                onKeep: _save,
                onCancel: _editing == null ? null : () => _edit(null),
                other: _editing != null || placed.isEmpty ? null : (s.widgetUpdate, () => _update(placed)),
              ),
            ),
        ],
      ),
    );
  }

  String _sizeName(Strings s, WidgetSize size) => size == WidgetSize.small ? s.widgetSmall : s.widgetWide;
}

/// Lines that begin with a number become steps. What follows them is a note.
class _Steps extends StatelessWidget {
  const _Steps(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(MolyTokens.spaceMd),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        for (final line in text.split('\n'))
          if (RegExp(r'^(\d)\. (.*)$').firstMatch(line) case final step?)
            MergeSemantics(
              child: Row(
                spacing: 12,
                children: [
                  StepNumber(int.parse(step[1]!)),
                  Expanded(child: Text(step[2]!, style: context.text.bodySmall)),
                ],
              ),
            )
          else
            Text(line, style: context.text.labelSmall!.copyWith(fontWeight: FontWeight.w400)),
      ],
    ),
  );
}
