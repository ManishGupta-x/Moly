import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';

/// The approved tilted postcard. [child] is any artwork, [signature] is the line underneath.
class MolyPostcard extends StatelessWidget {
  const MolyPostcard({required this.child, this.signature, this.frame = 'paper', super.key});

  final Widget child;
  final String? signature;

  /// `paper` is the plain card. Every other frame adds a border and two decorated corners.
  final String frame;

  /// Proportions of the card in Moly-Final.html.
  static const aspectRatio = 208 / 242;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: MolyTokens.postcardTiltDegrees * pi / 180,
    child: AspectRatio(
      aspectRatio: aspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(color: context.moly.postcard, boxShadow: const [MolyTokens.postcardShadow]),
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              if (frame != 'paper') ..._decoration(box.maxWidth),
              Padding(
                padding: const EdgeInsets.all(MolyTokens.spaceMd),
                child: Column(
                  children: [
                    Expanded(child: Center(child: child)),
                    if (signature != null) ...[
                      const SizedBox(height: MolyTokens.spaceSm),
                      Text(
                        '$signature ♡',
                        style: context.moly.signature,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  List<Widget> _decoration(double width) {
    final corner = Image.asset('assets/images/corner_$frame.webp', width: width * 0.3, excludeFromSemantics: true);
    return [
      Positioned.fill(
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: molyPalettes[frame]?.widget ?? const Color(0xFFE9C9CF)),
            ),
          ),
        ),
      ),
      Positioned(left: 2, top: 2, child: corner),
      // The signature is at the bottom, so the second corner sits at the top right.
      Positioned(right: 2, top: 2, child: Transform.flip(flipX: true, child: corner)),
    ];
  }
}
