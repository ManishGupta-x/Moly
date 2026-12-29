import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/network/api_client.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/needs_partner.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final moly = ref.read(molyProvider.notifier);
    final state = ref.watch(molyProvider);
    final pair = state.pair;

    Future<void> disconnect(String name) async {
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(s.disconnectTitle(name)),
          content: SingleChildScrollView(child: Text(s.disconnectBody)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(s.disconnectYes)),
          ],
        ),
      );
      if (sure ?? false) await moly.disconnect();
    }

    return MolyPage(
      title: s.settings,
      children: [
        if (pair != null) ...[
          _Heading(s.settingsPrivacy),
          SwitchListTile(
            key: const ValueKey('pause'),
            contentPadding: EdgeInsets.zero,
            title: Text(s.settingsPause, style: context.text.labelLarge),
            subtitle: Text(s.settingsPauseBody, style: context.text.bodySmall),
            value: pair.paused,
            onChanged: (paused) async {
              try {
                await moly.setPaused(paused);
              } on ApiFailure catch (failure) {
                if (context.mounted) reportFailure(context, failure);
              }
            },
          ),
          _Heading(s.settingsWidget),
          MolyButton.soft(s.widgetTitle, onPressed: () => context.push('/widget')),
        ],
        _Heading(s.settingsAccount),
        MolyButton.soft(s.editCharacter, onPressed: () => context.push('/character')),
        const SizedBox(height: MolyTokens.spaceSm),
        MolyButton.soft(s.logOut, onPressed: moly.logOut),
        if (pair != null && state.phase == Phase.paired) ...[
          const SizedBox(height: MolyTokens.spaceLg),
          TextButton(
            key: const ValueKey('disconnect'),
            onPressed: () => disconnect(pair.partner.nickname),
            child: Text(s.disconnect(pair.partner.nickname)),
          ),
        ],
        const SizedBox(height: MolyTokens.spaceSm),
        TextButton(
          key: const ValueKey('delete-account'),
          onPressed: () => context.push('/delete-account'),
          child: Text(s.deleteAccount),
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: MolyTokens.spaceLg, bottom: MolyTokens.spaceSm),
    child: Semantics(header: true, child: Text(text, style: context.text.titleMedium)),
  );
}
