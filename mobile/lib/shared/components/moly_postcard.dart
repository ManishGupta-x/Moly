import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';

/// The approved tilted postcard. [child] is any artwork, [signature] is the line underneath.
class MolyPostcard extends StatelessWidget {
  const MolyPostcard({required this.child, this.signature, super.key});

  final Widget child;
  final String? signature;

  /// Proportions of the card in Moly-Final.html.
  static const aspectRatio = 208 / 242;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: MolyTokens.postcardTiltDegrees * pi / 180,
    child: AspectRatio(
      aspectRatio: aspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(color: context.moly.postcard, boxShadow: const [MolyTokens.postcardShadow]),
        child: Padding(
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
      ),
    ),
  );
}
