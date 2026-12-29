import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'moments.dart';
import 'moly_character.dart';

/// The shared window seat: partner on the left, you on the right.
class CoupleScene extends StatelessWidget {
  const CoupleScene({required this.pair, this.bubbles = true, this.onPartner, this.onMe, super.key});

  final Pair pair;
  final bool bubbles;
  final VoidCallback? onPartner;
  final VoidCallback? onMe;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1290 / 1500,
    child: Stack(
      children: [
        Positioned.fill(child: Image.asset('assets/images/room.webp', fit: BoxFit.cover, excludeFromSemantics: true)),
        _place(context, pair.partner, left: true),
        _place(context, pair.me, left: false),
      ],
    ),
  );

  /// Both sit on the rug with their feet on the same line.
  Widget _place(BuildContext context, Person person, {required bool left}) => Align(
    alignment: Alignment(left ? -0.92 : 0.92, 0.72),
    child: FractionallySizedBox(
      widthFactor: 0.5,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (bubbles && person.status != null) _Bubble(statusText(Strings.of(context), person.status)),
          Semantics(
            label:
                '${left ? person.nickname : Strings.of(context).you}. ${statusText(Strings.of(context), person.status)}',
            button: true,
            excludeSemantics: true,
            onTap: left ? onPartner : onMe,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: left ? onPartner : onMe,
              child: MolyCharacter(look: person.look, pose: Pose.of(person.status)),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: MolyTokens.spaceXs),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.moly.postcard.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(MolyTokens.radiusButton),
        boxShadow: const [MolyTokens.postcardShadow],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: MolyTokens.spaceSm),
        child: Text(
          text,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall!.copyWith(color: context.moly.onPostcard, fontWeight: FontWeight.w600),
        ),
      ),
    ),
  );
}
