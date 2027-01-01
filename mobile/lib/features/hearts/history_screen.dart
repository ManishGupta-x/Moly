import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/network/api_client.dart';
import '../../core/state/hearts.dart';
import '../../core/state/wallet.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import 'hearts_parts.dart';
import 'item_screen.dart';
import 'streak_screen.dart';

/// Every plus and minus, the newest first.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      WithWallet(Strings.of(context).heartsHistory, builder: (context, ref, _) => _page(context, ref));

  Widget _page(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    if (ref.watch(heartsModeProvider) == HeartsMode.sample) {
      final hearts = ref.watch(sampleHeartsProvider);
      return HeartsPage(s.heartsHistory, children: [_list(hearts.entries, hearts.clock)]);
    }
    final history = ref.watch(historyProvider);
    return HeartsPage(
      s.heartsHistory,
      children: [
        if (history.value case final known?) ...[
          if (known.entries.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 96),
              child: Text(s.historyEmpty, textAlign: TextAlign.center, style: context.text.bodySmall),
            )
          else
            _list(known.entries, DateTime.now()),
          if (known.next != null) _Earlier(ref.read(historyProvider.notifier).more),
        ] else if (history.hasError) ...[
          const SizedBox(height: 96),
          Text(
            failureText(s, switch (history.error) {
              final ApiFailure failure => failure,
              _ => const ApiFailure('INTERNAL_ERROR'),
            }),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: MolyTokens.spaceMd),
          MolyButton.soft(s.retry, onPressed: () async => ref.invalidate(historyProvider)),
        ] else
          const Padding(
            padding: EdgeInsets.only(top: 96),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Widget _list(List<HeartEntry> entries, DateTime today) =>
      HeartsList(children: [for (final entry in entries) _Line(entry, today: today)]);
}

/// Fetches the page before. It stays where it is when that fails.
class _Earlier extends StatelessWidget {
  const _Earlier(this.onMore);

  final Future<void> Function() onMore;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: MolyTokens.spaceMd),
      child: MolyButton.soft(
        s.historyEarlier,
        key: const ValueKey('earlier'),
        onPressed: () async {
          try {
            await onMore();
          } on ApiFailure catch (failure) {
            if (context.mounted) showNote(context, failureText(s, failure), kind: NoteKind.problem, low: true);
          }
        },
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.entry, {required this.today});

  final HeartEntry entry;
  final DateTime today;

  (Widget, String) _about(Strings s) {
    Widget picture(String asset) => HeartsPicture(asset, size: 40);
    return switch ((entry.reason, entry.about)) {
      (Reason.unlock, final ShopItem item) => (picture(item.picture), item.label(s)),
      (Reason.achievement, final Achievement reached) => (picture(reached.picture), reached.label(s)),
      (Reason.pack, final HeartPack pack) => (picture('assets/hearts/${pack.name}.webp'), s.reasonPack),
      (Reason.refund, final HeartPack pack) => (picture('assets/hearts/${pack.name}.webp'), s.reasonRefund),
      (Reason.visit, _) => (picture('assets/hearts/flame.webp'), s.reasonVisit),
      (Reason.week, _) => (picture('assets/hearts/gift.webp'), s.reasonWeek),
      (Reason.ad, _) => (const AdSign(size: 38), s.adTitle),
      (Reason.sample, _) => (picture('assets/hearts/heart.webp'), s.reasonSample),
      _ => (picture('assets/hearts/heart.webp'), s.shopHearts),
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final (picture, words) = _about(s);
    final time = entry.at;
    final day = DateUtils.isSameDay(time, today) ? s.streakNow : DateFormat.MMMd(s.localeName).format(time);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: 10),
        child: Row(
          children: [
            SizedBox.square(dimension: 44, child: Center(child: picture)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(words, style: context.text.labelLarge!.copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
                  Text(day, style: context.text.labelSmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              heartsText(entry.amount, signed: true),
              style: context.text.labelLarge!.copyWith(
                fontWeight: FontWeight.w700,
                color: entry.amount > 0 ? context.colors.primary : null,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
