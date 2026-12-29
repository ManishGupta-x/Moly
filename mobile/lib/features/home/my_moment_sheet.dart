import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/network/api_client.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/needs_partner.dart';

/// Change how long your own moment lasts, clear it, or edit your character.
class MyMomentSheet extends ConsumerWidget {
  const MyMomentSheet({super.key});

  static const _choices = [
    Duration(minutes: 30),
    Duration(hours: 1),
    Duration(hours: 2),
    Duration(hours: 4),
    Duration(hours: 8),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final moly = ref.read(molyProvider.notifier);
    final status = ref.watch(molyProvider).pair?.me.status;
    final kind = status?.kind;

    // The sheet closes either way, so problems are reported on the page underneath.
    Future<void> attempt(Future<void> Function() action) async {
      final navigator = Navigator.of(context);
      ApiFailure? failure;
      try {
        await action();
      } on ApiFailure catch (e) {
        failure = e;
      }
      navigator.pop();
      if (failure != null && navigator.mounted) reportFailure(navigator.context, failure, sharing: true);
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(MolyTokens.spaceGutter, 0, MolyTokens.spaceGutter, MolyTokens.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: MolyTokens.spaceSm,
          children: [
            Semantics(header: true, child: Text(s.yourMoment, style: context.text.titleMedium)),
            Text(
              status == null
                  ? s.statusNone
                  : '${statusText(s, status)} · ${s.until(clockTime(context, status.expiresAt))}',
            ),
            if (kind != null) ...[
              Text(s.howLong, style: context.text.labelLarge),
              Wrap(
                spacing: MolyTokens.spaceSm,
                runSpacing: MolyTokens.spaceSm,
                children: [
                  for (final time in _choices)
                    MolyButton.soft(
                      time.inHours == 0 ? s.minutes(time.inMinutes) : s.hours(time.inHours),
                      onPressed: () => attempt(() => moly.share(kind, duration: time)),
                    ),
                ],
              ),
              MolyButton(s.clearMoment, onPressed: () => attempt(moly.clearStatus)),
            ],
            Text(s.replaceHint, style: context.text.bodySmall),
            MolyButton.soft(
              s.editCharacter,
              onPressed: () async {
                Navigator.of(context).pop();
                await context.push('/character');
              },
            ),
          ],
        ),
      ),
    );
  }
}
