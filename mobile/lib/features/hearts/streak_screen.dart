import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import 'hearts_parts.dart';

/// How many days in a row somebody came by. It is their own: the partner never sees it, and a missed day costs nothing.
class StreakScreen extends ConsumerWidget {
  const StreakScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      WithWallet(Strings.of(context).streakTitle, builder: (context, _, hearts) => _page(context, hearts));

  Widget _page(BuildContext context, Hearts hearts) {
    final s = Strings.of(context);
    final day = hearts.dayOfWeek;
    final quiet = context.text.bodySmall!;
    return HeartsPage(
      s.streakTitle,
      children: [
        const Center(child: Treasure('assets/hearts/flame.webp', size: 148)),
        const SizedBox(height: MolyTokens.spaceSm),
        Semantics(
          header: true,
          child: Text(
            hearts.returned ? s.streakBack : s.streakInARow(hearts.streak),
            style: context.text.headlineMedium,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 2),
        Text(s.streakEarned(hearts.earnedToday), textAlign: TextAlign.center, style: quiet),
        if (hearts.best > hearts.streak) Text(s.streakBest(hearts.best), textAlign: TextAlign.center, style: quiet),
        const SizedBox(height: MolyTokens.spaceGutter),
        MolyPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: MolyTokens.spaceSm,
                children: [
                  Semantics(header: true, child: Text(s.streakWeek, style: context.text.titleMedium)),
                  Text(s.streakDay(day), style: quiet),
                ],
              ),
              const SizedBox(height: 12),
              WeekTrack(day),
              const SizedBox(height: MolyTokens.spaceMd),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 7,
                children: [
                  const HeartsPicture.gem(size: 19),
                  Flexible(
                    child: Text(
                      day == 7 ? s.streakBonusDone(hearts.weekly) : s.streakBonus(hearts.weekly),
                      style: context.text.labelMedium!.copyWith(
                        color: context.colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        MolyHeading(s.heartsExplore),
        HeartsList(
          children: [
            HeartsWay(
              'assets/hearts/trophy.webp',
              s.achievements,
              s.achievementsDone(hearts.reachedCount, hearts.goals.length),
              key: const ValueKey('to-achievements'),
              onTap: () => context.push('/achievements'),
            ),
            HeartsWay(
              'assets/hearts/bow.webp',
              s.tabShop,
              s.shopAbout,
              key: const ValueKey('to-shop'),
              onTap: () => context.go('/shop'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Things in one card, on a page that keeps the distance from the edges itself.
class HeartsList extends StatelessWidget {
  const HeartsList({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.secondary,
    borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: MolyTokens.spaceXs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const Divider(indent: 74, endIndent: MolyTokens.spaceMd),
            child,
          ],
        ],
      ),
    ),
  );
}

/// A row that leads somewhere.
class HeartsWay extends StatelessWidget {
  const HeartsWay(this.picture, this.name, this.about, {required this.onTap, super.key});

  final String picture;
  final String name;
  final String about;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(MolyTokens.spaceMd, 12, 10, 12),
          child: Row(
            children: [
              HeartsPicture(picture, size: 44),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: context.text.labelLarge!.copyWith(fontWeight: FontWeight.w600)),
                    Text(about, style: context.text.bodySmall),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: context.colors.primary),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Seven days side by side: done, still to come, and a present at the end.
class WeekTrack extends StatelessWidget {
  const WeekTrack(this.day, {super.key});

  final int day;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, box) {
        final size = (box.maxWidth / 7 - 8).clamp(20.0, 36.0);
        return Row(
          children: [
            for (var i = 1; i <= 7; i++)
              Expanded(
                child: Column(
                  spacing: 6,
                  children: [
                    SizedBox.square(
                      dimension: size + 4,
                      child: Center(child: _sign(context, i, size)),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        i == day ? Strings.of(context).streakNow : '$i',
                        style: context.text.labelSmall!.copyWith(
                          fontWeight: i == day ? FontWeight.w700 : FontWeight.w500,
                          color: i == day ? context.colors.primary : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _sign(BuildContext context, int i, double size) {
    final done = i <= day;
    final check = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? context.moly.fill : context.moly.heart.withValues(alpha: 0.12),
      ),
      child: done
          ? Icon(Icons.check_rounded, size: size * 0.62, color: context.colors.onPrimary)
          : Icon(Icons.favorite_rounded, size: size * 0.44, color: context.moly.heart.withValues(alpha: 0.4)),
    );
    if (i < 7) return check;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        HeartsPicture('assets/hearts/gift.webp', size: size + 4),
        if (done)
          Positioned(
            right: -3,
            bottom: -3,
            child: Transform.scale(scale: 0.5, alignment: Alignment.bottomRight, child: check),
          ),
      ],
    );
  }
}
