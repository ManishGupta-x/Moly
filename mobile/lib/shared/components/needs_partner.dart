import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/network/api_client.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'moly_character.dart';
import 'moly_page.dart';
import 'moments.dart';

/// Says why a change didn't happen. While exploring that is never a problem, only a missing partner.
void reportFailure(BuildContext context, ApiFailure failure, {bool sharing = false}) {
  if (failure.code == ApiFailure.needsPartner) {
    showNeedsPartner(context);
  } else {
    showNote(context, failureText(Strings.of(context), failure, sharing: sharing));
  }
}

/// Doesn't wait for the sheet to close, or the button that opened it would look busy behind it.
void showNeedsPartner(BuildContext context) => unawaited(
  showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => const _NeedsPartnerSheet()),
);

class _NeedsPartnerSheet extends ConsumerWidget {
  const _NeedsPartnerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final look = ref.watch(molyProvider).profile?.look;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(MolyTokens.spaceGutter, 0, MolyTokens.spaceGutter, MolyTokens.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: MolyTokens.spaceSm,
          children: [
            if (look != null)
              Center(
                child: SizedBox(
                  width: heroWidth(context) * 0.45,
                  child: MolyCharacter(look: look, pose: Pose.missingYou),
                ),
              ),
            Semantics(
              header: true,
              child: Text(s.needsPartnerTitle, style: context.text.headlineMedium, textAlign: TextAlign.center),
            ),
            Text(s.needsPartnerBody, textAlign: TextAlign.center),
            const SizedBox(height: MolyTokens.spaceXs),
            MolyButton(
              s.inviteTitle,
              onPressed: () async {
                Navigator.of(context).pop();
                ref.read(molyProvider.notifier).stopExploring();
              },
            ),
            MolyButton.soft(s.exploreKeep, onPressed: () async => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
  }
}
