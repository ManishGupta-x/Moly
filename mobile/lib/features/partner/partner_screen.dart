import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/network/api_client.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_character.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moly_postcard.dart';
import '../../shared/components/needs_partner.dart';

/// The approved screen (Moly-Final.html): the partner's postcard, what they shared, one answer and three more.
class PartnerScreen extends ConsumerWidget {
  const PartnerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final state = ref.watch(molyProvider);
    final partner = state.pair?.partner;
    if (partner == null) return const Scaffold();
    final status = partner.status;
    final [first, ...others] = repliesTo(status?.kind);

    Future<void> send(GestureKind kind) async {
      try {
        await ref.read(molyProvider.notifier).send(kind);
        if (context.mounted) showNote(context, s.sent);
      } on ApiFailure catch (failure) {
        if (context.mounted) reportFailure(context, failure, sharing: true);
      }
    }

    final when = status == null ? null : statusTime(context, status);
    return MolyPage(
      actions: [
        MolyButton(first.action(s), onPressed: () => send(first)),
        LayoutBuilder(
          builder: (context, box) {
            final narrow = MediaQuery.textScalerOf(context).scale(1) > 1.25;
            final buttons = [
              for (final kind in others)
                MolyButton.soft(kind.label(s), key: ValueKey('send-${kind.wire}'), onPressed: () => send(kind)),
            ];
            return narrow
                ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: MolyTokens.spaceSm, children: buttons)
                : IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: MolyTokens.spaceSm,
                      children: [for (final b in buttons) Expanded(child: b)],
                    ),
                  );
          },
        ),
      ],
      children: [
        const SizedBox(height: MolyTokens.spaceMd),
        Center(
          child: SizedBox(
            width: heroWidth(context),
            child: MolyPostcard(
              signature: s.fromPartner(partner.nickname),
              child: MolyCharacter(look: partner.look, pose: Pose.of(status)),
            ),
          ),
        ),
        const SizedBox(height: MolyTokens.spaceLg),
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(statusText(s, status), style: context.text.headlineMedium),
              if (when != null) Text(when, style: context.text.bodySmall),
              if (state.offline && state.syncedAt != null)
                Text(s.lastUpdated(clockTime(context, state.syncedAt!)), style: context.text.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: MolyTokens.spaceMd),
      ],
    );
  }
}
