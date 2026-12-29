import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/appearance.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'moly_page.dart';

/// After signing in: whether the look from the preview should come along. Takes no space otherwise.
class KeepLook extends ConsumerWidget {
  const KeepLook({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    ref.watch(appearanceProvider);
    final phase = ref.watch(molyProvider.select((state) => state.phase));
    final looks = ref.read(appearanceProvider.notifier);
    if (!const {Phase.unpaired, Phase.paired}.contains(phase) || !looks.guestLookWaits) return const SizedBox.shrink();
    return MolyPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MolyTokens.spaceSm,
        children: [
          Text(s.keepLookTitle, style: context.text.labelLarge),
          Text(s.keepLookBody, style: context.text.bodySmall),
          Wrap(
            spacing: MolyTokens.spaceSm,
            children: [
              FilledButton(onPressed: () => looks.keepGuestLook(true), child: Text(s.keepLookYes)),
              TextButton(onPressed: () => looks.keepGuestLook(false), child: Text(s.keepLookNo)),
            ],
          ),
        ],
      ),
    );
  }
}
