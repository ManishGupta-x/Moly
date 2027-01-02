import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/network/api_client.dart';
import '../../core/platform/sounds.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import 'collecting.dart';
import 'hearts_parts.dart';

/// One thing up close: what it costs and what is left then. Once it is someone's own, it can be worn.
class ItemScreen extends ConsumerWidget {
  const ItemScreen(this.item, {super.key});

  final ShopItem item;

  /// Says what went wrong, if anything did. True when it worked.
  Future<bool> _try(BuildContext context, Future<void> Function() change) async {
    try {
      await change();
      return true;
    } on ApiFailure catch (failure) {
      if (context.mounted) {
        showNote(context, failureText(Strings.of(context), failure), kind: NoteKind.problem, low: true);
      }
      return false;
    }
  }

  Future<void> _wear(BuildContext context, WidgetRef ref) async {
    final sample = ref.read(heartsModeProvider) == HeartsMode.sample;
    final worn = await _try(context, () => ref.read(wardrobeProvider).wear(item));
    if (worn && sample && context.mounted) showNote(context, Strings.of(context).wornSample, low: true);
  }

  Future<void> _unlock(BuildContext context, WidgetRef ref) async {
    if (needsWallet(context, ref)) return;
    final party = Party.from(context, ref);
    if (!await _try(context, () => ref.read(wardrobeProvider).unlock(item)) || !context.mounted) return;
    party.begin(null, MolySound.celebrate);
    unawaited(
      showFade<bool>(context, (_) => _Unlocked(item)).then((wear) async {
        if (wear == true && context.mounted) await _wear(context, ref);
      }),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final screen = MediaQuery.sizeOf(context);
    return HeartsPage(
      item.kind == ItemKind.avatar ? s.itemAvatar : s.itemExtra,
      children: [
        const SizedBox(height: MolyTokens.spaceSm),
        Center(
          child: Treasure.of(
            ItemPicture(item),
            size: min((screen.width - 40) / 1.5, screen.height * 0.36) * (item.kind == ItemKind.avatar ? 1.12 : 0.94),
          ),
        ),
        SizedBox(height: item.kind == ItemKind.avatar ? MolyTokens.spaceMd : MolyTokens.spaceLg),
        MolyPanel(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10), // the last button brings its own space
          child: AnimatedSize(
            duration: context.feedback * 2,
            curve: Curves.easeInOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(item.label(s), style: context.text.headlineMedium, textAlign: TextAlign.center),
                ),
                const SizedBox(height: MolyTokens.spaceMd),
                ..._below(context, ref, s),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _below(BuildContext context, WidgetRef ref, Strings s) {
    final hearts = ref.watch(heartsProvider);
    final offline = ref.watch(heartsOfflineProvider);
    final locked = offline ? () => showNote(context, s.errorOffline, kind: NoteKind.problem, low: true) : null;
    if (hearts != null && hearts.owned.contains(item)) {
      final worn = ref.watch(wornProvider);
      final hood = item.kind == ItemKind.extra ? worn.where((other) => other.hood).firstOrNull : null;
      return [
        Center(child: ItemTag(item)),
        const SizedBox(height: MolyTokens.spaceMd),
        if (worn.contains(item))
          TintedButton(
            s.itemTakeOff,
            key: const ValueKey('take-off'),
            onPressed: () => _try(context, () => ref.read(wardrobeProvider).takeOff(item.kind)),
          )
        else
          MolyButton(
            s.itemWear,
            key: const ValueKey('wear'),
            onLocked: hood != null ? () => showNote(context, s.itemHood(hood.label(s)), low: true) : locked,
            onPressed: () => _wear(context, ref),
          ),
        const SizedBox(height: 10),
      ];
    }
    final price = ref.watch(priceProvider(item));
    final later = TextButton(onPressed: () => context.pop(), child: Text(s.unlockLater));
    if (price == null) {
      return [Said(Icons.schedule_rounded, s.shopSoon), const SizedBox(height: MolyTokens.spaceXs), later];
    }
    final missing = hearts?.missing(item) ?? 0;
    Widget line(String label, int count, {bool strong = false}) => Row(
      spacing: MolyTokens.spaceSm,
      children: [
        Expanded(
          child: Text(
            label,
            style: strong
                ? context.text.labelLarge!.copyWith(fontSize: 16, fontWeight: FontWeight.w600)
                : context.text.bodyMedium!.copyWith(fontSize: 16),
          ),
        ),
        HeartCount(count),
      ],
    );
    return [
      if (hearts != null) ...[
        line(s.heartsYours, hearts.balance),
        const SizedBox(height: 10),
        missing > 0
            ? line(s.unlockMissing, missing, strong: true)
            : line(s.unlockAfter, hearts.balance - price, strong: true),
        const SizedBox(height: MolyTokens.spaceGutter),
      ],
      if (missing > 0) ...[
        MolyButton(
          s.heartsBuy,
          key: const ValueKey('buy-hearts'),
          icon: const Icon(Icons.favorite_rounded, size: 21),
          onPressed: () async => unawaited(context.push('/hearts')),
        ),
        const SizedBox(height: MolyTokens.spaceMd),
        _FreeWays(hearts!),
      ] else
        MolyButton(
          s.unlockFor(price),
          key: const ValueKey('unlock'),
          onLocked: locked,
          onPressed: () => _unlock(context, ref),
        ),
      const SizedBox(height: MolyTokens.spaceXs),
      later,
    ];
  }
}

/// A quiet button on a card, where the usual one would have the card's own color.
class TintedButton extends StatelessWidget {
  const TintedButton(this.label, {required this.onPressed, super.key});

  final String label;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) => ElevatedButtonTheme(
    data: ElevatedButtonThemeData(
      style: ElevatedButtonTheme.of(context).style!.copyWith(
        backgroundColor: WidgetStatePropertyAll(
          context.moly.heart.withValues(alpha: 0.12).over(context.colors.secondary),
        ),
      ),
    ),
    child: MolyButton.soft(label, onPressed: onPressed),
  );
}

/// What gives Hearts without paying, for someone who hasn't enough.
class _FreeWays extends ConsumerWidget {
  const _FreeWays(this.hearts);

  final Hearts hearts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final ways = [
      (
        'visit',
        '/streak',
        const HeartsPicture('assets/hearts/flame.webp', size: 42),
        s.reasonVisit,
        hearts.waiting?.hearts ?? hearts.daily,
      ),
      (
        'achievements',
        '/achievements',
        const HeartsPicture('assets/hearts/trophy.webp', size: 42),
        s.achievements,
        hearts.toReach,
      ),
      // Nothing to earn as long as none can be watched. Then it says "Soon".
      (
        'ad',
        '/hearts',
        const AdSign(size: 40),
        s.adTitle,
        ref.watch(heartsModeProvider) == HeartsMode.sample ? SampleHearts.perAd : null,
      ),
    ];
    Widget way((String, String, Widget, String, int?) one) {
      final (id, path, picture, name, earns) = one;
      final words = [
        Text(name, textAlign: large ? TextAlign.start : TextAlign.center, style: context.text.labelSmall),
        if (earns != 0)
          Text(
            earns == null ? s.soon : heartsText(earns, signed: true),
            style: context.text.labelMedium!.copyWith(color: context.colors.primary, fontWeight: FontWeight.w700),
          ),
      ];
      final sign = SizedBox.square(dimension: 44, child: Center(child: picture));
      return MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            key: ValueKey('way-$id'),
            borderRadius: BorderRadius.circular(MolyTokens.radiusButton),
            onTap: () => context.push(path),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
              // Long words need the whole width when they are large.
              child: large
                  ? Row(
                      spacing: 12,
                      children: [
                        sign,
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: words),
                        ),
                      ],
                    )
                  : Column(spacing: 4, children: [sign, ...words]),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MolyTokens.spaceXs,
      children: [
        Semantics(
          header: true,
          child: Text(
            s.unlockFree,
            style: context.text.labelMedium!.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
        ),
        if (large)
          ...ways.map(way)
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final one in ways) Expanded(child: way(one))],
          ),
      ],
    );
  }
}

/// The sign for an ad: a small screen.
class AdSign extends StatelessWidget {
  const AdSign({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.moly.heart.withValues(alpha: 0.14).over(context.colors.secondary),
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: SizedBox.square(
      dimension: size,
      child: VividIcon(Icons.smart_display_rounded, size: size * 0.58, color: context.moly.fill),
    ),
  );
}

/// The moment after unlocking. The picture grows softly into its place.
class _Unlocked extends ConsumerWidget {
  const _Unlocked(this.item);

  final ShopItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final left = ref.watch(heartsProvider.select((hearts) => hearts?.balance ?? 0));
    final covered = item.kind == ItemKind.extra && ref.watch(wornProvider).any((other) => other.hood);
    final size = min(heroWidth(context) * 0.62, 210.0);
    return Dialog(
      insetPadding: const EdgeInsets.all(MolyTokens.spaceGutter),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(MolyTokens.spaceGutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: TweenAnimationBuilder(
                  tween: Tween<double>(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0.6, end: 1),
                  duration: const Duration(milliseconds: 620),
                  curve: Curves.easeOutBack,
                  builder: (context, now, child) => Transform.scale(scale: now, child: child),
                  child: Treasure.of(ItemPicture(item), size: size),
                ),
              ),
              const SizedBox(height: MolyTokens.spaceSm),
              Semantics(
                header: true,
                child: Text(s.unlocked, style: context.text.headlineMedium, textAlign: TextAlign.center),
              ),
              Text(s.unlockedLeft(left), textAlign: TextAlign.center, style: context.text.bodySmall),
              const SizedBox(height: MolyTokens.spaceMd),
              if (!covered) ...[
                MolyButton(
                  s.itemWear,
                  key: const ValueKey('wear-now'),
                  onPressed: () async => Navigator.pop(context, true),
                ),
                const SizedBox(height: MolyTokens.spaceXs),
              ],
              TextButton(
                key: const ValueKey('wear-later'),
                onPressed: () => Navigator.pop(context, false),
                child: Text(s.unlockedLater),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
