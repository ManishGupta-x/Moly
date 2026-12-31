import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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

/// Runs one change and says how it went. In a preview it says that nothing was sent. True when it worked.
///
/// [low] on a page without tabs, where the message would otherwise cover more than it has to.
Future<bool> attempt(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() change, {
  String? done,
  bool low = false,
}) async {
  final previewing = ref.read(molyProvider).previewing;
  try {
    await change();
  } on ApiFailure catch (failure) {
    if (context.mounted) reportFailure(context, failure, sharing: true, low: low);
    return false;
  }
  final note = previewing ? null : done;
  if (context.mounted && (previewing || note != null)) {
    showNote(
      context,
      note ?? Strings.of(context).previewOnly,
      kind: note == null ? NoteKind.info : NoteKind.done,
      low: low,
    );
  }
  return true;
}

/// Says why a change didn't happen. While looking around that is never a problem, only a missing partner.
void reportFailure(BuildContext context, ApiFailure failure, {bool sharing = false, bool low = false}) {
  if (failure.code == ApiFailure.needsPartner) {
    showNeedsPartner(context);
  } else {
    showNote(
      context,
      failureText(Strings.of(context), failure, sharing: sharing),
      kind: NoteKind.problem,
      low: low,
    );
  }
}

/// From the preview to a real partner: sign in first, or straight back to inviting for those who already did.
void connect(BuildContext context, WidgetRef ref, {String next = '/'}) {
  if (ref.read(molyProvider).phase == Phase.guest) {
    unawaited(context.push(Uri(path: '/sign-in', queryParameters: {'new': '1', 'next': next}).toString()));
  } else {
    ref.read(molyProvider.notifier).leavePreview();
  }
}

/// The way from a preview to a real partner, at the top of every tab. Nothing for those who have one.
class ConnectButton extends ConsumerWidget {
  const ConnectButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(molyProvider.select((state) => state.previewing))
      ? RoundButton(
          Icons.person_add_alt_1_outlined,
          key: const ValueKey('connect'),
          tooltip: Strings.of(context).previewConnect,
          onPressed: () => connect(context, ref),
        )
      : const SizedBox.shrink();
}

/// Doesn't wait for the dialog to close, or the button that opened it would look busy behind it.
void showNeedsPartner(BuildContext context) =>
    unawaited(showFade<void>(context, (_) => _NeedsPartner(onConnect: (ref) => connect(context, ref))));

class _NeedsPartner extends ConsumerWidget {
  const _NeedsPartner({required this.onConnect});

  final void Function(WidgetRef ref) onConnect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final state = ref.watch(molyProvider);
    final guest = state.phase == Phase.guest;
    final look = state.profile?.look;
    return Dialog(
      insetPadding: const EdgeInsets.all(MolyTokens.spaceGutter),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(MolyTokens.spaceGutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: MolyTokens.spaceSm,
          children: [
            if (look != null)
              Center(
                child: SizedBox(
                  width: heroWidth(context) * 0.45,
                  child: MolyCharacter(look: look, pose: Pose.missingYou, beat: 0),
                ),
              ),
            Semantics(
              header: true,
              child: Text(
                guest ? s.needsAccountTitle : s.needsPartnerTitle,
                style: context.text.headlineMedium,
                textAlign: TextAlign.center,
              ),
            ),
            Text(guest ? s.needsAccountBody : s.needsPartnerBody, textAlign: TextAlign.center),
            const SizedBox(height: MolyTokens.spaceXs),
            MolyButton(
              s.previewConnect,
              onPressed: () async {
                Navigator.of(context).pop();
                onConnect(ref);
              },
            ),
            MolyButton.soft(s.previewContinue, onPressed: () async => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
  }
}
