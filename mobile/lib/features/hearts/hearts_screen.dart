import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import 'collecting.dart';
import 'hearts_parts.dart';
import 'item_screen.dart';
import 'sample_ad.dart';
import 'streak_screen.dart';

/// The wallet, what fills it, and Hearts for money. Those are never needed.
class HeartsScreen extends ConsumerWidget {
  const HeartsScreen({super.key});

  Future<void> _watch(BuildContext context, WidgetRef ref) async {
    if (needsWallet(context, ref)) return;
    final hearts = ref.read(sampleHeartsProvider.notifier);
    final seen = await showSampleAd(context);
    if (seen) return hearts.watched();
    if (context.mounted) showNote(context, Strings.of(context).adSkipped, low: true);
  }

  Future<void> _buy(BuildContext context, WidgetRef ref, HeartPack pack) async {
    if (needsWallet(context, ref)) return;
    final s = Strings.of(context);
    final sure = await ask(context, title: s.heartsNumber(pack.hearts), body: s.packSure(pack.price), yes: s.packBuy);
    if (!sure) return;
    ref.read(sampleHeartsProvider.notifier).buy(pack);
    if (!context.mounted || ref.read(sampleHeartsProvider).pending != null) return;
    showNote(context, s.heartsPlus(pack.hearts), kind: NoteKind.done, low: true);
  }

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
        if (ref.watch(heartsModeProvider) == HeartsMode.sample)
          ..._sample(context, ref)
        else ...[
          _earning(context, ref, hearts),
          MolyHeading(s.heartsBuy),
          HeartsList(
            children: [
              for (final pack in HeartPack.values)
                _Pack(pack, soon: true, onTap: () => showNote(context, s.packsSoon, low: true)),
            ],
          ),
        ],
      ],
    );
  }

  /// What the real wallet has so far: coming by, and achievements.
  Widget _earning(BuildContext context, WidgetRef ref, Hearts? hearts) {
    final s = Strings.of(context);
    void to(String path) => needsWallet(context, ref) ? null : context.push(path);
    return HeartsList(
      children: [
        HeartsWay(
          'assets/hearts/flame.webp',
          s.reasonVisit,
          hearts == null ? s.streakTitle : s.heartsPlus(hearts.waiting?.hearts ?? hearts.daily),
          key: const ValueKey('to-streak'),
          collect: hearts?.waiting == null ? null : const CollectButton.day(key: ValueKey('collect-day')),
          onTap: () => to('/streak'),
        ),
        HeartsWay(
          'assets/hearts/trophy.webp',
          s.achievements,
          hearts == null ? s.achievementsBody : s.achievementsDone(hearts.collectedCount, hearts.goals.length),
          key: const ValueKey('to-achievements'),
          ready: hearts?.goals.where((goal) => goal.ready).length ?? 0,
          onTap: () => to('/achievements'),
        ),
      ],
    );
  }

  /// Ads and packs that can be tried. They come last, and until then only exist as samples.
  List<Widget> _sample(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final wallet = ref.watch(hasWalletProvider);
    final hearts = ref.watch(sampleHeartsProvider);
    final offline = ref.watch(heartsOfflineProvider);
    final quiet = context.text.labelSmall!.copyWith(fontWeight: FontWeight.w400);
    return [
      _earning(context, ref, wallet ? hearts : null),
      const SizedBox(height: MolyTokens.spaceMd),
      MolyPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Row(
              spacing: 14,
              children: [
                const AdSign(size: 46),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.adTitle, style: context.text.labelLarge!.copyWith(fontWeight: FontWeight.w600)),
                      Text(
                        s.adRule(SampleHearts.adPause.inMinutes, SampleHearts.mostAds),
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AdButton(offline: offline, onWatch: () => _watch(context, ref)),
          ],
        ),
      ),
      MolyHeading(s.heartsBuy),
      HeartsList(
        children: [
          for (final pack in HeartPack.values)
            _Pack(
              pack,
              waits: hearts.pending == pack,
              onTap: hearts.pending != null
                  ? null
                  : offline
                  ? () => showNote(context, s.errorOffline, kind: NoteKind.problem, low: true)
                  : () => _buy(context, ref, pack),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text(s.packsOnce, textAlign: TextAlign.center, style: quiet),
      const SizedBox(height: 2),
      Text(s.heartsSample, textAlign: TextAlign.center, style: quiet),
      if (wallet) const Center(child: TryStates()),
    ];
  }
}

/// What can be done about an ad right now. Anything but "ready" is only said, in the same place.
class AdButton extends ConsumerStatefulWidget {
  const AdButton({required this.offline, required this.onWatch, super.key});

  final bool offline;
  final Future<void> Function() onWatch;

  @override
  ConsumerState<AdButton> createState() => _AdButtonState();
}

class _AdButtonState extends ConsumerState<AdButton> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final hearts = ref.watch(sampleHeartsProvider);
    _timer?.cancel();
    final state = hearts.ad;
    var left = 0;
    if (state == AdState.waiting) {
      final wait = hearts.nextAd!.difference(hearts.clock);
      left = (wait.inSeconds / 60).ceil().clamp(1, SampleHearts.adPause.inMinutes);
      // Until the number changes, or the next ad is there.
      _timer = Timer(wait - Duration(minutes: left - 1) + const Duration(milliseconds: 50), () {
        if (mounted) setState(() {});
      });
    }
    Widget said(IconData? icon, String words) => Said(icon, words, key: ValueKey(words));
    final Widget now = widget.offline
        ? said(Icons.cloud_off_rounded, s.offlineShort)
        : switch (state) {
            AdState.ready => MolyButton(
              s.adWatch(SampleHearts.perAd),
              key: const ValueKey('watch'),
              onPressed: widget.onWatch,
            ),
            AdState.waiting => said(Icons.schedule_rounded, s.adIn(left)),
            AdState.dayFull => said(Icons.bedtime_rounded, s.adFull),
            AdState.none => said(Icons.hourglass_empty_rounded, s.adNone),
            AdState.verifying => said(null, s.adChecking),
          };
    return AnimatedSwitcher(
      duration: context.feedback,
      layoutBuilder: (now, before) => Stack(fit: StackFit.passthrough, children: [...before, ?now]),
      child: now,
    );
  }
}

class _Pack extends StatelessWidget {
  const _Pack(this.pack, {required this.onTap, this.waits = false, this.soon = false});

  final HeartPack pack;
  final bool waits;

  /// It can't be bought yet, and has no price: only a store knows that.
  final bool soon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: onTap != null,
        child: InkWell(
          key: ValueKey('pack-${pack.name}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(MolyTokens.spaceMd, 9, MolyTokens.spaceMd, 9),
            child: Row(
              children: [
                HeartsPicture('assets/hearts/${pack.name}.webp', size: 48),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.heartsNumber(pack.hearts),
                        style: context.text.labelLarge!.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (waits) Text(s.packWaits, style: context.text.labelSmall),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedOpacity(
                  duration: context.feedback,
                  opacity: onTap == null && !waits ? 0.45 : 1,
                  child: waits
                      ? SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: context.colors.primary),
                        )
                      : HeartsTag(
                          child: Text(
                            soon ? s.soon : pack.price,
                            style: buttonFont(15).copyWith(color: context.colors.primary),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Every state of these pages at once would take days to see. Only there while the Hearts are made up.
class TryStates extends ConsumerWidget {
  const TryStates({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    return TextButton.icon(
      key: const ValueKey('try-states'),
      icon: const Icon(Icons.science_rounded, size: 18),
      label: Text(s.sampleTry),
      style: TextButton.styleFrom(textStyle: buttonFont(15)),
      onPressed: () async {
        final hearts = ref.read(sampleHeartsProvider.notifier);
        final chosen = await pickOne<String>(
          context,
          title: s.sampleTry,
          options: {
            'next': s.sampleNextDay,
            'miss': s.sampleMissDay,
            'skip': s.sampleSkipPause,
            'none': s.sampleNoAds,
            'slow': s.sampleSlow,
            'settle': s.sampleSettle,
            'refund': s.sampleRefund,
            'spend': s.sampleSpend,
            'reset': s.sampleReset,
          },
        );
        switch (chosen) {
          case 'next':
            hearts.comeBackIn(1);
          case 'miss':
            hearts.comeBackIn(2);
          case 'skip':
            hearts.skipPause();
          case 'none':
            hearts.runOutOfAds();
          case 'slow':
            hearts.slowDownPayments();
          case 'settle':
            hearts.settle();
          case 'refund':
            hearts.refund();
          case 'spend':
            hearts.spendAll();
          case 'reset':
            hearts.startOver();
        }
      },
    );
  }
}
