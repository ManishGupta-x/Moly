import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../catalog.g.dart';
import '../model/models.dart';
import '../network/api_client.dart';
import '../platform/phone_store.dart';
import '../storage/vault.dart';
import 'moly_controller.dart';

/// What the plans are meant to cost, for as long as nothing is on sale. A year is 20% off twelve months. They are the prices of the test shop on the
/// server (`SandboxShop.java`). A real shop has its own, in the money of whoever is buying.
const plannedPrices = {
  'plus_monthly': '₹99',
  'plus_yearly': '₹949',
  'pro_monthly': '₹179',
  'pro_yearly': '₹1,699',
  'lifetime': '₹4,999',
};

/// How many percent a year costs less than twelve months, rounded down. It is worked out from the [prices] on screen, so
/// that it is also true for a shop's own. Null if there is nothing worth saying, or a price can't be read.
int? savedByYear(Map<String, String> prices, String plan) {
  double? cost(String id) => _amount(prices['${plan}_$id'] ?? '');
  final (month, year) = (cost('monthly'), cost('yearly'));
  if (month == null || year == null || month <= 0) return null;
  // The small extra keeps an exact 20 from being counted as 19.999…
  final saved = ((1 - year / (12 * month)) * 100 + 1e-6).floor();
  return saved >= 5 && saved < 100 ? saved : null;
}

/// What twelve single months cost, written the way the shop writes its prices. Null unless a year is cheaper.
String? twelveMonths(Map<String, String> prices, String plan) {
  if (savedByYear(prices, plan) == null) return null;
  final month = prices['${plan}_monthly']!;
  final found = _number.firstMatch(month)!;
  final number = found.group(0)!;
  final cents = _cents.firstMatch(number)?.group(1) ?? '';
  final digits = '${int.parse(number.replaceAll(RegExp(r'\D'), '')) * 12}'.padLeft(cents.length + 1, '0');
  final mark = cents.isEmpty ? '' : number[number.length - cents.length - 1];
  // Thousands are set apart like in one of the two prices, if either is that large.
  final thousands =
      RegExp(r'\d([.,\s’])\d{3}(?!\d)').firstMatch('$month ${prices['${plan}_yearly']}')?.group(1) ??
      (mark == ',' ? '.' : ',');
  final whole = digits
      .substring(0, digits.length - cents.length)
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => thousands);
  return month.replaceRange(found.start, found.end, '$whole$mark${digits.substring(digits.length - cents.length)}');
}

final _number = RegExp(r'\d(?:[\d.,\s’]*\d)?');
final _cents = RegExp(r'[.,](\d{1,2})$');

/// The number in a price such as `₹1,499`, `€14.99` or `14,99 €`. Up to two digits after the last mark are cents.
double? _amount(String price) {
  final number = _number.firstMatch(price)?.group(0);
  if (number == null) return null;
  final cents = _cents.firstMatch(number)?.group(1);
  final digits = number.replaceAll(RegExp(r'\D'), '');
  return cents == null
      ? double.parse(digits)
      : double.parse('${digits.substring(0, digits.length - cents.length)}.$cents');
}

/// Which plan this couple has, as the server checked it. The app never unlocks anything by itself.
@immutable
class Access {
  const Access({
    this.level = PlanLevel.free,
    this.plan = 'free',
    this.source = 'NONE',
    this.state = 'NONE',
    this.offer,
    this.until,
    this.billing = 'OFF',
    this.prices = const {},
  });

  Access.fromJson(Json json)
    : level = PlanLevel.values.asNameMap()[json['level']] ?? PlanLevel.free,
      plan = json['plan'] as String? ?? 'free',
      source = json['source'] as String? ?? 'NONE',
      state = json['state'] as String? ?? 'NONE',
      offer = json['offer'] as String?,
      until = DateTime.tryParse(json['expiresAt'] as String? ?? ''),
      billing = json['billing'] as String? ?? 'OFF',
      prices = (json['prices'] as Json? ?? const {}).cast();

  final PlanLevel level;
  final String plan;

  /// OWN, PARTNER or NONE.
  final String source;

  /// PENDING, ACTIVE, GRACE, CANCELED, EXPIRED, REFUNDED, REVOKED or NONE. Only told to the person who bought.
  final String state;
  final String? offer;

  /// Null for a lifetime purchase and for the free plan.
  final DateTime? until;

  /// OFF until the owner of Moly switches buying on. REVENUECAT for the phone's own store, SANDBOX on test servers.
  final String billing;

  /// Offer → price as the shop words it. Empty while nothing is on sale, or nobody has asked the phone's store yet.
  final Map<String, String> prices;

  bool get canBuy => billing != 'OFF';

  /// The prices to show. Next to something that can be bought, only what the shop really asks for.
  Map<String, String> get shownPrices => canBuy ? prices : plannedPrices;

  /// Whether it is paid for again and again, by this person.
  bool get renews => source == 'OWN' && until != null && state != 'CANCELED';

  Access _selling(String billing, Map<String, String> prices) => Access(
    level: level,
    plan: plan,
    source: source,
    state: state,
    offer: offer,
    until: until,
    billing: billing,
    prices: prices,
  );

  /// A remembered answer is only good until the paid time ends.
  Access at(DateTime now) =>
      until != null && !until!.isAfter(now) ? Access(state: 'EXPIRED', billing: billing, prices: prices) : this;
}

class AccessController extends Notifier<Access> {
  int _asked = 0;

  @override
  Access build() {
    // Pairing, separating and signing in or out can all change the plan. So can the partner, by buying one: the server
    // then moves the pair's revision on, like for any other news.
    final (phase, _, _, _) = ref.watch(molyProvider.select((s) => (s.phase, s.pair?.id, s.pair?.revision, s.offline)));
    if (const [Phase.paired, Phase.unpaired].contains(phase)) {
      unawaited(refresh());
    } else {
      _asked++; // an answer on its way belongs to someone else
      if (phase != Phase.exploring && phase != Phase.loading) _last = null;
    }
    return _here(switch (phase) {
      Phase.exploring || Phase.unpaired || Phase.paired => _last ?? const Access(),
      // Who has no account yet can't be asked about. The button leads to one, and the prices come after that.
      Phase.guest when ref.read(phoneStoreProvider).open => const Access(billing: _real),
      _ => const Access(),
    });
  }

  static const _real = 'REVENUECAT';

  Access? _last;
  Map<String, String> _prices = const {};
  bool _buying = false;

  /// What the server says, as it is on this phone: with the prices of its store, and without a shop if this build has none.
  Access _here(Access access) {
    final here = access.billing != _real
        ? access
        : ref.read(phoneStoreProvider).open
        ? access._selling(_real, _prices)
        : access._selling('OFF', const {});
    return here.at(DateTime.now());
  }

  /// How the phone's store knows this person. Null before they have a character.
  String? get _buyer => switch (ref.read(molyProvider)) {
    MolyState(phase: Phase.exploring || Phase.unpaired || Phase.paired, :final profile) => profile?.id,
    _ => null,
  };

  Future<void> refresh() async {
    final asked = ++_asked;
    final vault = ref.read(vaultProvider);
    if (_last == null) {
      final cached = await vault.cachedAccess;
      if (asked != _asked || !ref.mounted) return;
      if (cached != null) _show(Access.fromJson(cached));
    }
    try {
      final json = await _unsettled() ?? await ref.read(apiProvider).call('GET', '/plan');
      if (asked != _asked || !ref.mounted) return;
      _show(Access.fromJson(json));
      await vault.cacheAccess(json);
    } on ApiFailure catch (failure) {
      // A server without plans has only the free one. Any other trouble passes and must not take a plan away, because
      // then it would be offered for sale again.
      if (asked == _asked && ref.mounted && failure.code == 'NOT_FOUND') _show(const Access());
    }
  }

  /// A purchase that the server may not know of yet, because the connection or Moly was gone, or a parent had to allow it.
  Future<Json?> _unsettled() async {
    final (vault, buyer) = (ref.read(vaultProvider), _buyer);
    final open = await vault.openSale;
    if (open == null || _buying || buyer == null || !ref.mounted || !ref.read(phoneStoreProvider).open) return null;
    await ref.read(phoneStoreProvider).catchUp(buyer);
    if (!ref.mounted) return null;
    try {
      final json = await _receipt(_real, 'open');
      if (open != Sale.waiting.name || json['source'] == 'OWN') await vault.saveOpenSale(null);
      return json;
    } on ApiFailure {
      return null; // the next time
    }
  }

  /// Asks the phone's store what things cost. Nothing happens while nothing is on sale.
  Future<void> loadPrices() async {
    final buyer = _buyer;
    if (state.billing != _real || buyer == null) return;
    final prices = await ref
        .read(phoneStoreProvider)
        .prices(
          buyer,
          plans: {
            for (final offer in Catalog.offers)
              if (offer.period != 'lifetime') offer.id,
          },
          once: {
            for (final offer in Catalog.offers)
              if (offer.period == 'lifetime') offer.id,
          },
        );
    if (!ref.mounted || prices.isEmpty) return;
    _prices = prices;
    if (_last case final last?) state = _here(last);
  }

  /// Lets the phone's store sell it. What it unlocks is for the server to say, which asks RevenueCat.
  Future<Sale> buy(Offer offer) async {
    final (vault, store, buyer) = (ref.read(vaultProvider), ref.read(phoneStoreProvider), _buyer);
    if (buyer == null) return Sale.none;
    if (state.prices.isEmpty) await loadPrices();
    _buying = true;
    await vault.saveOpenSale('asked'); // should Moly be gone before this ends
    final sale = await store.buy(buyer, offer.id).whenComplete(() => _buying = false);
    if (sale == Sale.closed) await vault.saveOpenSale(null);
    if (sale == Sale.waiting) await vault.saveOpenSale(sale.name);
    if (sale != Sale.paid || !ref.mounted) return sale;
    try {
      await verify(_real, offer.id);
      await vault.saveOpenSale(null);
      return sale;
    } on ApiFailure {
      return Sale.waiting; // paid, and the next refresh tells the server
    }
  }

  /// Whether a plan is paid for in the other kind of store, and would go on next to a new one.
  Future<bool> paysElsewhere() async {
    final buyer = _buyer;
    return buyer != null && await ref.read(phoneStoreProvider).paysElsewhere(buyer);
  }

  /// Finds what was bought before, also with another account of Moly.
  Future<void> restore() async {
    final buyer = _buyer;
    if (state.billing != _real || buyer == null) return refresh();
    await ref.read(phoneStoreProvider).restore(buyer);
    if (ref.mounted) await verify(_real, 'restore');
  }

  /// The page of the store where a subscription can be ended.
  Future<String?> manage() async => switch (_buyer) {
    final buyer? => await ref.read(phoneStoreProvider).manage(buyer),
    null => null,
  };

  /// Hands a store receipt to the server. Only its answer unlocks anything.
  Future<void> verify(String store, String receipt) async {
    await _keep(await _receipt(store, receipt));
  }

  Future<Json> _receipt(String store, String receipt) => ref
      .read(apiProvider)
      .call('POST', '/purchases', body: {'store': store, 'receipt': receipt}, key: ApiClient.newKey());

  /// What is true right now, for the moment before somebody pays. Unlike [refresh] it fails when the server can't say.
  Future<Access> check() async {
    await _keep(await ref.read(apiProvider).call('GET', '/plan'));
    return state;
  }

  Future<void> _keep(Json json) async {
    _asked++; // newer than any answer that is still on its way
    _show(Access.fromJson(json));
    await ref.read(vaultProvider).cacheAccess(json);
  }

  void _show(Access access) {
    _last = access;
    state = _here(access);
  }
}

final accessProvider = NotifierProvider<AccessController, Access>(AccessController.new);
