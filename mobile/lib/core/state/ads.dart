import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/ads.dart';
import '../storage/vault.dart';
import 'wallet.dart';

/// What stands in the way of the next ad, besides what the server says.
enum AdMood { fine, none, checking }

/// Watching an ad for Hearts: our server announces it, Google shows it, and tells our server that it was watched.
class AdWatching extends Notifier<AdMood> {
  Timer? _again;

  /// The last pause, as it stood before the ad.
  DateTime? _before;

  @override
  AdMood build() {
    ref.onDispose(() => _again?.cancel());
    return AdMood.fine;
  }

  /// How it ended. Fails like any other request when our server can't be reached.
  Future<AdEnd> watch() async {
    final wallet = ref.read(walletProvider.notifier);
    final ads = ref.read(adsProvider);
    _before = ref.read(walletProvider)?.ad?.next;
    final end = await ads.show(await wallet.announceAd());
    if (!ref.mounted) return end;
    if (await ads.asksFirst) {
      await ref.read(vaultProvider).saveAdChoices();
      ref.invalidate(adChoicesProvider);
    }
    if (end == AdEnd.none) {
      state = AdMood.none;
      _again?.cancel();
      _again = Timer(const Duration(minutes: 1), () => state = AdMood.fine);
    }
    return end;
  }

  /// Waits until Google's word has reached our server. False when that takes too long: it can still come later.
  Future<bool> arrives() async {
    state = AdMood.checking;
    final arrived = await ref.read(walletProvider.notifier).adArrives(_before);
    if (ref.mounted) state = AdMood.fine;
    return arrived;
  }
}

/// Whether the settings offer to answer Google's question about ads differently.
final adChoicesProvider = FutureProvider(
  (ref) async => ref.watch(adsModeProvider) != AdsMode.off && await ref.watch(vaultProvider).adChoices,
);

final adWatchingProvider = NotifierProvider<AdWatching, AdMood>(AdWatching.new);
