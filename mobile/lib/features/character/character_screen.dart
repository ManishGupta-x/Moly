import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog.g.dart';
import '../../core/character_art.dart';
import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/network/api_client.dart';
import '../../core/state/access.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/legal.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_character.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moly_postcard.dart';
import '../../shared/components/names.dart';

/// Creates the character the first time and edits it later.
class CharacterScreen extends ConsumerStatefulWidget {
  const CharacterScreen({super.key});

  @override
  ConsumerState<CharacterScreen> createState() => _CharacterScreenState();
}

class _CharacterScreenState extends ConsumerState<CharacterScreen> {
  late final _profile = ref.read(molyProvider).profile;
  late final _nickname = TextEditingController(text: _profile?.nickname);
  final _nameField = FocusNode();
  late Look? _look = _profile?.look;
  String? _error;

  /// Someone new who came in by "sign in" was never asked about the terms. Nobody gets further without them.
  late final bool _asks = switch (ref.read(molyProvider)) {
    MolyState(phase: Phase.needsCharacter, agreed: false) => true,
    _ => false,
  };
  bool _agreed = false;
  int _reminders = 0;

  @override
  void initState() {
    super.initState();
    if (_profile == null) _suggest();
  }

  /// A new account starts with the character from the preview. Nothing is saved before the button is tapped.
  Future<void> _suggest() async {
    final guest = await ref.read(molyProvider.notifier).guestCharacter;
    if (guest == null || !mounted || _look != null || _nickname.text.isNotEmpty) return;
    setState(() {
      _look = guest.look;
      _nickname.text = guest.nickname;
    });
  }

  @override
  void dispose() {
    _nickname.dispose();
    _nameField.dispose();
    super.dispose();
  }

  Future<void> _save(Look look) async {
    final s = Strings.of(context);
    final name = _nickname.text.trim();
    setState(() => _error = name.isEmpty ? s.nicknameMissing : null);
    if (_error != null) {
      // The field may have scrolled away, and the button would seem to do nothing.
      if (_nameField.context case final field?) await Scrollable.ensureVisible(field, alignment: 0.3);
      return _nameField.requestFocus();
    }
    final moly = ref.read(molyProvider.notifier);
    try {
      if (_asks) await moly.agree();
      await moly.saveCharacter(name, look);
      // The first time there is nothing to go back to. The router picks the right place.
      if (mounted) context.canPop() ? context.pop() : context.go('/');
    } on ApiFailure catch (failure) {
      if (mounted) showNote(context, failureText(s, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final manifest = ref.watch(manifestProvider).value;
    if (manifest == null) return const Scaffold();
    final look = _look ?? manifest.defaults;
    final names = {
      'base': s.optionBase,
      'skin': s.optionSkin,
      'hairColor': s.optionHairColor,
      'outfitColor': s.optionOutfitColor,
    };
    final level = ref.watch(accessProvider).level;
    PlanLevel? lock(String? outfit) {
      final needed = Catalog.outfits[outfit] ?? PlanLevel.fond;
      return needed.index > level.index ? needed : null;
    }

    final outfit = look.choices['outfitColor'];
    // An outfit from an earlier plan may stay. Only a new one needs the plan.
    final blocked = outfit == _profile?.look.choices['outfitColor'] ? null : lock(outfit);
    return MolyPage(
      title: s.characterTitle,
      actions: [
        if (_asks) ...[
          MolyPanel(
            padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: MolyTokens.spaceSm),
            child: AgreeBox(
              agreed: _agreed,
              reminders: _reminders,
              onChanged: (on) {
                hideNote();
                setState(() => _agreed = on);
              },
            ),
          ),
          const PrivacyLine(),
        ],
        if (blocked != null) ...[
          Text(s.lockedApply(planName(s, blocked.name)), textAlign: TextAlign.center, style: context.text.bodySmall),
          MolyButton(s.seePlans, onPressed: () => context.push('/plans')),
        ] else
          MolyButton(
            s.characterSave,
            onPressed: () => _save(look),
            onLocked: _asks && !_agreed
                ? () {
                    setState(() => _reminders++);
                    showNote(context, s.agreeMissing, low: true);
                  }
                : null,
          ),
        // The way out for someone who doesn't agree.
        if (_asks)
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton(onPressed: ref.read(molyProvider.notifier).logOut, child: Text(s.logOut)),
              TextButton(onPressed: () => context.push('/delete-account'), child: Text(s.deleteAccount)),
            ],
          ),
      ],
      children: [
        Text(s.characterHint),
        const SizedBox(height: MolyTokens.spaceMd),
        Center(
          child: SizedBox(
            width: heroWidth(context) * 0.75,
            child: ListenableBuilder(
              listenable: _nickname,
              builder: (context, _) => MolyPostcard(
                signature: _nickname.text.trim().isEmpty ? null : s.fromPartner(_nickname.text.trim()),
                child: MolyCharacter(look: look, pose: Pose.awake),
              ),
            ),
          ),
        ),
        const SizedBox(height: MolyTokens.spaceLg),
        TextField(
          key: const ValueKey('nickname'),
          controller: _nickname,
          focusNode: _nameField,
          textCapitalization: TextCapitalization.words,
          inputFormatters: [LengthLimitingTextInputFormatter(24)],
          decoration: InputDecoration(labelText: s.nicknameLabel, errorText: _error),
        ),
        // The manifest decides which options exist, so a new one only needs a name here.
        for (final MapEntry(key: option, value: choices) in manifest.options.entries) ...[
          const SizedBox(height: MolyTokens.spaceMd),
          Text(names[option] ?? option, style: context.text.labelLarge),
          const SizedBox(height: MolyTokens.spaceXs),
          Wrap(
            spacing: MolyTokens.spaceSm,
            runSpacing: MolyTokens.spaceSm,
            children: [
              for (final (i, choice) in choices.indexed)
                if (!Catalog.outfits.containsKey(choice))
                  _Choice(
                    label: s.choiceLabel(
                      names[option] ?? option,
                      i + 1,
                      choices.where((c) => !Catalog.outfits.containsKey(c)).length,
                    ),
                    selected: look.choices[option] == choice,
                    color: manifest.tint(option, choice),
                    preview: manifest.tint(option, choice) == null ? look.with_(option, choice) : null,
                    onTap: () => setState(() => _look = look.with_(option, choice)),
                  ),
            ],
          ),
        ],
        MolyHeading(s.outfitSets, body: s.outfitSetsBody),
        TileGrid(
          children: [
            for (final id in manifest.options['outfitColor']!.where(Catalog.outfits.containsKey))
              PictureChoice(
                key: ValueKey('outfit-$id'),
                label: themeName(s, id),
                selected: outfit == id,
                locked: lock(id),
                onTap: () => setState(() => _look = look.with_('outfitColor', id)),
                picture: ColoredBox(
                  color: context.colors.secondary,
                  child: MolyCharacter(look: look.with_('outfitColor', id), pose: Pose.awake),
                ),
              ),
          ],
        ),
        const SizedBox(height: MolyTokens.spaceMd),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.selected, required this.onTap, this.color, this.preview});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;
  final Look? preview;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    selected: selected,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: context.feedback,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: selected ? context.colors.primary : Colors.transparent, width: 3),
        ),
        child: preview != null
            ? MolyAvatar(look: preview!, size: 72)
            : Container(
                width: MolyTokens.minTapSize - 12,
                height: MolyTokens.minTapSize - 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.colors.onSurface.withValues(alpha: 0.2)),
                ),
              ),
      ),
    ),
  );
}
