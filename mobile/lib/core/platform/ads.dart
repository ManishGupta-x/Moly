import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Which ads there are. A build decides it: `--dart-define=MOLY_ADS=test`, or `real`. See D62.
enum AdsMode {
  /// None, and Google never hears of this phone.
  off,

  /// Google's own samples. Everybody may tap on these.
  test,

  /// They earn money. Whoever works on Moly must never tap on one: Google closes accounts for that.
  real,
}

final adsModeProvider = Provider(
  (_) => AdsMode.values.asNameMap()[const String.fromEnvironment('MOLY_ADS')] ?? AdsMode.off,
);

enum AdEnd {
  watched,
  closed,

  /// There was none to show.
  none,
}

/// Google's ads. Nothing of it starts before somebody has asked for an ad: until then Google doesn't hear of this phone.
class Ads {
  const Ads(this._mode);

  final AdsMode _mode;

  /// The places for them at AdMob. The server knows ours too, and counts no others.
  String get _place => switch ((_mode, defaultTargetPlatform)) {
    (AdsMode.real, TargetPlatform.iOS) => 'ca-app-pub-3092103514532929/1173692152',
    (AdsMode.real, _) => 'ca-app-pub-3092103514532929/3285472296',
    (_, TargetPlatform.iOS) => 'ca-app-pub-3940256099942544/1712485313',
    _ => 'ca-app-pub-3940256099942544/5224354917',
  };

  /// Shows one. Google sends [watch] to our server once it was watched, and that alone earns something.
  Future<AdEnd> show(String watch) async {
    if (!await _agreed()) return AdEnd.none;
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg),
    );
    await MobileAds.instance.initialize();
    final ad = await _load();
    if (ad == null) return AdEnd.none;
    await ad.setServerSideOptions(ServerSideVerificationOptions(customData: watch));
    final end = Completer<AdEnd>();
    var watched = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) async {
        unawaited(ad.dispose());
        // That it was watched may be told a moment after it was closed.
        if (!watched) await Future<void>.delayed(const Duration(milliseconds: 400));
        end.complete(watched ? AdEnd.watched : AdEnd.closed);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        unawaited(ad.dispose());
        end.complete(AdEnd.none);
      },
    );
    await ad.show(onUserEarnedReward: (_, _) => watched = true);
    return end.future;
  }

  /// In some countries people are asked first, in Google's own window. What they answered is kept on the phone.
  Future<bool> _agreed() async {
    await _ask(ConsentForm.loadAndShowConsentFormIfRequired);
    return ConsentInformation.instance.canRequestAds();
  }

  /// Whether this is such a country. Known once an ad was asked for.
  Future<bool> get asksFirst async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  /// Opens that window again, to answer differently.
  Future<void> askAgain() => _ask(ConsentForm.showPrivacyOptionsForm);

  Future<void> _ask(Future<void> Function(OnConsentFormDismissedListener onDone) show) {
    final asked = Completer<void>();
    void done() => asked.isCompleted ? null : asked.complete();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => unawaited(show((_) => done())),
      (_) => done(), // without a connection the last answer counts
    );
    return asked.future;
  }

  /// Not chosen by what somebody did before, here or elsewhere.
  Future<RewardedAd?> _load() {
    final loaded = Completer<RewardedAd?>();
    unawaited(
      RewardedAd.load(
        adUnitId: _place,
        request: const AdRequest(nonPersonalizedAds: true),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) => loaded.isCompleted ? unawaited(ad.dispose()) : loaded.complete(ad),
          onAdFailedToLoad: (error) {
            debugPrint('No ad: ${error.code} ${error.message}');
            if (!loaded.isCompleted) loaded.complete(null);
          },
        ),
      ),
    );
    return loaded.future.timeout(
      const Duration(seconds: 20),
      onTimeout: () {
        loaded.complete(null);
        return null;
      },
    );
  }
}

final adsProvider = Provider((ref) => Ads(ref.watch(adsModeProvider)));
