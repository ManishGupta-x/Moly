import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// The signs of the bottom bar, drawn for Moly in the way of an iPhone: soft lines while resting, filled when chosen.
enum TabSign { home, widgets, shop, personalize }

class TabPicture extends StatelessWidget {
  const TabPicture(this.sign, {required this.chosen, required this.color, this.size = 26, super.key});

  final TabSign sign;

  /// From 0, only lines, to 1, filled.
  final double chosen;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _Sign(sign, chosen, color));
}

class _Sign extends CustomPainter {
  const _Sign(this.sign, this.chosen, this.color);

  final TabSign sign;
  final double chosen;
  final Color color;

  static const _line = 1.9;

  // Everything is drawn on a square of 24, with room for half a line around it.
  static final _house = _rounded(const [
    (Offset(12, 0.9), 3.6),
    (Offset(21.6, 9.6), 3.4),
    (Offset(21.6, 21.9), 4.2),
    (Offset(2.4, 21.9), 4.2),
    (Offset(2.4, 9.6), 3.4),
  ]);
  static final _door = _doorTo(21.9);
  static final _openDoor = _doorTo(24);

  static Path _doorTo(double floor) => Path()
    ..moveTo(9, floor)
    ..lineTo(9, 17.2)
    ..arcToPoint(const Offset(15, 17.2), radius: const Radius.circular(3))
    ..lineTo(15, floor);

  static final _tiles = [
    for (final corner in const [Offset(2.6, 2.6), Offset(13.7, 2.6), Offset(2.6, 13.7), Offset(13.7, 13.7)])
      RRect.fromRectAndRadius(corner & const Size.square(7.7), const Radius.circular(2.6)),
  ];

  static final _bag = RRect.fromRectAndRadius(const Rect.fromLTRB(3.6, 7.4, 20.4, 21.8), const Radius.circular(4.6));
  static final _handle = Path()
    ..moveTo(8.2, 11.2)
    ..lineTo(8.2, 6.2)
    ..arcToPoint(const Offset(15.8, 6.2), radius: const Radius.circular(3.8))
    ..lineTo(15.8, 11.2);

  static final _palette = Path()
    ..moveTo(12, 2.4)
    ..cubicTo(6.6, 2.4, 2.4, 6.7, 2.4, 12)
    ..cubicTo(2.4, 17.3, 6.7, 21.6, 12, 21.6)
    ..cubicTo(13.9, 21.6, 14.8, 20.1, 14.3, 18.5)
    ..cubicTo(13.8, 16.8, 14.8, 15.4, 16.6, 15.4)
    ..lineTo(18, 15.4)
    ..cubicTo(20.2, 15.4, 21.6, 13.8, 21.6, 11.7)
    ..cubicTo(21.6, 6.5, 17.3, 2.4, 12, 2.4)
    ..close();
  static const _dots = [Offset(7.3, 12.4), Offset(9, 7.9), Offset(13.6, 6.7), Offset(17.2, 9.9)];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _line
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    final fill = Paint()..color = color.withValues(alpha: color.a * chosen);
    // What is cut out of the filled sign has the bar's colour behind it, whatever that is.
    canvas.saveLayer(const Rect.fromLTWH(-1, -1, 26, 26), Paint());
    final cut = Paint()..blendMode = BlendMode.dstOut;
    switch (sign) {
      case TabSign.home:
        canvas
          ..drawPath(_house, fill)
          ..drawPath(_house, line);
        if (chosen > 0) canvas.drawPath(_openDoor, cut..color = Colors.black.withValues(alpha: chosen));
        canvas.drawPath(_door, line..color = color.withValues(alpha: color.a * (1 - chosen)));
      case TabSign.widgets:
        for (final tile in _tiles) {
          canvas
            ..drawRRect(tile, fill)
            ..drawRRect(tile, line);
        }
      case TabSign.shop:
        canvas
          ..drawRRect(_bag, fill)
          ..drawRRect(_bag, line)
          ..drawPath(_handle, line);
        // Where the handle lies on the filled bag it is cut out.
        if (chosen > 0) {
          canvas
            ..save()
            ..clipRect(const Rect.fromLTRB(4.6, 8.4, 19.4, 21))
            ..drawPath(
              _handle,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = _line
                ..strokeCap = StrokeCap.round
                ..blendMode = BlendMode.dstOut
                ..color = Colors.black.withValues(alpha: chosen),
            )
            ..restore();
        }
      case TabSign.personalize:
        canvas
          ..drawPath(_palette, fill)
          ..drawPath(_palette, line);
        for (final dot in _dots) {
          final radius = lerpDouble(1.25, 1.55, chosen)!;
          canvas
            ..drawCircle(dot, radius, cut..color = Colors.black.withValues(alpha: chosen))
            ..drawCircle(dot, radius, Paint()..color = color.withValues(alpha: color.a * (1 - chosen)));
        }
    }
    canvas.restore();
  }

  /// A shape whose corners are round, each by its own radius. Clockwise.
  static Path _rounded(List<(Offset, double)> corners) {
    final path = Path();
    for (final (i, (corner, radius)) in corners.indexed) {
      Offset towards(Offset other) => (other - corner) / (other - corner).distance;
      final before = towards(corners[(i - 1) % corners.length].$1);
      final after = towards(corners[(i + 1) % corners.length].$1);
      final half = acos((before.dx * after.dx + before.dy * after.dy).clamp(-1.0, 1.0)) / 2;
      final reach = radius / tan(half);
      final start = corner + before * reach;
      i == 0 ? path.moveTo(start.dx, start.dy) : path.lineTo(start.dx, start.dy);
      path.arcToPoint(corner + after * reach, radius: Radius.circular(radius));
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_Sign old) => old.sign != sign || old.chosen != chosen || old.color != color;
}
