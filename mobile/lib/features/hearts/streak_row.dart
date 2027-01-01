import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/appearance.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'hearts_parts.dart';

/// The streak on Home, in one line. Nothing without Hearts, and for whoever doesn't want to see it.
class StreakRow extends ConsumerWidget {
  const StreakRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hearts = ref.watch(heartsProvider);
    // Nobody who came by has a streak of none: then the server hasn't said yet.
    if (hearts == null || hearts.streak == 0 || !ref.watch(appearanceProvider.select((look) => look.streak))) {
      return const SizedBox.shrink();
    }
    final s = Strings.of(context);
    // The words come first where there isn't room for both.
    final roomy = MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1) >= 350;
    final shape = BorderRadius.circular(MolyTokens.radiusPanel);
    return Padding(
      padding: const EdgeInsets.only(top: MolyTokens.spaceXs),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: Material(
            color: context.colors.secondary,
            borderRadius: shape,
            child: InkWell(
              key: const ValueKey('streak-row'),
              borderRadius: shape,
              onTap: () => context.push('/streak'),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 10),
                child: Row(
                  children: [
                    const HeartsPicture('assets/hearts/flame.webp', size: 42),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.streakDays(hearts.streak),
                            style: context.text.labelLarge!.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          Text(s.streakToday(hearts.earnedToday), style: context.text.labelSmall),
                        ],
                      ),
                    ),
                    if (roomy) ...[const SizedBox(width: 8), SmallWeek(hearts.dayOfWeek)],
                    Icon(Icons.chevron_right_rounded, size: 22, color: context.colors.primary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Seven days as small hearts. The last one is a present.
class SmallWeek extends StatelessWidget {
  const SmallWeek(this.day, {super.key});

  final int day;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        for (var i = 1; i < 7; i++)
          Icon(Icons.favorite_rounded, size: 12, color: context.moly.heart.withValues(alpha: i <= day ? 1 : 0.24)),
        const SizedBox(width: 1),
        const HeartsPicture('assets/hearts/gift.webp', size: 21),
      ],
    ),
  );
}
