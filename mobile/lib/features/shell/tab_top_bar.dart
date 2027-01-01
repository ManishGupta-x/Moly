import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/moly_controller.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/needs_partner.dart';
import '../hearts/hearts_parts.dart';

/// The same bar on every tab with a room: what someone has on the right, as in the shop, and the settings on the left.
/// Without Hearts the settings stand on the right, and whoever only looks around finds the way to a partner on the left.
class TabTopBar extends ConsumerWidget {
  const TabTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hearts = ref.watch(hasWalletProvider) && !ref.watch(molyProvider.select((state) => state.previewing));
    return MolyTopBar(
      canGoBack: false,
      showSettings: !hearts,
      leading: hearts ? const SettingsButton() : const ConnectButton(),
      trailing: hearts ? const BalancePill() : null,
    );
  }
}
