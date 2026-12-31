import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/network/api_client.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/couple_scene.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_page.dart';
import 'two_places.dart';

/// Shown once, right after both people said yes.
class TogetherScreen extends ConsumerWidget {
  const TogetherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final moly = ref.read(molyProvider.notifier);
    final pair = ref.watch(molyProvider).pair;
    if (pair == null) return const Scaffold();
    return MolyPage(
      canGoBack: false,
      actions: [
        MolyButton(
          s.togetherHello,
          icon: const MomentIcon('awake', size: 24),
          onPressed: () async {
            try {
              await moly.share(StatusKind.awake);
              moly.celebrated();
            } on ApiFailure catch (failure) {
              if (context.mounted) showNote(context, failureText(s, failure, sharing: true), kind: NoteKind.problem);
            }
          },
        ),
        MolyButton.soft(
          s.widgetAdd,
          onPressed: () async {
            final router = GoRouter.of(context);
            moly.celebrated();
            router.go('/guide?part=widget');
          },
        ),
        TextButton(onPressed: moly.celebrated, child: Text(s.widgetLater)),
      ],
      children: [
        const SizedBox(height: MolyTokens.spaceSm),
        ClipRRect(
          borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
          child: AspectRatio(aspectRatio: 1.15, child: CoupleScene(pair: pair, bubbles: false)),
        ),
        const SizedBox(height: MolyTokens.spaceLg),
        PairTitle(s.togetherTitle, body: s.togetherBody),
      ],
    );
  }
}
