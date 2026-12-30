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
    super.key,
  });

  /// Each option gets the key `name-option`.
  final String name;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChoose;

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
              label: Text(label),
              selected: option == selected,
              onSelected: (_) => onChoose(option),
            ),
        ],
      );
    }
    final at = options.keys.toList().indexOf(selected);
    return Container(
      height: MolyTokens.minTapSize,
      decoration: ShapeDecoration(color: colors.secondary, shape: const StadiumBorder()),
      child: LayoutBuilder(
        builder: (context, box) {
          final width = (box.maxWidth - 2 * _inset) / options.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                left: _inset + at * width,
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
                          label: label,
                          excludeSemantics: true,
                          onTap: () => onChoose(option),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onChoose(option),
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: context.feedback,
                                style: context.text.labelMedium!.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: option == selected ? colors.onPrimary : colors.onSecondary,
                                ),
                                child: Text(label, maxLines: 1),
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
