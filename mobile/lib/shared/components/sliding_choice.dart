import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';

/// One of two to four short things, side by side. The highlight slides to the chosen one, like in the tabs.
class SlidingChoice<T extends Enum> extends StatelessWidget {
  const SlidingChoice({
    required this.name,
    required this.options,
    required this.selected,
    required this.onChoose,
    this.onCard = false,
    this.badges = const {},
    super.key,
  });

  /// Each option gets the key `name-option`.
  final String name;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChoose;

  /// Tints the track, which has the color of a card and couldn't be seen on one.
  final bool onCard;

  /// A few words in a small pill behind an option.
  final Map<T, String> badges;

  static const _inset = 4.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Large words need more than a third of the width.
    if (MediaQuery.textScalerOf(context).scale(1) > 1.3) {
      return Wrap(
        spacing: MolyTokens.spaceSm,
        runSpacing: MolyTokens.spaceSm,
        children: [
          for (final MapEntry(key: option, value: label) in options.entries)
            ChoiceChip(
              key: ValueKey('$name-${option.name}'),
              label: Text([label, ?badges[option]].join(' · ')),
              selected: option == selected,
              onSelected: (_) => onChoose(option),
            ),
        ],
      );
    }
    final at = options.keys.toList().indexOf(selected);
    return Container(
      height: MolyTokens.minTapSize,
      decoration: ShapeDecoration(
        color: onCard
            ? Color.alphaBlend(context.moly.fill.withValues(alpha: 0.12), colors.secondary)
            : colors.secondary,
        shape: const StadiumBorder(),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final width = (box.maxWidth - 2 * _inset) / options.length;
          return Stack(
            children: [
              AnimatedPositionedDirectional(
                duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                start: _inset + at * width,
                width: width,
                top: _inset,
                bottom: _inset,
                child: DecoratedBox(
                  decoration: ShapeDecoration(color: context.moly.fill, shape: const StadiumBorder()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _inset),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final MapEntry(key: option, value: label) in options.entries)
                      Expanded(
                        child: Semantics(
                          key: ValueKey('$name-${option.name}'),
                          button: true,
                          selected: option == selected,
                          label: [label, ?badges[option]].join('. '),
                          excludeSemantics: true,
                          onTap: () => onChoose(option),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onChoose(option),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  spacing: 6,
                                  children: [
                                    AnimatedDefaultTextStyle(
                                      duration: context.feedback,
                                      style: context.text.labelMedium!.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: option == selected ? colors.onPrimary : colors.onSecondary,
                                      ),
                                      child: Text(label, maxLines: 1),
                                    ),
                                    if (badges[option] case final badge?) _Badge(badge, on: option == selected),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Turns its colors around on the highlight, so that it can be read on both.
class _Badge extends StatelessWidget {
  const _Badge(this.words, {required this.on});

  final String words;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final (back, front) = (context.moly.fill, context.colors.onPrimary);
    return AnimatedContainer(
      duration: context.feedback,
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: ShapeDecoration(color: on ? front : back, shape: const StadiumBorder()),
      child: Text(
        words,
        maxLines: 1,
        style: context.text.labelSmall!.copyWith(
          fontSize: 11,
          height: 15 / 11,
          fontWeight: FontWeight.w700,
          color: on ? back : front,
        ),
      ),
    );
  }
}
