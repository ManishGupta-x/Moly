import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/vivid.dart';

/// How far someone is on the way in: a line that fills up behind a small heart. The heart sets off from where the step
/// before left it, so the steps look like one way although each is a page of its own.
class ProgressTrack extends StatelessWidget {
  const ProgressTrack({required this.step, required this.of, required this.from, super.key});

  final int step;
  final int of;

  /// The step that someone comes from. Zero in the beginning.
  final int from;

  static const _done = Vivid(0xFFF6005C);

  @override
  Widget build(BuildContext context) {
    final count = Strings.of(context).stepOf(step, of);
    return Semantics(
      label: count,
      excludeSemantics: true,
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 24,
              // It fills up the way people read.
              child: Transform.flip(
                flipX: Directionality.of(context) == TextDirection.rtl,
                child: TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 1000),
                  builder: (context, t, _) {
                    // Waits until the page is there, then goes, then beats once.
                    final way = Curves.easeInOutCubic.transform(const Interval(0.22, 0.8).transform(t));
                    final beat = sin(pi * const Interval(0.72, 1).transform(t));
                    final at = (from + (step - from) * way) / of;
                    return LayoutBuilder(
                      builder: (context, box) => Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (final (width, color) in [
                            (box.maxWidth, Colors.white.withValues(alpha: 0.8)),
                            (box.maxWidth * at, _done),
                          ])
                            Positioned(
                              left: 0,
                              top: 9.25,
                              width: width,
                              height: 5.5,
                              child: DecoratedBox(
                                decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
                              ),
                            ),
                          Positioned(
                            left: box.maxWidth * at - 10,
                            top: 2,
                            child: Transform.rotate(
                              angle: 0.2,
                              child: Transform.scale(
                                scale: 1 + 0.35 * beat,
                                child: const VividIcon(Icons.favorite_rounded, size: 20, color: _done),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 22),
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3, // the line keeps its room
            child: Text(
              count,
              style: phoneFont(
                const TextStyle(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600, color: Color(0xFF6B2A40)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
