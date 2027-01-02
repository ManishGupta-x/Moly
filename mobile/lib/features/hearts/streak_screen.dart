import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';
import '../../shared/components/moly_page.dart';
import 'collecting.dart';
import 'hearts_parts.dart';

/// What the week still holds, for someone who is on its [day].
String streakHope(Strings s, int day, int weekly) => day == 7 ? s.streakWhole(weekly) : s.streakMore(7 - day, weekly);

/// How many days in a row somebody came by. It is their own: the partner never sees it, and a missed day costs nothing.
class StreakScreen extends ConsumerWidget {
  const StreakScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      WithWallet(Strings.of(context).streakTitle, builder: (context, _, hearts) => _page(context, hearts));

  Widget _page(BuildContext context, Hearts hearts) {
    final s = Strings.of(context);
    final day = hearts.dayOfWeek;
    final waiting = hearts.waiting;
    final quiet = context.text.bodySmall!;
    return HeartsPage(
      s.streakTitle,
      children: [
        Center(child: Treasure('assets/hearts/flame.webp', size: 148)),
        const SizedBox(height: MolyTokens.spaceSm),
        Semantics(
          header: true,
          child: Text(
            hearts.returned || hearts.today == 1 && hearts.best > 1 ? s.streakBack : s.streakInARow(hearts.today),
            style: context.text.headlineMedium,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 2),
        if (waiting == null) Text(s.streakEarned(hearts.earnedToday), textAlign: TextAlign.center, style: quiet),
        if (hearts.best > hearts.today) Text(s.streakBest(hearts.best), textAlign: TextAlign.center, style: quiet),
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
              WeekTrack(day, open: waiting != null),
              const SizedBox(height: MolyTokens.spaceMd),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 7,
                children: [
                  const HeartsPicture.gem(size: 19),
                  Flexible(
                    child: Text(
                      day < 7
                          ? s.streakBonus(hearts.weekly)
                          : waiting == null
                          ? s.streakBonusDone(hearts.weekly)
                          : s.streakWhole(hearts.weekly),
                      style: context.text.labelMedium!.copyWith(
                        color: context.colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: context.feedback * 2,
                curve: Curves.easeInOutCubic,
                alignment: Alignment.topCenter,
                child: waiting == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: MolyTokens.spaceMd),
                        child: CollectButton.day(key: const ValueKey('collect-day'), hearts: waiting.hearts),
                      ),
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
              s.achievementsDone(hearts.collectedCount, hearts.goals.length),
              key: const ValueKey('to-achievements'),
              ready: hearts.goals.where((goal) => goal.ready).length,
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
  const HeartsWay(
    this.picture,
    this.name,
    this.about, {
    required this.onTap,
    this.ready = 0,
    this.collect,
    this.sign,
    this.tag,
    super.key,
  });

  final String? picture;

  /// In the place of the [picture].
  final Widget? sign;
  final String name;
  final String about;
  final VoidCallback onTap;

  /// How many things can be collected there.
  final int ready;

  /// Takes the place of the arrow where nothing leads anywhere yet.
  final Widget? tag;

  /// Takes the place of the arrow while something can be collected right here.
  final Widget? collect;

  @override
  Widget build(BuildContext context) {
    final way = _way(context);
    if (collect == null) return way;
    return CollectRow(way: way, button: collect!);
  }

  Widget _way(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(MolyTokens.spaceMd, 12, tag == null ? 10 : MolyTokens.spaceMd, 12),
          child: Row(
            children: [
              SizedBox.square(dimension: 44, child: Center(child: sign ?? HeartsPicture(picture!, size: 44))),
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
              if (ready > 0) ReadyBadge(ready),
              ?tag,
              if (collect == null && tag == null) Icon(Icons.chevron_right_rounded, color: context.colors.primary),
            ],
          ),
        ),
      ),
    ),
  );
}

/// How many things wait to be collected, in a small circle.
class ReadyBadge extends StatelessWidget {
  const ReadyBadge(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: Strings.of(context).collectReady(count),
    excludeSemantics: true,
    child: Container(
      height: 26,
      constraints: const BoxConstraints(minWidth: 26),
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: ShapeDecoration(color: context.moly.fill, shape: const StadiumBorder()),
      child: Center(
        widthFactor: 1,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Text('$count', style: buttonFont(14).copyWith(color: context.colors.onPrimary)),
        ),
      ),
    ),
  );
}

/// Seven days side by side: done, still to come, and a present at the end.
class WeekTrack extends StatelessWidget {
  const WeekTrack(this.day, {this.open = false, super.key});

  final int day;

  /// Today waits to be collected.
  final bool open;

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
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: context.feedback * 2,
                          switchInCurve: Curves.easeOutBack,
                          transitionBuilder: (child, now) => ScaleTransition(
                            scale: now.drive(Tween(begin: 0.5, end: 1)),
                            child: FadeTransition(opacity: now.drive(_within), child: child),
                          ),
                          child: KeyedSubtree(key: ValueKey(_done(i)), child: _sign(context, i, size)),
                        ),
                      ),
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

  /// The curve of the check mark goes a little beyond its end, which no opacity can.
  static final _within = Animatable<double>.fromCallback((now) => now.clamp(0.0, 1.0));

  bool _done(int i) => open ? i < day : i <= day;

  Widget _sign(BuildContext context, int i, double size) {
    final done = _done(i);
    final now = open && i == day;
    final check = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? context.moly.fill : context.moly.heart.withValues(alpha: now ? 0.2 : 0.12),
        border: now ? Border.all(color: context.moly.heart, width: 2) : null,
      ),
      child: done
          ? Icon(Icons.check_rounded, size: size * 0.62, color: context.colors.onPrimary)
          : VividIcon(
              Icons.favorite_rounded,
              size: size * (now ? 0.5 : 0.44),
              color: context.moly.heart.withValues(alpha: now ? 1 : 0.4),
            ),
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
