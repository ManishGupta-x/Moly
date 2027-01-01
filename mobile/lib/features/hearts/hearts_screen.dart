import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import 'heart_ways.dart';
import 'hearts_parts.dart';

/// The wallet, and what fills it.
class HeartsScreen extends ConsumerWidget {
  const HeartsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final hearts = ref.watch(heartsProvider);
    return HeartsPage(
      s.heartsGet,
      trailing: hearts != null
          ? RoundButton(
              Icons.history_rounded,
              key: const ValueKey('history'),
              tooltip: s.heartsHistory,
              onPressed: () => context.push('/heart-history'),
            )
          : const SizedBox.shrink(),
      children: [
        Center(
          child: PopsWith(value: hearts?.balance ?? 0, child: Treasure('assets/hearts/heart.webp', size: 104)),
        ),
        const SizedBox(height: MolyTokens.spaceSm),
        if (hearts != null) ...[
          CountingHearts(
            hearts.balance,
            builder: (context, shown) => Text(
              shown < 0 ? '${heartsText(shown)} ${s.shopHearts}' : s.heartsNumber(shown),
              key: const ValueKey('balance-large'),
              style: context.text.headlineMedium,
              textAlign: TextAlign.center,
            ),
          ),
          Text(
            hearts.balance < 0 ? s.refundBelow : s.heartsYours,
            textAlign: TextAlign.center,
            style: context.text.bodySmall,
          ),
        ] else
          Text(s.heartsSignIn, textAlign: TextAlign.center),
        const SizedBox(height: MolyTokens.spaceGutter),
        const HeartWays(),
        if (hearts != null && ref.watch(heartsModeProvider) == HeartsMode.sample) const Center(child: TryStates()),
      ],
    );
  }
}
