import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import 'hearts_parts.dart';
import 'item_screen.dart';
import 'sample_ad.dart';
import 'streak_screen.dart';

/// The wallet, and the two ways to fill it faster: an ad now and then, or money. Neither is ever needed.
class HeartsScreen extends ConsumerWidget {
  const HeartsScreen({super.key});

  Future<void> _watch(BuildContext context, WidgetRef ref) async {
    if (needsWallet(context, ref)) return;
    final hearts = ref.read(heartsProvider.notifier);
    final seen = await showSampleAd(context);
    if (seen) return hearts.watched();
    if (context.mounted) showNote(context, Strings.of(context).adSkipped, low: true);
  }

  Future<void> _buy(BuildContext context, WidgetRef ref, HeartPack pack) async {
    if (needsWallet(context, ref)) return;
    final s = Strings.of(context);
    final sure = await ask(context, title: s.heartsNumber(pack.hearts), body: s.packSure(pack.price), yes: s.packBuy);
    if (!sure) return;
    ref.read(heartsProvider.notifier).buy(pack);
    if (!context.mounted || ref.read(heartsProvider).pending != null) return;
    showNote(context, s.heartsPlus(pack.hearts), kind: NoteKind.done, low: true);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final hearts = ref.watch(heartsProvider);
    final wallet = ref.watch(hasWalletProvider);
    final offline = ref.watch(heartsOfflineProvider);
    final quiet = context.text.labelSmall!.copyWith(fontWeight: FontWeight.w400);
    return HeartsPage(
      s.heartsGet,
      trailing: wallet
          ? RoundButton(
              Icons.history_rounded,
              key: const ValueKey('history'),
              tooltip: s.heartsHistory,
              onPressed: () => context.push('/heart-history'),
            )
          : const SizedBox.shrink(),
      children: [
        Center(
          child: PopsWith(
            value: wallet ? hearts.balance : 0,
            child: const Treasure('assets/hearts/heart.webp', size: 104),
          ),
        ),
        const SizedBox(height: MolyTokens.spaceSm),
        if (wallet) ...[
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
                        Text(s.adRule(Hearts.adPause.inMinutes, Hearts.mostAds), style: context.text.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              AdButton(offline: offline, onWatch: () => _watch(context, ref)),
            ],
          ),
        ),
        MolyHeading(s.packs),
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
      ],
    );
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
    final hearts = ref.watch(heartsProvider);
    _timer?.cancel();
    final state = hearts.ad;
    var left = 0;
    if (state == AdState.waiting) {
      final wait = hearts.nextAd!.difference(hearts.today);
      left = (wait.inSeconds / 60).ceil().clamp(1, Hearts.adPause.inMinutes);
      // Until the number changes, or the next ad is there.
      _timer = Timer(wait - Duration(minutes: left - 1) + const Duration(milliseconds: 50), () {
        if (mounted) setState(() {});
      });
    }
    Widget said(IconData? icon, String words) => _Said(icon, words, key: ValueKey(words));
    final Widget now = widget.offline
        ? said(Icons.cloud_off_rounded, s.offlineShort)
        : switch (state) {
            AdState.ready => MolyButton(
              s.adWatch(Hearts.perAd),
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

/// Stands where a button was, and isn't one.
class _Said extends StatelessWidget {
  const _Said(this.icon, this.words, {super.key});

  /// Null while something is on its way.
  final IconData? icon;
  final String words;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onSurface.withValues(alpha: 0.86);
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: MolyTokens.spaceSm),
        decoration: ShapeDecoration(
          color: context.colors.onSurface.withValues(alpha: 0.07),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: MolyTokens.spaceSm,
          children: [
            icon == null
                ? SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: color))
                : Icon(icon, size: 19, color: color),
            Flexible(
              child: Text(
                words,
                textAlign: TextAlign.center,
                style: buttonFont(16).copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pack extends StatelessWidget {
  const _Pack(this.pack, {required this.waits, required this.onTap});

  final HeartPack pack;
  final bool waits;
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
            padding: const EdgeInsetsDirectional.fromSTEB(MolyTokens.spaceMd, 9, 12, 9),
            child: Row(
              children: [
                HeartsPicture('assets/hearts/${pack.name}.webp', size: 48),
                const SizedBox(width: 12),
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
                          child: Text(pack.price, style: buttonFont(15).copyWith(color: context.colors.primary)),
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
        final hearts = ref.read(heartsProvider.notifier);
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
            hearts.visitAgainIn(1);
          case 'miss':
            hearts.visitAgainIn(2);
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
