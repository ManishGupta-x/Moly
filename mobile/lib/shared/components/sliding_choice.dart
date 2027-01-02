import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';
import 'liveliness.dart';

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
        color: onCard ? context.moly.fill.withValues(alpha: 0.12).over(colors.secondary) : colors.secondary,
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

/// Turns its colors around on the highlight, so that it can be read on both. Until its option is chosen it hops now and
/// then while a light passes over it. Being chosen is worth one more hop, and after that it rests.
class _Badge extends ConsumerStatefulWidget {
  const _Badge(this.words, {required this.on});

  final String words;
  final bool on;

  @override
  ConsumerState<_Badge> createState() => _BadgeState();
}

class _BadgeState extends ConsumerState<_Badge> with SingleTickerProviderStateMixin {
  /// When the hop begins and ends. The rest of the time nothing moves.
  static const _from = 0.2, _to = 0.48;

  late final _time = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));

  @override
  void didUpdateWidget(_Badge old) {
    super.didUpdateWidget(old);
    if (widget.on == old.on) return;
    _time.value = _from;
    if (widget.on && !MediaQuery.disableAnimationsOf(context)) unawaited(_time.animateTo(_to));
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (back, front) = (context.moly.fill, context.colors.onPrimary);
    final still = MediaQuery.disableAnimationsOf(context);
    if (ref.watch(livelyProvider) && !still && !widget.on && !_time.isAnimating) _time.repeat();
    if (still && _time.isAnimating) _time.reset();
    return AnimatedBuilder(
      animation: _time,
      builder: (context, pill) {
        final hop = ((_time.value - _from) / (_to - _from)).clamp(0.0, 1.0);
        return Transform.rotate(
          angle: 0.1 * sin(4 * pi * hop) * (1 - hop),
          child: Transform.scale(
            scale: 1 + 0.12 * sin(pi * hop),
            alignment: AlignmentDirectional.centerStart, // away from the word in front of it
            child: CustomPaint(
              foregroundPainter: _Light(hop, widget.on ? back.withValues(alpha: 0.3) : front.withValues(alpha: 0.5)),
              child: pill,
            ),
          ),
        );
      },
      child: AnimatedContainer(
        duration: context.feedback,
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: ShapeDecoration(color: widget.on ? front : back, shape: const StadiumBorder()),
        child: Text(
          widget.words,
          maxLines: 1,
          style: context.text.labelSmall!.copyWith(
            fontSize: 11,
            height: 15 / 11,
            fontWeight: FontWeight.w700,
            color: widget.on ? back : front,
          ),
        ),
      ),
    );
  }
}

/// A slanted light that passes over a pill, from one end to the other.
class _Light extends CustomPainter {
  const _Light(this.at, this.color);

  /// From 0 to 1. It can't be seen at either.
  final double at;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (at <= 0 || at >= 1) return;
    final width = size.height * 1.3;
    final band = Rect.fromLTWH((size.width + 2 * width) * at - width, 0, width, size.height);
    final none = color.withValues(alpha: 0);
    canvas
      ..clipRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height / 2)))
      ..skew(-0.35, 0)
      ..drawRect(band, Paint()..shader = LinearGradient(colors: [none, color, none]).createShader(band));
  }

  @override
  bool shouldRepaint(_Light old) => old.at != at || old.color != color;
}
