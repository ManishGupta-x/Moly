import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/appearance.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';
import 'collecting.dart';
import 'hearts_parts.dart';

/// The streak on Home, in one line. Nothing without Hearts, and for whoever doesn't want to see it.
class StreakRow extends ConsumerWidget {
  const StreakRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hearts = ref.watch(heartsProvider);
    if (hearts == null || hearts.today == 0 || !ref.watch(appearanceProvider.select((look) => look.streak))) {
      return const SizedBox.shrink();
    }
    final s = Strings.of(context);
    // The words come first where there isn't room for both.
    final roomy = MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1) >= 350;
    final shape = BorderRadius.circular(MolyTokens.radiusPanel);
    final waiting = hearts.waiting;
    final way = MergeSemantics(
      child: Semantics(
        button: true,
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
                        // Day one has no streak yet.
                        hearts.streak == 0 ? s.streakTitle : s.streakDays(hearts.streak),
                        style: context.text.labelLarge!.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        waiting == null ? s.streakToday(hearts.earnedToday) : s.heartsPlus(waiting.hearts),
                        style: context.text.labelSmall,
                      ),
                    ],
                  ),
                ),
                if (waiting == null) ...[
                  if (roomy) ...[const SizedBox(width: 8), SmallWeek(hearts.dayOfWeek)],
                  Icon(Icons.chevron_right_rounded, size: 22, color: context.colors.primary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: MolyTokens.spaceXs),
      child: Material(
        color: context.colors.secondary,
        borderRadius: shape,
        child: waiting == null
            ? way
            : CollectRow(
                way: way,
                button: const CollectButton.day(key: ValueKey('collect-day')),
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
          VividIcon(Icons.favorite_rounded, size: 12, color: context.moly.heart.withValues(alpha: i <= day ? 1 : 0.24)),
        const SizedBox(width: 1),
        const HeartsPicture('assets/hearts/gift.webp', size: 21),
      ],
    ),
  );
}
