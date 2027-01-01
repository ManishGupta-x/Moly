import 'dart:math';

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
import '../../core/state/appearance.dart';
import '../../core/state/hearts.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_character.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/names.dart';
import '../../shared/components/room_header.dart';
import '../../shared/components/sections.dart';

/// Changes the character, for the first time right after the account was created.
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

  /// The made-up partner, while looking around. A real one chooses for themselves.
  late Look? _sample = switch (ref.read(molyProvider)) {
    MolyState(previewing: true, :final pair?) => pair.partner.look,
    _ => null,
  };

  /// Right after the account was created there is nothing to go back to. Decided once, so that nothing changes while
  /// the page leaves.
  late final bool _canGoBack = ModalRoute.of(context)?.canPop ?? false;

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
      if (_sample case final sample?) moly.chooseSample(sample.choices['base']!);
      await moly.saveCharacter(name, look);
      // The first time there is nothing to go back to. The router picks the right place.
      if (mounted) context.canPop() ? context.pop() : context.go('/');
    } on ApiFailure catch (failure) {
      if (mounted) showNote(context, failureText(s, failure), kind: NoteKind.problem);
    }
  }

  /// As one of the two characters, or in an avatar. That hides the outfit, so one that was only tried goes back.
  Look _as(Look look, String choice, Set<String> avatars) => avatars.contains(choice)
      ? look
            .with_('avatar', choice)
            .with_('outfitColor', _profile?.look.choices['outfitColor'] ?? look.choices['outfitColor']!)
      : look.without('avatar').with_('base', choice);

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

    // Avatars stand next to the two characters for whoever owns some. Each brings its own clothes.
    final avatars = {
      if (ref.watch(heartsModeProvider) == HeartsMode.server)
        for (final item in ref.watch(heartsProvider)?.owned ?? const <ShopItem>{})
          if (item.drawn && item.kind == ItemKind.avatar) item.name,
      ?_profile?.look.avatar,
    };
    final dressed = look.avatar != null;
    final outfit = look.choices['outfitColor'];
    // An outfit from an earlier plan may stay. Only a new one needs the plan.
    final blocked = outfit == _profile?.look.choices['outfitColor'] ? null : lock(outfit);
    final room = ref.watch(styleProvider).roomAt(MediaQuery.platformBrightnessOf(context), DateTime.now());
    final patterned = manifest.options['outfitColor']!.where(Catalog.outfits.containsKey).toList();
    final below = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Stays in sight, so that every choice can be seen on the character at once.
              RoomHeader(
                stays: true,
                bar: _canGoBack ? const MolyTopBar() : const SizedBox.shrink(),
                builder: (context, _) => InRoom(
                  room: room,
                  top: 4, // beside the arrow, not below it
                  child: MolyCharacter(look: look, pose: Pose.awake, beat: 0),
                ),
              ),
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Inset(
                          child: Semantics(
                            header: true,
                            child: Text(s.characterTitle, style: context.text.headlineMedium),
                          ),
                        ),
                        Inset(child: Text(s.characterHint, style: context.text.bodySmall)),
                        const SizedBox(height: MolyTokens.spaceMd),
                        Inset(
                          child: TextField(
                            key: const ValueKey('nickname'),
                            controller: _nickname,
                            focusNode: _nameField,
                            textCapitalization: TextCapitalization.words,
                            inputFormatters: [LengthLimitingTextInputFormatter(24)],
                            decoration: InputDecoration(labelText: s.nicknameLabel, errorText: _error),
                            // The button floats above the keyboard, and the name stays above the button.
                            scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
                          ),
                        ),
                        const SizedBox(height: MolyTokens.spaceMd),
                        CardList(
                          children: [
                            // The manifest decides which options exist, so a new one only needs a name here.
                            for (final MapEntry(key: option, value: all) in manifest.options.entries)
                              if (option == 'base')
                                _Option(
                                  name: s.optionBase,
                                  choices: [...all, ...avatars],
                                  selected: look.avatar ?? look.choices['base'],
                                  color: (_) => null,
                                  preview: (choice) => _as(look, choice, avatars),
                                  onChoose: (choice) => setState(() => _look = _as(look, choice, avatars)),
                                )
                              else if (option != 'avatar' && !(dressed && option == 'outfitColor'))
                                _Option(
                                  name: names[option] ?? option,
                                  choices: [
                                    for (final choice in all)
                                      // The patterned outfits have a shelf of their own. A hair color is called rose, too.
                                      if (option != 'outfitColor' || !Catalog.outfits.containsKey(choice)) choice,
                                  ],
                                  selected: look.choices[option],
                                  color: (choice) => manifest.tint(option, choice),
                                  preview: (choice) => look.with_(option, choice),
                                  onChoose: (choice) => setState(() => _look = look.with_(option, choice)),
                                ),
                            if (_sample case final sample?)
                              _Option(
                                name: s.previewPartner('Juno'),
                                choices: manifest.options['base']!,
                                selected: sample.choices['base'],
                                color: (_) => null,
                                preview: (choice) => sample.with_('base', choice),
                                onChoose: (choice) => setState(() => _sample = sample.with_('base', choice)),
                              ),
                          ],
                        ),
                        if (!dressed) ...[
                          Inset(child: MolyHeading(s.outfitSets, body: s.outfitSetsBody)),
                          Shelf(
                            name: 'outfits',
                            selected: max(0, patterned.indexOf(outfit ?? '')),
                            children: [
                              for (final id in patterned)
                                PictureChoice(
                                  key: ValueKey('outfit-$id'),
                                  label: themeName(s, id),
                                  selected: outfit == id,
                                  locked: lock(id),
                                  namesPlan: false,
                                  onTap: () => setState(() => _look = look.with_('outfitColor', id)),
                                  picture: ColoredBox(
                                    color: context.colors.secondary,
                                    child: MolyCharacter(look: look.with_('outfitColor', id), pose: Pose.awake),
                                  ),
                                ),
                            ],
                          ),
                        ],
                        SizedBox(height: below + 124), // for the bar
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          BottomBar(
            bar: FloatingBar(
              hint: blocked == null ? null : s.lockedApply(planName(s, blocked.name)),
              child: blocked == null
                  ? MolyButton(s.characterSave, onPressed: () => _save(look))
                  : MolyButton(s.seePlans, onPressed: () => context.push('/plans?plan=${blocked.name}')),
            ),
          ),
        ],
      ),
    );
  }
}

/// One row of the card: what is chosen, and everything it can be. Swiped sideways where the phone is narrow.
class _Option extends StatelessWidget {
  const _Option({
    required this.name,
    required this.choices,
    required this.selected,
    required this.color,
    required this.preview,
    required this.onChoose,
  });

  final String name;
  final List<String> choices;
  final String? selected;

  /// Null for a choice that isn't a colour. That one is shown as a person.
  final Color? Function(String choice) color;
  final Look Function(String choice) preview;
  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(MolyTokens.spaceMd, 8, MolyTokens.spaceMd, 0),
        child: Text(name, style: context.text.labelMedium!.copyWith(fontWeight: FontWeight.w600)),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 4),
        child: Row(
          spacing: 4,
          children: [
            for (final (i, choice) in choices.indexed)
              _Choice(
                label: Strings.of(context).choiceLabel(name, i + 1, choices.length),
                selected: choice == selected,
                color: color(choice),
                preview: color(choice) == null ? preview(choice) : null,
                onTap: () => onChoose(choice),
              ),
          ],
        ),
      ),
    ],
  );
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
            ? MolyAvatar(look: preview!, size: 56)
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
