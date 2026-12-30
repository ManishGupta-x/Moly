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
  final VoidCallback? onPartner;
  final VoidCallback? onMe;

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
        final size = min(box.maxWidth * 0.5, box.maxHeight * 0.8);
        final gap = max(0.0, box.maxWidth / 2 - size) * (0.35 + 0.65 * closeness) + size * 0.15 * closeness;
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
                child: _person(context, pair.partner, box.maxHeight - size, partner: true),
              ),
              Positioned(
                right: gap,
                width: size,
                bottom: box.maxHeight - feet - size * 0.06,
                child: _person(context, pair.me, box.maxHeight - size, partner: false),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _person(BuildContext context, Person person, double above, {required bool partner}) {
    final s = Strings.of(context);
    final label = '${partner ? person.nickname : s.you}. ${statusText(s, person.status)}';
    // The words below the picture say the same, so a bubble that doesn't fit is simply left out.
    final fits = above > 110 && MediaQuery.textScalerOf(context).scale(1) < 1.3;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (bubbles && fits && person.status != null) _Bubble(statusText(s, person.status)),
        Semantics(
          label: label,
          button: (partner ? onPartner : onMe) != null,
          excludeSemantics: true,
          onTap: partner ? onPartner : onMe,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: partner ? onPartner : onMe,
            child: MolyCharacter(look: person.look, pose: Pose.of(person.status)),
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.moly.postcard.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(MolyTokens.radiusButton),
      boxShadow: const [MolyTokens.postcardShadow],
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: 6),
      child: Text(
        text,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.bodySmall!.copyWith(color: context.moly.onPostcard, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
