import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_page.dart';

/// Visible for a blink, or until there is a connection when the phone knows nothing yet.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final offline = ref.watch(molyProvider.select((m) => m.offline));
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(MolyTokens.spaceGutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: MolyTokens.spaceMd,
            children: [
              const MomentIcon('misstoo', size: 96),
              Text(s.appName, style: context.text.headlineMedium),
              Text(offline ? s.errorOffline : s.tagline, textAlign: TextAlign.center),
              if (offline) MolyButton(s.retry, onPressed: ref.read(molyProvider.notifier).refresh),
            ],
          ),
        ),
      ),
    );
  }
}
