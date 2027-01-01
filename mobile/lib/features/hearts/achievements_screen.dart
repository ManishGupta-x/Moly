import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'hearts_parts.dart';
import 'streak_screen.dart';

/// Small goals, each rewarded once. None of them needs the partner to do anything.
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final hearts = ref.watch(heartsProvider);
    return HeartsPage(
      s.achievements,
      children: [
        const Center(child: Treasure('assets/hearts/trophy.webp', size: 138)),
        const SizedBox(height: MolyTokens.spaceSm),
        Semantics(
          header: true,
          child: Text(
            s.achievementsDone(hearts.reachedCount, Achievement.values.length),
            style: context.text.headlineMedium,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 2),
        Text(s.achievementsBody, textAlign: TextAlign.center, style: context.text.bodySmall),
        const SizedBox(height: MolyTokens.spaceGutter),
        HeartsList(
          children: [
            for (final achievement in Achievement.values)
              _Goal(
                achievement,
                progress: hearts.progress(achievement),
                reached: hearts.reached(achievement),
                key: ValueKey('goal-${achievement.name}'),
              ),
          ],
        ),
      ],
    );
  }
}

class _Goal extends StatelessWidget {
  const _Goal(this.achievement, {required this.progress, required this.reached, super.key});

  final Achievement achievement;
  final int progress;
  final HeartEntry? reached;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final done = reached != null;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => unawaited(showFade<void>(context, (_) => _Detail(achievement, progress, reached))),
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
                      Text(achievement.body(s), style: context.text.bodySmall),
                      if (!done) ...[const SizedBox(height: 7), _Bar(progress, achievement.goal)],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                done ? const _Reached() : HeartCount(achievement.reward, size: 15, signed: true),
              ],
            ),
          ),
        ),
      ),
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

/// One of them up close. A reached one says when.
class _Detail extends StatelessWidget {
  const _Detail(this.achievement, this.progress, this.reached);

  final Achievement achievement;
  final int progress;
  final HeartEntry? reached;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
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
                reached == null
                    ? achievement.body(s)
                    : s.achievedOn(DateFormat.yMMMMd(s.localeName).format(reached!.at)),
                textAlign: TextAlign.center,
                style: context.text.bodySmall,
              ),
              if (reached == null) ...[const SizedBox(height: 14), _Bar(progress, achievement.goal)],
              const SizedBox(height: 14),
              Center(child: HeartsTag(child: HeartCount(achievement.reward, signed: true))),
              const SizedBox(height: 12),
              TextButton(onPressed: () => Navigator.pop(context), child: Text(s.done)),
            ],
          ),
        ),
      ),
    );
  }
}
