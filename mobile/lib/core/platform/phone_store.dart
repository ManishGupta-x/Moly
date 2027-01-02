import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// How buying something ended.
enum Sale {
  paid,

  /// A parent has to allow it first, or the payment takes its time.
  waiting,
  closed,

  /// The store sells nothing right now, or can't be reached.
  none,
}

/// The App Store or Google Play, through RevenueCat, which checks with them what was paid and tells our server. See D63.
///
/// It gets to know people by the random id of their account, and only once they look at the plans. What something costs
/// comes from here. What somebody has never does: that is for our server to say.
class PhoneStore {
  PhoneStore(String key) : _key = kReleaseMode && key.startsWith('test_') ? '' : key;

  /// Made for apps, so it isn't a secret: `--dart-define=MOLY_STORE_KEY=appl_…`, `goog_…`, or `test_…` for RevenueCat's own
  /// store, where nothing costs anything. That one would end a finished app at once, so there it counts as none.
  final String _key;
  Map<String, StoreProduct> _products = {};

  /// Whether this build can sell anything.
  bool get open => _key.isNotEmpty;
  bool get test => _key.startsWith('test_');

  Future<void> _as(String buyer) async {
    if (!await Purchases.isConfigured) {
      await Purchases.setLogLevel(LogLevel.error);
      await Purchases.configure(
        PurchasesConfiguration(_key)
          ..appUserID = buyer
          // Nothing that could tell this phone from others.
          ..deviceIdentifierCollectionMode = DeviceIdentifierCollectionMode.manualOnly,
      );
    } else if (await Purchases.appUserID != buyer) {
      await Purchases.logIn(buyer);
    }
  }

  /// Offer to price, as the store words it. Empty while it can't be reached.
  Future<Map<String, String>> prices(String buyer, {required Set<String> plans, required Set<String> once}) async {
    try {
      await _as(buyer);
      final found = await Future.wait([
        Purchases.getProducts([...plans]),
        Purchases.getProducts([...once], productCategory: ProductCategory.nonSubscription),
      ]);
      // Google adds the kind of payment to the name.
      _products = {for (final product in found.expand((some) => some)) product.identifier.split(':').first: product};
    } on PlatformException catch (problem) {
      _log('prices', problem);
    }
    return {for (final MapEntry(:key, :value) in _products.entries) key: value.priceString};
  }

  /// Opens the store's own window for it.
  Future<Sale> buy(String buyer, String offer) async {
    final product = _products[offer];
    if (product == null) return Sale.none;
    try {
      await _as(buyer);
      await Purchases.purchase(PurchaseParams.storeProduct(product, productChangeInfo: await _change(product)));
      return Sale.paid;
    } on PlatformException catch (problem) {
      switch (PurchasesErrorHelper.getErrorCode(problem)) {
        case PurchasesErrorCode.purchaseCancelledError:
          return Sale.closed;
        case PurchasesErrorCode.paymentPendingError:
          return Sale.waiting;
        case PurchasesErrorCode.productAlreadyPurchasedError:
          return Sale.paid;
        case _:
          _log('buy', problem);
          return Sale.none;
      }
    }
  }

  /// A bigger plan takes the place of the one before. The App Store knows that by itself, Google Play wants to be told.
  Future<StoreProductChangeInfo?> _change(StoreProduct product) async {
    if (defaultTargetPlatform != TargetPlatform.android || test || product.subscriptionPeriod == null) return null;
    final before = (await _running()).where((one) => one.store == Store.playStore).firstOrNull;
    return before == null
        ? null
        : StoreProductChangeInfo(
            before.productIdentifier.split(':').first,
            replacementMode: StoreReplacementMode.withTimeProration, // what is left of the old one isn't lost
          );
  }

  /// Whether somebody pays for a plan in the other kind of store, where this phone can't change anything.
  Future<bool> paysElsewhere(String buyer) async {
    try {
      await _as(buyer);
      final here = test
          ? Store.testStore
          : defaultTargetPlatform == TargetPlatform.android
          ? Store.playStore
          : Store.appStore;
      return (await _running()).any((one) => one.store != here);
    } on PlatformException catch (problem) {
      _log('running', problem);
      return false;
    }
  }

  Future<Iterable<SubscriptionInfo>> _running() async => (await Purchases.getCustomerInfo())
      .subscriptionsByProductIdentifier
      .values
      .where((one) => one.isActive && one.willRenew);

  /// Brings back what was bought with this phone's Apple or Google account. May ask for its password.
  Future<void> restore(String buyer) => _quietly('restore', buyer, Purchases.restorePurchases);

  /// Finishes what was still open, such as a purchase that was paid when the connection was gone. Never asks anything.
  Future<void> catchUp(String buyer) => _quietly('catch up', buyer, Purchases.syncPurchasesForResult);

  Future<void> _quietly(String what, String buyer, Future<Object?> Function() work) async {
    try {
      await _as(buyer);
      await work();
    } on PlatformException catch (problem) {
      _log(what, problem);
    }
  }

  /// Where a subscription can be changed or ended.
  Future<String> manage(String buyer) async {
    String? page;
    await _quietly('manage', buyer, () async => page = (await Purchases.getCustomerInfo()).managementURL);
    return page ??
        (defaultTargetPlatform == TargetPlatform.android
            ? 'https://play.google.com/store/account/subscriptions'
            : 'https://apps.apple.com/account/subscriptions');
  }

  void _log(String what, PlatformException problem) =>
      debugPrint('Store, $what: ${PurchasesErrorHelper.getErrorCode(problem).name}');
}

final phoneStoreProvider = Provider((_) => PhoneStore(const String.fromEnvironment('MOLY_STORE_KEY')));
