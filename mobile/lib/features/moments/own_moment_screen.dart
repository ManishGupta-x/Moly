import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/appearance.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/liveliness.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/sections.dart';
import '../../shared/components/sliding_choice.dart';

enum _Signs { pictures, emoji }

/// Asks for a name and a picture. It gives back the moment that was made or changed, and null when nothing was, or when it
/// was deleted.
Future<OwnMoment?> nameMoment(BuildContext context, [OwnMoment? before]) =>
    context.push<OwnMoment>('${Uri(path: '/own-moment', queryParameters: {'of': ?before?.id})}');

/// A moment that somebody names themself, with one of Moly's drawings or an emoji. It is kept on this phone, and nothing is
/// shared yet.
class OwnMomentScreen extends ConsumerStatefulWidget {
  const OwnMomentScreen({this.before, super.key});

  /// The one to change. Null for a new one.
  final OwnMoment? before;

  @override
  ConsumerState<OwnMomentScreen> createState() => _OwnMomentScreenState();
}

class _OwnMomentScreenState extends ConsumerState<OwnMomentScreen> {
  late final _title = TextEditingController(text: widget.before?.title);
  late String _sign = widget.before?.sign ?? StatusKind.loveYou.icon;
  late _Signs _show = OwnMoment.isEmoji(_sign) ? _Signs.emoji : _Signs.pictures;
  final _titleField = FocusNode();
  final _other = TextEditingController();

  /// What two people may be up to that has no drawing. Every other one is on the phone's own keyboard.
  static const _emoji = [
    '🍳', '🛒', '🧹', '🧺', '🛁', '🏡', //
    '🚗', '🚲', '🏃', '⚽', '🏏', '🏀',
    '🎾', '🏊', '🧘', '💃', '🎵', '🎸',
    '🎨', '📚', '💻', '📸', '🎬', '🎉',
    '🎂', '🍕', '🍦', '🧋', '🍷', '🧸',
    '👶', '🐶', '🐱', '🌳', '⛺', '🌊',
    '🙏', '🥱', '😴', '🤒', '😢', '😡',
    '🥰', '😘', '🤗', '🌹', '🎁', '✨',
  ];

  @override
  void dispose() {
    _title.dispose();
    _titleField.dispose();
    _other.dispose();
    super.dispose();
  }

  void _choose(String sign) {
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    _other.clear();
    setState(() => _sign = sign);
  }

  Future<void> _save() async {
    final own = OwnMoment.from(_short(_title.text.trim()).trim(), _sign);
    if (own == null) return _titleField.requestFocus();
    await ref.read(appearanceProvider.notifier).keepOwn(own, before: widget.before);
    if (mounted) context.pop(own);
  }

  Future<void> _delete(OwnMoment own) async {
    final s = Strings.of(context);
    final yes = await ask(context, title: s.presetDeleteTitle(own.title), body: s.ownDeleteBody, yes: s.presetDelete);
    if (!yes) return;
    await ref.read(appearanceProvider.notifier).dropOwn(own);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final chosen = OwnMoment(_title.text, _sign);
    return MolyPage(
      title: s.ownPage,
      bar: FloatingBar(
        child: MolyButton(s.save, key: const ValueKey('own-save'), onPressed: _save),
      ),
      children: [
        const SizedBox(height: MolyTokens.spaceSm),
        Center(
          child: Container(
            width: 116,
            height: 116,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Color.lerp(context.colors.secondary, context.moly.glow, 0.35),
              shape: BoxShape.circle,
            ),
            child: AnimatedSwitcher(
              duration: context.feedback,
              child: LivelyThing(key: ValueKey(_sign), sways: true, child: MomentPicture(chosen, size: 72)),
            ),
          ),
        ),
        const SizedBox(height: MolyTokens.spaceMd),
        TextField(
          key: const ValueKey('own-title'),
          controller: _title,
          focusNode: _titleField,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [
            // Not while a keyboard is still putting a word together, as for Japanese.
            TextInputFormatter.withFunction((_, text) {
              final short = _short(text.text);
              return text.isComposingRangeValid || short == text.text
                  ? text
                  : TextEditingValue(
                      text: short,
                      selection: TextSelection.collapsed(offset: short.length),
                    );
            }),
          ],
          decoration: InputDecoration(labelText: s.presetName, hintText: s.ownHint),
          // Save floats above the keyboard, and the name stays above that.
          scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
        ),
        const SizedBox(height: MolyTokens.spaceLg),
        SlidingChoice(
          name: 'signs',
          selected: _show,
          options: {_Signs.pictures: s.ownPictures, _Signs.emoji: s.ownEmoji},
          onChoose: (show) => setState(() => _show = show),
        ),
        const SizedBox(height: MolyTokens.spaceMd),
        AnimatedSwitcher(
          duration: context.feedback,
          layoutBuilder: (now, before) => Stack(alignment: Alignment.topCenter, children: [...before, ?now]),
          child: _show == _Signs.pictures
              ? _Grid(
                  key: const ValueKey('pictures'),
                  children: [
                    for (final kind in StatusKind.values)
                      _Sign(
                        key: ValueKey('sign-${kind.icon}'),
                        label: kind.label(s),
                        selected: _sign == kind.icon,
                        onTap: () => _choose(kind.icon),
                        child: MomentPicture(kind, size: 42),
                      ),
                  ],
                )
              : Column(
                  key: const ValueKey('emoji'),
                  spacing: MolyTokens.spaceMd,
                  children: [
                    _Grid(
                      children: [
                        for (final emoji in _emoji)
                          _Sign(
                            key: ValueKey('sign-$emoji'),
                            label: emoji,
                            selected: _sign == emoji,
                            onTap: () => _choose(emoji),
                            child: Emoji(emoji, size: 38),
                          ),
                      ],
                    ),
                    TextField(
                      key: const ValueKey('own-emoji'),
                      controller: _other,
                      inputFormatters: [TextInputFormatter.withFunction((_, text) => _lastEmoji(text))],
                      decoration: InputDecoration(labelText: s.ownAnyEmoji),
                      onChanged: (emoji) {
                        if (emoji.isNotEmpty) setState(() => _sign = emoji);
                      },
                      scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
                    ),
                  ],
                ),
        ),
        if (widget.before case final own?)
          Padding(
            padding: const EdgeInsets.only(top: MolyTokens.spaceMd),
            child: Center(
              child: TextButton(
                key: const ValueKey('own-delete'),
                onPressed: () => _delete(own),
                child: Text(s.presetDelete),
              ),
            ),
          ),
      ],
    );
  }

  /// As much of a name as there is room for. Chinese, Japanese and Korean letters and emojis are twice as wide as others.
  static String _short(String name) {
    var (short, room) = ('', OwnMoment.longestTitle);
    for (final letter in name.replaceAll(RegExp(r'[\x00-\x1f\x7f-\x9f]'), ' ').characters) {
      room -= letter.runes.first < 0x1100 || letter.runes.first == 0x2019 ? 1 : 2;
      if (room < 0 || short.length + letter.length > 20) break;
      short += letter;
    }
    return short;
  }

  /// Letters stay out, and a second emoji takes the place of the first.
  static TextEditingValue _lastEmoji(TextEditingValue text) {
    final emoji = text.text.characters.where(OwnMoment.isEmoji).lastOrNull ?? '';
    return TextEditingValue(
      text: emoji,
      selection: TextSelection.collapsed(offset: emoji.length),
    );
  }
}

/// As many squares in a row as can still be hit well.
class _Grid extends StatelessWidget {
  const _Grid({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = max(1, box.maxWidth ~/ (MolyTokens.minTapSize + MolyTokens.spaceSm));
      return GridView.count(
        crossAxisCount: columns,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(), // the page scrolls
        padding: EdgeInsets.zero,
        mainAxisSpacing: MolyTokens.spaceXs,
        crossAxisSpacing: MolyTokens.spaceXs,
        children: children,
      );
    },
  );
}

class _Sign extends StatelessWidget {
  const _Sign({required this.label, required this.selected, required this.onTap, required this.child, super.key});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(MolyTokens.radiusButton),
      child: AnimatedContainer(
        duration: context.feedback,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(MolyTokens.radiusButton),
          border: Border.all(color: selected ? context.colors.primary : Colors.transparent, width: 2.5),
        ),
        child: LivelyThing(sways: selected, child: child),
      ),
    ),
  );
}
