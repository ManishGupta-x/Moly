import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/appearance.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'moments.dart';
import 'moly_character.dart';

/// The shared room: partner on the left, you on the right. Fills the height it gets and shows less of the room
/// when that is little. The rug and both people always stay in the picture.
class CoupleScene extends ConsumerWidget {
  const CoupleScene({
    required this.pair,
    this.bubbles = true,
    this.room,
    this.closeness = 0,
    this.behind,
    this.above,
    this.outfit,
    this.onPartner,
    this.onMe,
    super.key,
  });

  final Pair pair;
  final bool bubbles;

  /// Null for the room this phone chose.
  final String? room;

  /// From 0, where each has their own half of the room, to 1, where they sit side by side.
  final double closeness;

  /// Drawn in the room, but behind the two and what they say.
  final Widget? behind;

  /// Small, in the middle above the two heads, next to what they say. It fades while they move closer together.
  final Widget? above;

  /// Puts both in this outfit, to show it. Null for what they wear.
  final String? outfit;
  final VoidCallback? onPartner;
  final VoidCallback? onMe;

  /// Whether a scene of this size has room for what the two say. Where it hasn't, the words belong next to it.
  static bool speaks(BuildContext context, Size size) =>
      size.height - _person(size) > 110 && MediaQuery.textScalerOf(context).scale(1) < 1.3;

  static double _person(Size size) => min(size.width * 0.5, size.height * 0.8);

  /// How far the hair reaches above the feet, as a part of the picture's size.
  static const _head = 0.88;

  /// All room pictures share this size, and the line where the feet stand.
  static const _width = 1290.0, _height = 1500.0, _feet = 1345.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = this.room ?? ref.watch(styleProvider).roomAt(MediaQuery.platformBrightnessOf(context), DateTime.now());
    return LayoutBuilder(
      builder: (context, box) {
        final scale = max(box.maxWidth / _width, box.maxHeight / _height);
        // A little floor below the feet, the rest of the room above.
        final feet = max(box.maxHeight * 0.93, box.maxHeight - (_height - _feet) * scale);
        final size = _person(box.biggest);
        final speaks = bubbles && CoupleScene.speaks(context, box.biggest);
        double gapAt(double closeness) =>
            max(0.0, box.maxWidth / 2 - size) * (0.35 + 0.65 * closeness) + size * 0.15 * closeness;
        final gap = gapAt(closeness);
        // What stands between the two bubbles keeps about sixty points for itself.
        final widest = above == null ? size : min(size, box.maxWidth - 60 - 2 * gapAt(0) - size);
        // When the two come closer, what they say stays as large as it is, and its bubble makes room to its side.
        final aside = max(0.0, widest + 4 - (box.maxWidth - 2 * gap - size)) / 2;
        return ClipRect(
          child: Stack(
            children: [
              Positioned(
                left: (box.maxWidth - _width * scale) / 2,
                top: min(0, feet - _feet * scale),
                width: _width * scale,
                height: _height * scale,
                child: AnimatedSwitcher(
                  duration: context.feedback,
                  child: Image.asset(
                    'assets/images/room_$room.webp',
                    key: ValueKey(room),
                    fit: BoxFit.fill,
                    width: _width * scale,
                    height: _height * scale,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              // Always there, even when empty. A place that comes and goes would make both people start anew.
              Positioned.fill(child: IgnorePointer(child: behind)),
              Positioned(
                left: gap,
                width: size,
                bottom: box.maxHeight - feet - size * 0.06,
                child: _figure(context, pair.partner, speaks ? widest : null, -aside, partner: true),
              ),
              Positioned(
                right: gap,
                width: size,
                bottom: box.maxHeight - feet - size * 0.06,
                child: _figure(context, pair.me, speaks ? widest : null, aside, partner: false),
              ),
              if (above case final above?)
                Positioned(
                  left: 0,
                  right: 0,
                  // As high as the bubbles. In a low room it slides down between the heads, clear of the top bar.
                  top: max(MediaQuery.paddingOf(context).top + 50, feet - size * _head - 50),
                  child: Opacity(
                    opacity: (1 - 3 * closeness).clamp(0, 1),
                    child: IgnorePointer(
                      ignoring: closeness > 0.3,
                      child: Center(child: above),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// [widest] is the room for what they say. Null where the words belong next to the scene. [aside] moves only the bubble.
  Widget _figure(BuildContext context, Person person, double? widest, double aside, {required bool partner}) {
    final s = Strings.of(context);
    final label = '${partner ? person.nickname : s.you}. ${statusText(s, person.status)}';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.translate(
          offset: Offset(aside, 0),
          child: AnimatedSwitcher(
            duration: context.feedback * 2,
            child: switch ((widest, person.status)) {
              (final widest?, final status?) => ConstrainedBox(
                key: ValueKey(status.kind),
                constraints: BoxConstraints(maxWidth: widest),
                child: _Bubble(status, tip: -aside),
              ),
              _ => const SizedBox.shrink(),
            },
          ),
        ),
        Semantics(
          label: label,
          button: (partner ? onPartner : onMe) != null,
          excludeSemantics: true,
          onTap: partner ? onPartner : onMe,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: partner ? onPartner : onMe,
            child: MolyCharacter(
              look: outfit == null ? person.look : person.look.with_('outfitColor', outfit!),
              pose: Pose.of(person.status),
              beat: partner ? 0 : 1,
            ),
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.status, {required this.tip});

  final Status status;

  /// How far from its middle it points, so that it always points at the head.
  final double tip;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6), // the tip reaches into it
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: Color.lerp(context.moly.postcard, Colors.white, 0.6),
        shape: _Speech(tip),
        shadows: const [MolyTokens.postcardShadow],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 7,
          children: [
            // By day and by night the bubble is light, so the sign keeps its own colour.
            Icon(
              (status.kind ?? StatusKind.missingYou).sign.$1,
              size: 17,
              color: (status.kind ?? StatusKind.missingYou).sign.$2,
            ),
            Flexible(
              // Long words become a little smaller and are never cut off.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  statusText(Strings.of(context), status),
                  maxLines: 1,
                  style: context.text.labelSmall!.copyWith(color: context.moly.onPostcard, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A pill with a small tip towards the one who speaks.
class _Speech extends ShapeBorder {
  const _Speech(this.tip);

  final double tip;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final reach = max(0.0, rect.width / 2 - 22);
    final (x, y) = (rect.center.dx - 6 + tip.clamp(-reach, reach), rect.bottom);
    final point = Path()
      ..moveTo(x - 8, y - 2)
      ..quadraticBezierTo(x - 2, y + 2, x + 1, y + 7)
      ..quadraticBezierTo(x + 3, y + 2, x + 8, y - 2)
      ..close();
    return Path.combine(
      PathOperation.union,
      Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2))),
      point,
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}
