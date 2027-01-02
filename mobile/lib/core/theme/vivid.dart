import 'dart:ui' show ColorSpace;

import 'package:flutter/widgets.dart';

/// A colour in the full range of an iPhone's screen (Display P3). Its strongest pink is stronger there than any ordinary
/// [Color] can be. Android shows the nearest it has.
///
/// For grounds, buttons and hearts. Flutter writes words in the ordinary range only. For signs see [VividIcon].
class Vivid extends Color {
  const Vivid(int argb)
    : super.from(
        alpha: (argb >> 24 & 0xFF) / 255,
        red: (argb >> 16 & 0xFF) / 255,
        green: (argb >> 8 & 0xFF) / 255,
        blue: (argb & 0xFF) / 255,
        colorSpace: ColorSpace.displayP3,
      );

  /// The same numbers as [color], read in the full range. So they stand for a stronger colour.
  Vivid.like(Color color)
    : super.from(alpha: color.a, red: color.r, green: color.g, blue: color.b, colorSpace: ColorSpace.displayP3);
}

extension VividColor on Color {
  /// The nearest ordinary colour. For a text field's ground, which Flutter mixes with ordinary ones.
  Color get plain => withValues(colorSpace: ColorSpace.sRGB);

  /// This colour, see-through or not, painted on [ground]. [Color.alphaBlend] refuses two colours of different ranges.
  Color over(Color ground) => Color.alphaBlend(
    withValues(colorSpace: ColorSpace.displayP3),
    ground.withValues(colorSpace: ColorSpace.displayP3),
  );
}

/// An [Icon] that keeps the full range of a [Vivid] colour. By itself it is written like a word, and loses it.
class VividIcon extends StatelessWidget {
  const VividIcon(this.icon, {required this.color, this.size, this.shadows, super.key});

  final IconData icon;
  final Color color;
  final double? size;
  final List<Shadow>? shadows;

  @override
  Widget build(BuildContext context) =>
      Icon(icon, size: size, color: color, shadows: shadows, blendMode: BlendMode.srcOver); // paints it instead
}
