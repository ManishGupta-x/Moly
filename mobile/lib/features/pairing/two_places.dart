import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';
import '../../shared/components/liveliness.dart';
import '../../shared/components/moly_character.dart';

/// The two of you next to each other, in the same spot on every page until you are a pair. As long as nobody has come yet,
/// their place is kept free.
class TwoPlaces extends StatelessWidget {
  const TwoPlaces({
    required this.mine,
    this.partner,
    this.waiting = false,
    this.agreed = false,
    this.small = false,
    super.key,
  });

  final Look mine;

  /// Null while the place is free.
  final Person? partner;

  /// Something is under way, and the heart between you moves.
  final bool waiting;

  /// I have said yes.
  final bool agreed;

  /// While the keyboard needs the room.
  final bool small;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final size = small ? 72.0 : min(136.0, (box.maxWidth - 24) / 2);
        final heart = size * 0.32;
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              textDirection: TextDirection.ltr, // as at home, the partner sits on the left
              spacing: size * 0.12,
              children: [
                _place(context, size, partner?.nickname ?? s.pairPlace, switch (partner) {
                  null => _Free(size),
                  final partner => _Portrait(partner.look, size),
                }, quiet: partner == null),
                _place(context, size, s.you, _Portrait(mine, size, agreed: agreed)),
              ],
            ),
            Positioned(
              top: (size - heart) / 2,
              child: LivelyThing(
                sways: waiting,
                child: Container(
                  width: heart,
                  height: heart,
                  padding: EdgeInsets.only(top: heart * 0.05),
                  decoration: BoxDecoration(color: context.colors.secondary, shape: BoxShape.circle),
                  child: VividIcon(Icons.favorite_rounded, size: heart * 0.66, color: context.moly.fill),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _place(BuildContext context, double size, String name, Widget who, {bool quiet = false}) => SizedBox(
    width: size,
    child: Column(
      spacing: MolyTokens.spaceSm,
      children: [
        who,
        if (!small)
          Text(
            name,
            style: context.text.labelLarge!.copyWith(
              color: context.colors.onSurface.withValues(alpha: quiet ? 0.7 : 1),
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    ),
  );
}

class _Portrait extends StatelessWidget {
  const _Portrait(this.look, this.size, {this.agreed = false});

  final Look look;
  final double size;
  final bool agreed;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: context.colors.secondary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 16, offset: const Offset(0, 6)),
          ],
        ),
        child: MolyAvatar(
          look: look,
          size: size - 8,
          ground: Color.lerp(context.colors.secondary, context.moly.glow, 0.55),
        ),
      ),
      PositionedDirectional(
        end: 2,
        bottom: 2,
        child: AnimatedSwitcher(
          duration: context.feedback * 2,
          switchInCurve: Curves.easeOutBack,
          transitionBuilder: (sign, scale) => ScaleTransition(scale: scale, child: sign),
          child: agreed
              ? CircleAvatar(
                  radius: 15,
                  backgroundColor: context.moly.fill,
                  child: Icon(Icons.check_rounded, size: 20, color: context.colors.onPrimary),
                )
              : null,
        ),
      ),
    ],
  );
}

/// Somebody is still to come.
class _Free extends StatelessWidget {
  const _Free(this.size);

  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Dashes(context.moly.fill.withValues(alpha: 0.55), context.colors.secondary.withValues(alpha: 0.45)),
    child: SizedBox.square(
      dimension: size,
      child: Icon(Icons.person_rounded, size: size * 0.52, color: context.moly.fill.withValues(alpha: 0.32)),
    ),
  );
}

class _Dashes extends CustomPainter {
  const _Dashes(this.line, this.ground);

  final Color line;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Offset.zero & size;
    canvas.drawOval(circle, Paint()..color = ground);
    final pen = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    const dashes = 22;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(circle.deflate(1.5), 2 * pi * i / dashes, pi / dashes, false, pen);
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => old.line != line || old.ground != ground;
}

/// What a page is about, in the middle.
class PairTitle extends StatelessWidget {
  const PairTitle(this.text, {this.body, super.key});

  final String text;
  final String? body;

  @override
  Widget build(BuildContext context) => Column(
    spacing: MolyTokens.spaceSm,
    children: [
      Semantics(
        header: true,
        child: Text(text, textAlign: TextAlign.center, style: context.text.headlineMedium),
      ),
      if (body case final body?) Text(body, textAlign: TextAlign.center),
    ],
  );
}
