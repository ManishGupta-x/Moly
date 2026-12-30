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
import '../../shared/components/needs_partner.dart';
import '../../shared/components/widget_picture.dart';

enum _Show { home, postcard, widget }

/// Everything about how Moly looks on this phone. Nothing changes until Apply, only the preview does.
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
    final tall = MediaQuery.sizeOf(context).height > 620 && MediaQuery.textScalerOf(context).scale(1) < 1.5;
    final preview = _Preview(
      show: _show,
      style: style,
      favorites: now.favorites,
      pair: pair,
      onShow: (show) => setState(() => _show = show),
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const MolyTopBar(canGoBack: false, showSettings: true, leading: ConnectButton()),
            const SizedBox(height: MolyTokens.spaceSm),
            // Stays in view while choosing when there is room for both.
            if (tall) preview,
            Expanded(
              child: SingleChildScrollView(
                key: const PageStorageKey('personalize'),
                padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!tall) preview,
                        const SizedBox(height: MolyTokens.spaceMd),
                        Semantics(header: true, child: Text(s.personalizeTitle, style: context.text.headlineMedium)),
                        Text(s.personalizeBody),
                        if (saved.schedule.isNotEmpty && lock(Catalog.schedule) == null) ...[
                          const SizedBox(height: MolyTokens.spaceSm),
                          MolyPanel(child: Text(s.scheduleActive, style: context.text.bodySmall)),
                        ],
                        MolyHeading(s.themes),
                        TileGrid(
                          children: [
                            for (final MapEntry(key: id, value: needs) in Catalog.themes.entries)
                              PictureChoice(
                                key: ValueKey('theme-$id'),
                                label: themeName(s, id),
                                selected: id == theme,
                                locked: lock(needs),
                                onTap: () => _style(style.withTheme(id, phone)),
                                picture: _Swatch(molyPalettes[id]!),
                              ),
                          ],
                        ),
                        MolyHeading(s.brightness),
                        Wrap(
                          spacing: MolyTokens.spaceSm,
                          runSpacing: MolyTokens.spaceSm,
                          children: [
                            for (final (mode, label) in [
                              (BrightnessMode.system, s.brightnessSystem),
                              (BrightnessMode.light, s.brightnessLight),
                              (BrightnessMode.dark, s.brightnessDark),
                            ])
                              ChoiceChip(
                                key: ValueKey('mode-${mode.name}'),
                                label: Text(label),
                                selected: mode == style.mode,
                                onSelected: (_) => _style(style.copyWith(mode: mode)),
                              ),
                          ],
                        ),
                        MolyHeading(s.rooms),
                        TileGrid(
                          children: [
                            PictureChoice(
                              key: const ValueKey('room-theme'),
                              label: s.roomTheme,
                              selected: style.room == null,
                              onTap: () => _style(style.copyWith(room: () => null)),
                              picture: _RoomThumb(theme),
                            ),
                            for (final MapEntry(key: id, value: needs) in Catalog.rooms.entries)
                              PictureChoice(
                                key: ValueKey('room-$id'),
                                label: themeName(s, id),
                                selected: style.room == id,
                                locked: lock(needs),
                                onTap: () => _style(style.copyWith(room: () => id)),
                                picture: _RoomThumb(id),
                              ),
                          ],
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.roomDay, style: context.text.labelLarge),
                          subtitle: Text(s.roomDayBody, style: context.text.bodySmall),
                          value: style.followDay,
                          onChanged: (on) => _style(style.copyWith(followDay: on)),
                        ),
                        MolyHeading(s.characters, body: s.charactersBody),
                        MolyButton.soft(s.editCharacter, onPressed: () => context.push('/character')),
                        MolyHeading(s.frames),
                        TileGrid(
                          children: [
                            for (final MapEntry(key: id, value: needs) in Catalog.frames.entries)
                              PictureChoice(
                                key: ValueKey('frame-$id'),
                                label: frameName(s, id),
                                selected: id == style.frame,
                                locked: lock(needs),
                                aspectRatio: 0.9,
                                onTap: () => _style(style.copyWith(frame: id)),
                                picture: FittedBox(
                                  child: SizedBox(
                                    width: 120,
                                    child: MolyPostcard(frame: id, child: const SizedBox()),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        _Accent(
                          palette: palette,
                          accent: style.accent,
                          locked: lock(Catalog.customAccent),
                          onChanged: (accent) => _style(style.copyWith(accent: () => accent)),
                        ),
                        MolyHeading(s.shortcuts, body: s.shortcutsBody),
                        for (final (i, kind) in now.favorites.indexed) _shortcut(s, now, i, kind),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.favoriteReply),
                          subtitle: Text(now.reply?.label(s) ?? s.favoriteReplyNone),
                          trailing: const Icon(Icons.expand_more_rounded),
                          onTap: () async {
                            final reply = await pickOne(
                              context,
                              title: s.favoriteReply,
                              selected: now.reply?.wire ?? '',
                              options: {
                                '': s.favoriteReplyNone,
                                for (final k in GestureKind.values) k.wire: k.label(s),
                              },
                            );
                            if (reply == null) return;
                            final kind = GestureKind.values.where((k) => k.wire == reply).firstOrNull;
                            _edit(_now.copyWith(reply: () => kind));
                          },
                        ),
                        MolyHeading(s.presets, body: s.presetsBody(saved.presets.length, limit)),
                        for (final (i, preset) in saved.presets.indexed)
                          ListTile(
                            key: ValueKey('preset-${preset.name}'),
                            contentPadding: EdgeInsets.zero,
                            leading: SizedBox.square(
                              dimension: 44,
                              child: ClipOval(child: _Swatch(molyPalettes[preset.style.theme(phone)]!)),
                            ),
                            title: Text(preset.name),
                            subtitle: i < limit ? null : Text(s.presetReadOnly, style: context.text.bodySmall),
                            trailing: IconButton(
                              tooltip: s.presetOptions(preset.name),
                              icon: const Icon(Icons.more_horiz_rounded),
                              onPressed: () => _presetOptions(preset, readOnly: i >= limit),
                            ),
                            onTap: () => _style(preset.style),
                          ),
                        if (saved.presets.length < limit)
                          MolyButton.soft(s.presetSave, key: const ValueKey('save-preset'), onPressed: _savePreset)
                        else ...[
                          Text(s.presetLimit(saved.presets.length), style: context.text.bodySmall),
                          if (access.level != PlanLevel.devoted) const _SeePlans(),
                        ],
                        MolyHeading(s.schedule, body: s.scheduleBody(Catalog.scheduledLooks)),
                        if (lock(Catalog.schedule) case final needed?) ...[
                          Text(s.includedIn(planName(s, needed.name)), style: context.text.bodySmall),
                          const _SeePlans(),
                        ] else ...[
                          for (final minute in saved.schedule.keys.toList()..sort())
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(TimeOfDay(hour: minute ~/ 60, minute: minute % 60).format(context)),
                              subtitle: Text(saved.schedule[minute]!),
                              trailing: IconButton(
                                tooltip: s.presetDelete,
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => _keep((a) => a.copyWith(schedule: {...a.schedule}..remove(minute))),
                              ),
                            ),
                          if (saved.schedule.length < Catalog.scheduledLooks)
                            MolyButton.soft(s.scheduleAdd, key: const ValueKey('add-time'), onPressed: _addTime),
                        ],
                        const SizedBox(height: MolyTokens.spaceLg),
                        TextButton(key: const ValueKey('reset'), onPressed: _reset, child: Text(s.reset)),
                        SizedBox(
                          height: MolyTokens.spaceLg + (_draft == null ? MediaQuery.paddingOf(context).bottom : 0),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_draft != null)
              ColoredBox(
                color: context.moly.glow,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    MolyTokens.spaceGutter,
                    MolyTokens.spaceSm,
                    MolyTokens.spaceGutter,
                    MolyTokens.spaceSm + MediaQuery.paddingOf(context).bottom, // above the tabs
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: MolyTokens.spaceXs,
                    children: [
                      if (blocked != null)
                        Text(s.lockedApply(planName(s, blocked.name)), style: context.text.bodySmall),
                      Row(
                        spacing: MolyTokens.spaceSm,
                        children: [
                          Expanded(
                            child: TextButton(
                              key: const ValueKey('cancel'),
                              onPressed: () => setState(() => _draft = null),
                              child: Text(s.cancel),
                            ),
                          ),
                          Expanded(
                            child: blocked == null
                                ? MolyButton(s.apply, key: const ValueKey('apply'), onPressed: _apply)
                                : MolyButton(s.seePlans, onPressed: () => context.push('/plans')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _shortcut(Strings s, Appearance now, int i, StatusKind kind) => Padding(
    key: ValueKey('shortcut-$i'),
    padding: const EdgeInsets.only(bottom: MolyTokens.spaceSm),
    child: MolyPanel(
      padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceSm, vertical: MolyTokens.spaceXs),
      child: Row(
        spacing: MolyTokens.spaceSm,
        children: [
          MomentSign(kind, size: 40, disc: true),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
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
          if (i > 0)
            IconButton(
              tooltip: s.moveUp(kind.label(s)),
              icon: const Icon(Icons.arrow_upward_rounded),
              onPressed: () {
                final order = [...now.favorites];
                order.insert(i - 1, order.removeAt(i));
                _edit(now.copyWith(favorites: order));
              },
            ),
        ],
      ),
    ),
  );
}

class _SeePlans extends StatelessWidget {
  const _SeePlans();

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton(
      style: flushText,
      onPressed: () => context.push('/plans'),
      child: Text(Strings.of(context).seePlans),
    ),
  );
}

/// Home, postcard and widget in the colours being tried, drawn with the same parts as the real ones.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.show,
    required this.style,
    required this.favorites,
    required this.pair,
    required this.onShow,
  });

  final _Show show;
  final List<StatusKind> favorites;
  final Style style;
  final Pair pair;
  final ValueChanged<_Show> onShow;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final phone = MediaQuery.platformBrightnessOf(context);
    final palette = molyPalettes[style.theme(phone)]!;
    final height = (MediaQuery.sizeOf(context).height * 0.27).clamp(170.0, 260.0);
    return Column(
      children: [
        Theme(
          data: molyTheme(palette, accent: style.accent),
          child: Builder(
            builder: (context) => Container(
              height: height,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [context.moly.glow, context.colors.surface],
                ),
                borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
                border: Border.all(color: context.colors.onSurface.withValues(alpha: 0.12)),
              ),
              child: AnimatedSwitcher(
                duration: context.feedback,
                child: KeyedSubtree(key: ValueKey(show), child: _picture(context, phone)),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: MolyTokens.spaceSm),
          child: Wrap(
            spacing: MolyTokens.spaceSm,
            children: [
              for (final (value, label) in [
                (_Show.home, s.previewHome),
                (_Show.postcard, s.previewPostcard),
                (_Show.widget, s.previewWidget),
              ])
                ChoiceChip(
                  key: ValueKey('preview-${value.name}'),
                  label: Text(label),
                  selected: value == show,
                  onSelected: (_) => onShow(value),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _picture(BuildContext context, Brightness phone) {
    final s = Strings.of(context);
    final partner = pair.partner;
    const app = WidgetLook(color: WidgetLook.matchApp);
    return switch (show) {
      _Show.home => Row(
        children: [
          Expanded(
            flex: 3,
            child: CoupleScene(pair: pair, bubbles: false, room: style.roomAt(phone, DateTime.now())),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(MolyTokens.spaceSm),
              child: FittedBox(
                child: SizedBox(
                  width: 170,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: MolyTokens.spaceSm,
                    children: [
                      Text(partner.nickname, style: context.text.titleMedium),
                      Text(statusText(s, partner.status), style: context.text.labelLarge),
                      IgnorePointer(
                        child: ExcludeSemantics(
                          child: FilledButton(onPressed: () {}, child: Text(s.gestureHug)),
                        ),
                      ),
                      MolyPanel(
                        padding: const EdgeInsets.all(MolyTokens.spaceSm),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [for (final kind in favorites) MomentSign(kind, size: 24)],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      _Show.postcard => Padding(
        padding: const EdgeInsets.all(MolyTokens.spaceMd),
        child: Center(
          child: MolyPostcard(
            frame: style.frame,
            signature: s.fromPartner(partner.nickname),
            child: MolyCharacter(look: partner.look, pose: Pose.of(partner.status)),
          ),
        ),
      ),
      _Show.widget => Padding(
        padding: const EdgeInsets.all(MolyTokens.spaceMd),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: MolyTokens.spaceMd,
          children: [
            Flexible(
              flex: 2,
              child: WidgetPicture(partner: partner, look: app),
            ),
            Flexible(
              child: WidgetPicture(
                partner: partner,
                look: app.copyWith(design: 'moonlight'),
                size: WidgetSize.small,
              ),
            ),
          ],
        ),
      ),
    };
  }
}

/// Page, panel and accent of a palette in one small picture.
class _Swatch extends StatelessWidget {
  const _Swatch(this.palette);

  final MolyPalette palette;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: palette.surface,
    child: Column(
      children: [
        const Spacer(),
        Expanded(
          child: FittedBox(child: CircleAvatar(backgroundColor: palette.primary)),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: ColoredBox(color: palette.widget, child: const SizedBox.expand()),
        ),
      ],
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
  const _Accent({required this.palette, required this.accent, required this.locked, required this.onChanged});

  final MolyPalette palette;
  final Color? accent;
  final PlanLevel? locked;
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MolyHeading(s.accent, body: locked == null ? null : s.includedIn(planName(s, locked!.name))),
        Row(
          spacing: MolyTokens.spaceSm,
          children: [
            CircleAvatar(backgroundColor: color ?? palette.primary),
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
            child: TextButton(onPressed: () => onChanged(null), child: Text(s.accentNone)),
          ),
      ],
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
