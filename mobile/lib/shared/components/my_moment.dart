import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'live_time.dart';
import 'moly_page.dart';
import 'moments.dart';
import 'needs_partner.dart';

/// Asks before a new moment takes the place of a different one. True when it may go ahead.
Future<bool> mayReplace(BuildContext context, WidgetRef ref, StatusKind kind, {bool always = false}) async {
  final s = Strings.of(context);
  final pair = ref.read(molyProvider).pair;
  if (pair == null) return false;
  final active = pair.me.status;
  if (active == null || active.kind == kind) return true;
  // From home only a running meeting or the like is worth a question. The editor always asks.
  if (!always && active.kind?.group != MomentGroup.focus) return true;
  return ask(
    context,
    title: s.replaceTitle(statusText(s, active)),
    body: s.replaceBody(pair.partner.nickname, kind.label(s)),
    yes: s.replaceYes,
  );
}

/// What I'm sharing right now, how long it still lasts, and everything one can do about it.
class MyMoment extends ConsumerWidget {
  const MyMoment({this.brief = false, super.key});

  /// Only what it is and how to end it, where something else is chosen below.
  final bool brief;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final state = ref.watch(molyProvider);
    final pair = state.pair;
    final status = pair?.me.status;
    if (pair == null || status == null) return const SizedBox.shrink();
    final moly = ref.read(molyProvider.notifier);
    final timed = status.kind?.hasEnd ?? false;

    Future<void> changeEnd() async {
      final ends = status.expiresAt.toLocal();
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(ends),
        helpText: s.changeEnd,
      );
      if (time == null || !context.mounted) return;
      final now = state.now.toLocal();
      var until = DateTime(now.year, now.month, now.day, time.hour, time.minute);
      // A quarter past midnight, chosen in the evening, is tomorrow.
      if (!until.isAfter(now)) until = DateTime(now.year, now.month, now.day + 1, time.hour, time.minute);
      await attempt(context, ref, () => moly.changeEnd(status, until), done: s.endMovedNote(clockTime(context, until)));
    }

    final end = _Small(
      s.endNow,
      key: const ValueKey('end-now'),
      () => attempt(context, ref, moly.clearStatus, done: s.endedNote(pair.partner.nickname)),
    );
    final more = timed && pair.canChangeEnd && !brief;
    final beside = !more && MediaQuery.textScalerOf(context).scale(1) < 1.3;
    return MolyPanel(
      padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MolyTokens.spaceSm,
        children: [
          Row(
            spacing: MolyTokens.spaceSm,
            children: [
              MomentPicture(status.kind, size: 44),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      statusText(s, status),
                      semanticsLabel: '${s.yourMoment}: ${statusText(s, status)}',
                      style: context.text.titleMedium,
                    ),
                    if (more) LiveLabel.left(status.expiresAt, style: context.text.labelLarge),
                    if (timed)
                      Text(s.until(clockTime(context, status.expiresAt)), style: context.text.bodySmall)
                    else
                      LiveLabel.ago(status.createdAt, style: context.text.bodySmall),
                  ],
                ),
              ),
              if (beside) end,
            ],
          ),
          if (!beside)
            Wrap(
              spacing: MolyTokens.spaceSm,
              runSpacing: MolyTokens.spaceXs,
              children: [
                if (more) ...[
                  _Small(
                    s.addMinutes(15),
                    key: const ValueKey('extend'),
                    () => attempt(context, ref, () => moly.extend(status, const Duration(minutes: 15))),
                  ),
                  _Small(s.changeEnd, key: const ValueKey('change-end'), changeEnd),
                ],
                end,
              ],
            ),
        ],
      ),
    );
  }
}

class _Small extends StatefulWidget {
  const _Small(this.label, this.onPressed, {super.key});

  final String label;
  final Future<void> Function() onPressed;

  @override
  State<_Small> createState() => _SmallState();
}

class _SmallState extends State<_Small> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    style: OutlinedButton.styleFrom(
      textStyle: buttonFont(),
      foregroundColor: context.colors.onSurface,
      side: BorderSide(color: context.colors.onSurface.withValues(alpha: 0.4)),
      padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd),
      minimumSize: const Size(MolyTokens.minTapSize, MolyTokens.minTapSize),
    ),
    onPressed: _busy
        ? null
        : () async {
            setState(() => _busy = true);
            await widget.onPressed();
            if (mounted) setState(() => _busy = false);
          },
    child: Text(widget.label),
  );
}
