import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'hearts_parts.dart';
import 'item_screen.dart';
import 'streak_screen.dart';

/// Every plus and minus, the newest first.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final hearts = ref.watch(heartsProvider);
    return HeartsPage(
      s.heartsHistory,
      children: [
        HeartsList(children: [for (final entry in hearts.entries) _Line(entry, today: hearts.today)]),
      ],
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
      _ => (picture('assets/hearts/heart.webp'), s.reasonSample),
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
