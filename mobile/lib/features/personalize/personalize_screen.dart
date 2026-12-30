import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog.g.dart';
import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/platform/widget_bridge.dart';
import '../../core/state/access.dart';
import '../../core/state/appearance.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/couple_scene.dart';
import '../../shared/components/moly_character.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moly_postcard.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/names.dart';
import '../../shared/components/room_header.dart';
import '../../shared/components/sliding_choice.dart';
import '../../shared/components/widget_picture.dart';

enum _Show { home, postcard, widget }

/// Everything about how Moly looks on this phone. The app wears what is being tried, and nothing is kept until Apply.
class PersonalizeScreen extends ConsumerStatefulWidget {
  const PersonalizeScreen({super.key});

  @override
  ConsumerState<PersonalizeScreen> createState() => _PersonalizeScreenState();
}

class _PersonalizeScreenState extends ConsumerState<PersonalizeScreen> {
  /// Null while nothing differs from what is saved.
  Appearance? _draft;
  _Show _show = _Show.home;

  AppearanceController get _looks => ref.read(appearanceProvider.notifier);
  Appearance get _saved => ref.read(appearanceProvider);
  Appearance get _now => _draft ?? _saved;

  void _edit(Appearance draft) {
    hideNote(); // it would cover Apply and Cancel
    setState(() => _draft = '${draft.toJson()}' == '${_saved.toJson()}' ? null : draft);
  }

  void _style(Style style) => _edit(_now.copyWith(style: style));

  late final _tried = ref.read(triedStyleProvider.notifier);
  Style? _worn;

  void _wear(Style? style) {
    if (style == _worn) return;
    _worn = style;
    WidgetsBinding.instance.addPostFrameCallback((_) => _tried.wear(_worn));
  }

  @override
  void dispose() {
    _wear(null);
    super.dispose();
  }

  /// Presets and the timetable are kept straight away. A draft on screen keeps its other changes.
  Future<void> _keep(Appearance Function(Appearance) change) async {
    final draft = _draft;
    await _looks.save(change(_saved));
    if (mounted && draft != null) _edit(change(draft));
  }

  Future<void> _apply() async {
    await _looks.save(_draft!);
    if (!mounted) return;
    setState(() => _draft = null);
    showNote(context, Strings.of(context).applied);
  }

  Future<void> _reset() async {
    final s = Strings.of(context);
    if (!await ask(context, title: s.resetTitle, body: s.resetBody, yes: s.reset)) return;
    await _looks.save(Appearance(presets: _saved.presets));
    if (mounted) setState(() => _draft = null);
  }

  Future<String?> _askName(String title, [String? name]) async {
    final text = await showFade<String>(context, (_) => _NameDialog(title: title, name: name));
    return text == null || text.isEmpty ? null : text;
  }

  Future<void> _savePreset() async {
    final name = await _askName(Strings.of(context).presetSave);
    if (name == null) return;
    final preset = Preset(name, _now.style);
    // The same name again replaces the look, so names stay unique for the timetable.
    await _keep((a) => a.copyWith(presets: [...a.presets.where((p) => p.name != name), preset]));
  }

  Future<void> _presetOptions(Preset preset, {required bool readOnly}) async {
    final s = Strings.of(context);
    final what = await pickOne(
      context,
      title: s.presetOptions(preset.name),
      options: {if (!readOnly) 'rename': s.presetRename, 'delete': s.presetDelete},
    );
    if (!mounted || what == null) return;
    if (what == 'delete') {
      final body = s.presetDeleteBody;
      if (!await ask(context, title: s.presetDeleteTitle(preset.name), body: body, yes: s.presetDelete)) return;
      return _keep(
        (a) => a.copyWith(
          presets: [...a.presets.where((p) => p.name != preset.name)],
          schedule: {...a.schedule}..removeWhere((_, name) => name == preset.name),
        ),
      );
    }
    final name = await _askName(s.presetRename, preset.name);
    if (name == null || _saved.presets.any((p) => p.name == name)) return;
    await _keep(
      (a) => a.copyWith(
        presets: [for (final p in a.presets) p.name == preset.name ? Preset(name, p.style) : p],
        schedule: a.schedule.map((minute, old) => MapEntry(minute, old == preset.name ? name : old)),
      ),
    );
  }

  Future<void> _addTime() async {
    final s = Strings.of(context);
    if (_saved.presets.isEmpty) return showNote(context, s.scheduleNeedsPreset);
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 20, minute: 0));
    if (time == null || !mounted) return;
    final name = await pickOne(
      context,
      title: s.presets,
      options: {for (final preset in _saved.presets) preset.name: preset.name},
    );
    if (name == null) return;
    await _keep((a) => a.copyWith(schedule: {...a.schedule, time.hour * 60 + time.minute: name}));
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final pair = ref.watch(molyProvider).pair;
    final saved = ref.watch(appearanceProvider);
    // Only while this page is the one on screen. Another tab, or a page on top of this one, shows what is saved.
    _wear(TickerMode.valuesOf(context).enabled ? _draft?.style : null);
    if (pair == null) return const Scaffold();
    final access = ref.watch(accessProvider);
    final phone = MediaQuery.platformBrightnessOf(context);
    final now = _now;
    final style = now.style;
    final theme = style.theme(phone);
    final palette = molyPalettes[theme]!;
    PlanLevel? lock(PlanLevel needed) => needed.index > access.level.index ? needed : null;
    // A look from an earlier plan may stay as it is. Only a new choice needs the plan.
    final blocked = style != saved.style ? lock(style.level) : null;
    final limit = Catalog.presets[access.level]!;
    final small = context.text.labelSmall!.copyWith(fontWeight: FontWeight.w400);

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            key: const PageStorageKey('personalize'),
            slivers: [
              RoomHeader(
                builder: (context, pull) => _Preview(show: _show, style: style, pair: pair, closeness: pull),
              ),
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Inset(
                          child: SlidingChoice(
                            name: 'preview',
                            selected: _show,
                            options: {
                              _Show.home: s.previewHome,
                              _Show.postcard: s.previewPostcard,
                              _Show.widget: s.previewWidget,
                            },
                            onChoose: (show) => setState(() => _show = show),
                          ),
                        ),
                        const SizedBox(height: MolyTokens.spaceLg),
                        _Inset(
                          child: Semantics(
                            header: true,
                            child: Text(s.personalizeTitle, style: context.text.headlineMedium),
                          ),
                        ),
                        const SizedBox(height: MolyTokens.spaceXs),
                        _Inset(child: Text(s.personalizeBody, style: context.text.bodySmall)),
                        if (saved.schedule.isNotEmpty && lock(Catalog.schedule) == null)
                          _Inset(
                            child: Padding(
                              padding: const EdgeInsets.only(top: MolyTokens.spaceMd),
                              child: MolyPanel(child: Text(s.scheduleActive, style: context.text.bodySmall)),
                            ),
                          ),

                        _Inset(child: MolyHeading(s.themes)),
                        _Shelf(
                          name: 'themes',
                          selected: Catalog.themes.keys.toList().indexOf(theme),
                          children: [
                            for (final MapEntry(key: id, value: needs) in Catalog.themes.entries)
                              PictureChoice(
                                key: ValueKey('theme-$id'),
                                label: themeName(s, id),
                                selected: id == theme,
                                locked: lock(needs),
                                namesPlan: false,
                                onTap: () => _style(style.withTheme(id, phone)),
                                picture: _Swatch(molyPalettes[id]!),
                              ),
                          ],
                        ),
                        const SizedBox(height: MolyTokens.spaceMd),
                        _Inset(
                          child: SlidingChoice(
                            name: 'mode',
                            selected: style.mode,
                            options: {
                              BrightnessMode.system: s.brightnessSystem,
                              BrightnessMode.light: s.brightnessLight,
                              BrightnessMode.dark: s.brightnessDark,
                            },
                            onChoose: (mode) => _style(style.copyWith(mode: mode)),
                          ),
                        ),

                        _Inset(child: MolyHeading(s.rooms)),
                        _Shelf(
                          name: 'rooms',
                          selected: style.room == null ? 0 : Catalog.rooms.keys.toList().indexOf(style.room!) + 1,
                          children: [
                            PictureChoice(
                              key: const ValueKey('room-theme'),
                              label: s.roomTheme,
                              selected: style.room == null,
                              onTap: () => _room(style, null),
                              picture: _RoomThumb(theme),
                            ),
                            for (final MapEntry(key: id, value: needs) in Catalog.rooms.entries)
                              PictureChoice(
                                key: ValueKey('room-$id'),
                                label: themeName(s, id),
                                selected: style.room == id,
                                locked: lock(needs),
                                namesPlan: false,
                                onTap: () => _room(style, id),
                                picture: _RoomThumb(id),
                              ),
                          ],
                        ),
                        const SizedBox(height: MolyTokens.spaceMd),
                        _Card(
                          children: [
                            SwitchListTile(
                              title: Text(s.roomDay, style: context.text.labelLarge),
                              subtitle: Text(s.roomDayBody, style: small),
                              value: style.followDay,
                              onChanged: (on) => _style(style.copyWith(followDay: on)),
                            ),
                          ],
                        ),

                        _Inset(child: MolyHeading(s.frames)),
                        _Shelf(
                          name: 'frames',
                          selected: Catalog.frames.keys.toList().indexOf(style.frame),
                          children: [
                            for (final MapEntry(key: id, value: needs) in Catalog.frames.entries)
                              PictureChoice(
                                key: ValueKey('frame-$id'),
                                label: frameName(s, id),
                                selected: id == style.frame,
                                locked: lock(needs),
                                namesPlan: false,
                                aspectRatio: 0.9,
                                onTap: () {
                                  _show = _Show.postcard;
                                  _style(style.copyWith(frame: id));
                                },
                                picture: FittedBox(
                                  child: SizedBox(
                                    width: 120,
                                    child: MolyPostcard(frame: id, child: const SizedBox()),
                                  ),
                                ),
                              ),
                          ],
                        ),

                        _Inset(
                          child: MolyHeading(
                            s.accent,
                            body: switch (lock(Catalog.customAccent)) {
                              final needed? => s.includedIn(planName(s, needed.name)),
                              null => null,
                            },
                          ),
                        ),
                        _Card(
                          children: [
                            _Accent(
                              palette: palette,
                              accent: style.accent,
                              onChanged: (accent) => _style(style.copyWith(accent: () => accent)),
                            ),
                          ],
                        ),

                        _Inset(child: MolyHeading(s.characters)),
                        _Card(
                          children: [
                            ListTile(
                              leading: MolyAvatar(look: pair.me.look, size: 48),
                              title: Text(s.editCharacter, style: context.text.labelLarge),
                              subtitle: Text(s.charactersBody, style: small),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => context.push('/character'),
                            ),
                          ],
                        ),

                        _Inset(child: MolyHeading(s.shortcuts, body: s.shortcutsBody)),
                        _Card(
                          children: [
                            for (final (i, kind) in now.favorites.indexed) _shortcut(s, now, i, kind),
                            ListTile(
                              title: Text(s.favoriteReply, style: context.text.labelLarge),
                              subtitle: Text(now.reply?.label(s) ?? s.favoriteReplyNone, style: small),
                              trailing: const Icon(Icons.expand_more_rounded),
                              onTap: _chooseReply,
                            ),
                          ],
                        ),

                        _Inset(child: MolyHeading(s.presets, body: s.presetsBody(saved.presets.length, limit))),
                        _Card(
                          children: [
                            for (final (i, preset) in saved.presets.indexed)
                              ListTile(
                                key: ValueKey('preset-${preset.name}'),
                                leading: SizedBox.square(
                                  dimension: 40,
                                  child: ClipOval(child: _Swatch(molyPalettes[preset.style.theme(phone)]!)),
                                ),
                                title: Text(preset.name, style: context.text.labelLarge),
                                subtitle: i < limit ? null : Text(s.presetReadOnly, style: small),
                                trailing: IconButton(
                                  tooltip: s.presetOptions(preset.name),
                                  icon: const Icon(Icons.more_horiz_rounded),
                                  onPressed: () => _presetOptions(preset, readOnly: i >= limit),
                                ),
                                onTap: () => _style(preset.style),
                              ),
                            if (saved.presets.length < limit)
                              _Add(s.presetSave, key: const ValueKey('save-preset'), onTap: _savePreset)
                            else
                              ListTile(
                                title: Text(s.presetLimit(saved.presets.length), style: small),
                                subtitle: access.level == PlanLevel.devoted ? null : const _SeePlans(),
                              ),
                          ],
                        ),

                        _Inset(child: MolyHeading(s.schedule, body: s.scheduleBody(Catalog.scheduledLooks))),
                        _Card(
                          children: [
                            if (lock(Catalog.schedule) case final needed?)
                              ListTile(
                                leading: Icon(Icons.lock_outline_rounded, color: context.colors.primary),
                                title: Text(s.includedIn(planName(s, needed.name)), style: context.text.labelLarge),
                                subtitle: const _SeePlans(),
                              )
                            else ...[
                              for (final minute in saved.schedule.keys.toList()..sort())
                                ListTile(
                                  title: Text(
                                    TimeOfDay(hour: minute ~/ 60, minute: minute % 60).format(context),
                                    style: context.text.labelLarge,
                                  ),
                                  subtitle: Text(saved.schedule[minute]!, style: small),
                                  trailing: IconButton(
                                    tooltip: s.presetDelete,
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () =>
                                        _keep((a) => a.copyWith(schedule: {...a.schedule}..remove(minute))),
                                  ),
                                ),
                              if (saved.schedule.length < Catalog.scheduledLooks)
                                _Add(s.scheduleAdd, key: const ValueKey('add-time'), onTap: _addTime),
                            ],
                          ],
                        ),
                        const SizedBox(height: MolyTokens.spaceLg),
                        Center(
                          child: TextButton(key: const ValueKey('reset'), onPressed: _reset, child: Text(s.reset)),
                        ),
                        // Room for the tabs, and for Apply above them.
                        SizedBox(
                          height: MediaQuery.paddingOf(context).bottom + (_draft == null ? MolyTokens.spaceLg : 110),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const ClockFade(),
          Positioned(
            left: 18,
            right: 18,
            bottom: MediaQuery.paddingOf(context).bottom + MolyTokens.spaceXs,
            child: AnimatedSwitcher(
              duration: context.feedback,
              child: _draft == null
                  ? const SizedBox(width: double.infinity)
                  : _Decide(
                      hint: blocked == null ? null : s.lockedApply(planName(s, blocked.name)),
                      onCancel: () => setState(() => _draft = null),
                      onApply: blocked == null ? _apply : null,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _room(Style style, String? room) {
    _show = _Show.home;
    _style(style.copyWith(room: () => room));
  }

  Future<void> _chooseReply() async {
    final s = Strings.of(context);
    final reply = await pickOne(
      context,
      title: s.favoriteReply,
      selected: _now.reply?.wire ?? '',
      options: {'': s.favoriteReplyNone, for (final k in GestureKind.values) k.wire: k.label(s)},
    );
    if (reply == null) return;
    final kind = GestureKind.values.where((k) => k.wire == reply).firstOrNull;
    _edit(_now.copyWith(reply: () => kind));
  }

  Widget _shortcut(Strings s, Appearance now, int i, StatusKind kind) => Padding(
    key: ValueKey('shortcut-$i'),
    padding: const EdgeInsets.fromLTRB(MolyTokens.spaceMd, MolyTokens.spaceXs, MolyTokens.spaceXs, MolyTokens.spaceXs),
    child: Row(
      children: [
        MomentPicture(kind, size: 36),
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.onSecondary,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: () async {
                  final next = await pickOne(
                    context,
                    title: s.shortcutNumber(i + 1),
                    selected: kind,
                    options: {for (final k in StatusKind.values) k: k.label(s)},
                  );
                  if (next == null) return;
                  // The same moment twice would waste a place, so the two change places instead.
                  _edit(
                    _now.copyWith(
                      favorites: [
                        for (final (at, old) in _now.favorites.indexed)
                          at == i
                              ? next
                              : old == next
                              ? kind
                              : old,
                      ],
                    ),
                  );
                },
                child: Text(kind.label(s)),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  textStyle: context.text.labelMedium,
                  padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceSm),
                ),
                onPressed: () async {
                  final minutes = await pickOne(
                    context,
                    title: s.usualLength,
                    selected: now.usual(kind).inMinutes,
                    options: {
                      for (final m in const [15, 30, 45, 60, 90, 120, 240, 480])
                        m: durationName(s, Duration(minutes: m)),
                    },
                  );
                  if (minutes != null) _edit(_now.copyWith(minutes: {..._now.minutes, kind: minutes}));
                },
                child: Text(durationName(s, now.usual(kind))),
              ),
            ],
          ),
        ),
        if (i == 0)
          const SizedBox(width: MolyTokens.minTapSize)
        else
          IconButton(
            tooltip: s.moveUp(kind.label(s)),
            iconSize: 20,
            icon: const Icon(Icons.arrow_upward_rounded),
            onPressed: () {
              final order = [...now.favorites];
              order.insert(i - 1, order.removeAt(i));
              _edit(now.copyWith(favorites: order));
            },
          ),
      ],
    ),
  );
}

/// Everything on this page keeps the same distance from the edges, except what is swiped sideways.
class _Inset extends StatelessWidget {
  const _Inset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter),
    child: child,
  );
}

/// Things that belong together, with fine lines between them.
class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => _Inset(
    child: Material(
      color: context.colors.secondary,
      borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: MolyTokens.spaceXs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0) const Divider(indent: MolyTokens.spaceMd, endIndent: MolyTokens.spaceMd),
              child,
            ],
          ],
        ),
      ),
    ),
  );
}

class _Add extends StatelessWidget {
  const _Add(this.label, {required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(Icons.add_rounded, color: context.colors.primary),
    title: Text(label, style: context.text.labelLarge!.copyWith(color: context.colors.primary)),
    onTap: onTap,
  );
}

/// Pictures to choose from in one row that is swiped sideways. Opens where the chosen one is in view.
class _Shelf extends StatefulWidget {
  const _Shelf({required this.name, required this.selected, required this.children});

  final String name;
  final int selected;
  final List<Widget> children;

  @override
  State<_Shelf> createState() => _ShelfState();
}

class _ShelfState extends State<_Shelf> {
  static const _tile = 80.0, _gap = 12.0;

  late final _scroll = ScrollController(initialScrollOffset: max(0, widget.selected - 1.5) * (_tile + _gap));

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = _tile * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.7);
    return SingleChildScrollView(
      key: PageStorageKey('shelf-${widget.name}'),
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _gap,
        children: [for (final child in widget.children) SizedBox(width: wide, child: child)],
      ),
    );
  }
}

/// Keep what is being tried, or not. Floats above the tabs.
class _Decide extends StatelessWidget {
  const _Decide({required this.hint, required this.onCancel, required this.onApply});

  /// Why it can't be kept.
  final String? hint;
  final VoidCallback onCancel;

  /// Null when it belongs to a plan. Then the plans are offered instead.
  final Future<void> Function()? onApply;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480),
        padding: const EdgeInsets.all(MolyTokens.spaceSm),
        decoration: BoxDecoration(
          color: context.colors.secondary,
          borderRadius: BorderRadius.circular(34),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 18, offset: const Offset(0, 6)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hint != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(MolyTokens.spaceSm, MolyTokens.spaceXs, MolyTokens.spaceSm, 8),
                child: Text(hint!, textAlign: TextAlign.center, style: context.text.labelSmall),
              ),
            Row(
              spacing: MolyTokens.spaceSm,
              children: [
                Expanded(
                  child: TextButton(key: const ValueKey('cancel'), onPressed: onCancel, child: Text(s.cancel)),
                ),
                Expanded(
                  child: onApply == null
                      ? MolyButton(s.seePlans, onPressed: () => context.push('/plans'))
                      : MolyButton(s.apply, key: const ValueKey('apply'), onPressed: onApply),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SeePlans extends StatelessWidget {
  const _SeePlans();

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton(
      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(MolyTokens.minTapSize, 36)),
      onPressed: () => context.push('/plans'),
      child: Text(Strings.of(context).seePlans),
    ),
  );
}

/// Home, postcard or widget as they would look, drawn with the same parts as the real ones. All three are in the room.
class _Preview extends StatelessWidget {
  const _Preview({required this.show, required this.style, required this.pair, required this.closeness});

  final _Show show;
  final Style style;
  final Pair pair;
  final double closeness;

  @override
  Widget build(BuildContext context) {
    final partner = pair.partner;
    final room = style.roomAt(MediaQuery.platformBrightnessOf(context), DateTime.now());
    Widget framed(Widget thing) => Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/room_$room.webp', fit: BoxFit.cover, excludeFromSemantics: true),
        ColoredBox(color: context.moly.glow.withValues(alpha: 0.55)),
        // Between the name at the top and where the room fades out.
        Padding(
          padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 58, 24, 36),
          child: Center(child: thing),
        ),
      ],
    );
    return AnimatedSwitcher(
      duration: context.feedback,
      layoutBuilder: (child, before) => Stack(fit: StackFit.expand, children: [...before, ?child]),
      child: KeyedSubtree(
        key: ValueKey(show),
        child: switch (show) {
          _Show.home => CoupleScene(pair: pair, room: room, closeness: closeness),
          _Show.postcard => framed(
            MolyPostcard(
              frame: style.frame,
              signature: Strings.of(context).fromPartner(partner.nickname),
              child: MolyCharacter(look: partner.look, pose: Pose.of(partner.status)),
            ),
          ),
          _Show.widget => framed(
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: WidgetPicture(
                partner: partner,
                // The design that shows a theme's colour best. A painting in another colour looks paler.
                look: const WidgetLook(design: 'simple', color: WidgetLook.matchApp),
              ),
            ),
          ),
        },
      ),
    );
  }
}

/// A theme in one small picture: its gradient, and a heart in its main colour.
class _Swatch extends StatelessWidget {
  const _Swatch(this.palette);

  final MolyPalette palette;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [molyGlow(palette), palette.surface],
      ),
    ),
    child: FractionallySizedBox(
      widthFactor: 0.42,
      child: FittedBox(child: Icon(Icons.favorite_rounded, color: palette.primary)),
    ),
  );
}

class _RoomThumb extends StatelessWidget {
  const _RoomThumb(this.room);

  final String room;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/room_$room.webp',
    fit: BoxFit.cover,
    cacheWidth: 240, // twelve full rooms at once would need far more memory than the couple's own
    excludeFromSemantics: true,
  );
}

/// One hue, in whatever brightness stays readable on the chosen theme.
class _Accent extends StatelessWidget {
  const _Accent({required this.palette, required this.accent, required this.onChanged});

  final MolyPalette palette;
  final Color? accent;
  final ValueChanged<Color?> onChanged;

  Color _readable(double hue) {
    for (var step = 0; step <= 40; step++) {
      final lightness = palette.dark ? 0.6 + step * 0.01 : 0.45 - step * 0.01;
      final color = HSLColor.fromAHSL(1, hue, 0.55, lightness).toColor();
      if (accentFits(palette, color)) return color;
    }
    return palette.primary;
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final color = accent;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: MolyTokens.spaceXs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: MolyTokens.spaceSm,
            children: [
              CircleAvatar(radius: 16, backgroundColor: color ?? palette.primary),
              Expanded(
                child: Slider(
                  key: const ValueKey('accent'),
                  max: 359,
                  value: HSLColor.fromColor(color ?? palette.primary).hue.clamp(0, 359),
                  semanticFormatterCallback: (hue) => '${hue.round()}°',
                  onChanged: (hue) => onChanged(_readable(hue)),
                ),
              ),
            ],
          ),
          if (color != null && !accentFits(palette, color)) Text(s.accentUnfit, style: context.text.bodySmall),
          if (color != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(style: flushText, onPressed: () => onChanged(null), child: Text(s.accentNone)),
            ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, this.name});

  final String title;
  final String? name;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _text = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() => Navigator.pop(context, _text.text.trim());

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const ValueKey('name'),
        controller: _text,
        autofocus: true,
        maxLength: 24,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: s.presetName),
        onSubmitted: (_) => _done(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
        FilledButton(onPressed: _done, child: Text(s.done)),
      ],
    );
  }
}
