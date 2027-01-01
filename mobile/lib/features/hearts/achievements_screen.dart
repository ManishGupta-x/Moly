import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'collecting.dart';
import 'hearts_parts.dart';
import 'streak_screen.dart';

/// Small goals, each rewarded once. None of them needs the partner to do anything.
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      WithWallet(Strings.of(context).achievements, builder: (context, _, hearts) => _page(context, hearts));

  Widget _page(BuildContext context, Hearts hearts) {
    final s = Strings.of(context);
    return HeartsPage(
      s.achievements,
      children: [
        Center(child: Treasure('assets/hearts/trophy.webp', size: 138)),
        const SizedBox(height: MolyTokens.spaceSm),
        Semantics(
          header: true,
          child: Text(
            s.achievementsDone(hearts.collectedCount, hearts.goals.length),
            style: context.text.headlineMedium,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 2),
        Text(s.achievementsBody, textAlign: TextAlign.center, style: context.text.bodySmall),
        const SizedBox(height: MolyTokens.spaceGutter),
        HeartsList(
          children: [for (final goal in hearts.goals) _Goal(goal, key: ValueKey('goal-${goal.achievement.name}'))],
        ),
      ],
    );
  }
}

class _Goal extends StatelessWidget {
  const _Goal(this.goal, {super.key});

  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final achievement = goal.achievement;
    final done = goal.collected;
    final row = MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => unawaited(showFade<void>(context, (_) => _Detail(goal))),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(MolyTokens.spaceMd, 12, MolyTokens.spaceMd, 12),
            child: Row(
              children: [
                HeartsPicture(achievement.picture, size: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        achievement.label(s),
                        style: context.text.labelLarge!.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      goal.ready
                          ? Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: HeartCount(goal.reward, size: 15, signed: true),
                            )
                          : Text(achievement.body(s, goal.goal), style: context.text.bodySmall),
                      if (!done && !goal.ready) ...[const SizedBox(height: 7), _Bar(goal.progress, goal.goal)],
                    ],
                  ),
                ),
                if (!goal.ready) ...[
                  const SizedBox(width: 12),
                  done ? const _Reached() : HeartCount(goal.reward, size: 15, signed: true),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (!goal.ready) return row;
    return CollectRow(
      way: row,
      button: CollectButton.goal(achievement, key: ValueKey('collect-${achievement.name}')),
    );
  }
}

class _Reached extends StatelessWidget {
  const _Reached();

  @override
  Widget build(BuildContext context) => Semantics(
    label: Strings.of(context).itemOwned,
    child: const DecoratedBox(
      decoration: BoxDecoration(color: Color(0xFF2B8560), shape: BoxShape.circle),
      child: SizedBox.square(dimension: 28, child: Icon(Icons.check_rounded, size: 18, color: Colors.white)),
    ),
  );
}

/// How far someone is, as a line and as two numbers.
class _Bar extends StatelessWidget {
  const _Bar(this.progress, this.goal);

  final int progress;
  final int goal;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      Expanded(
        child: ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: ColoredBox(
              color: context.moly.heart.withValues(alpha: 0.14),
              child: SizedBox(
                height: 7,
                child: FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: progress / goal,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: context.moly.heart, borderRadius: BorderRadius.circular(4)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      // The same width for all, so that the lines end together.
      ConstrainedBox(
        constraints: BoxConstraints(minWidth: MediaQuery.textScalerOf(context).scale(36)),
        child: Text('$progress/$goal', textAlign: TextAlign.end, style: context.text.labelSmall),
      ),
    ],
  );
}

/// One of them up close. Once it is collected it says when.
class _Detail extends StatelessWidget {
  const _Detail(this.goal);

  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final achievement = goal.achievement;
    return Dialog(
      insetPadding: const EdgeInsets.all(MolyTokens.spaceGutter),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(MolyTokens.spaceGutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: HeartsPicture(achievement.picture, size: 96)),
              const SizedBox(height: 12),
              Semantics(
                header: true,
                child: Text(achievement.label(s), style: context.text.titleMedium, textAlign: TextAlign.center),
              ),
              const SizedBox(height: 2),
              Text(
                !goal.collected
                    ? achievement.body(s, goal.goal)
                    : s.achievedOn(DateFormat.yMMMMd(s.localeName).format(goal.collectedAt!)),
                textAlign: TextAlign.center,
                style: context.text.bodySmall,
              ),
              if (!goal.collected && achievement == Achievement.close)
                Text(s.achieveCloseNote, textAlign: TextAlign.center, style: context.text.bodySmall),
              if (!goal.collected) ...[const SizedBox(height: 14), _Bar(goal.progress, goal.goal)],
              const SizedBox(height: 14),
              if (goal.ready)
                CollectButton.goal(achievement, hearts: goal.reward, onCollected: (_) => Navigator.pop(context))
              else
                Center(child: HeartsTag(child: HeartCount(goal.reward, signed: true))),
              const SizedBox(height: 12),
              TextButton(onPressed: () => Navigator.pop(context), child: Text(s.done)),
            ],
          ),
        ),
      ),
    );
  }
}
