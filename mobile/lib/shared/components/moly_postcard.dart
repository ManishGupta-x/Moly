import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';

/// The approved tilted postcard. [child] is any artwork, [signature] is the line underneath.
class MolyPostcard extends StatelessWidget {
  const MolyPostcard({required this.child, this.signature, this.frame = 'paper', super.key});

  final Widget child;
  final String? signature;

  /// `paper` is the plain card. Every other frame adds a border and two decorated corners.
  final String frame;

  /// Proportions of the card in Moly-Final.html.
  static const aspectRatio = 208 / 242;

  /// Soft corners, like everything else in Moly.
  static const _round = 16.0;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: MolyTokens.postcardTiltDegrees * pi / 180,
    child: AspectRatio(
      aspectRatio: aspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.moly.postcard,
          borderRadius: BorderRadius.circular(_round),
          boxShadow: const [MolyTokens.postcardShadow],
        ),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 6,
                        children: [
                          Flexible(
                            child: Text(
                              signature!,
                              style: context.moly.signature,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // The heart from the name Moly, not the thin one a font has.
                          Transform.rotate(
                            angle: 0.17,
                            child: VividIcon(Icons.favorite_rounded, size: 19, color: context.moly.heart),
                          ),
                        ],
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
              borderRadius: BorderRadius.circular(_round - 6),
              border: Border.all(color: molyPalettes[frame]?.widget ?? const Vivid(0xFFEABAC4)),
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
