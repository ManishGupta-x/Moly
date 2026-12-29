import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../catalog.g.dart';
import '../model/models.dart';
import '../network/api_client.dart';
import '../storage/vault.dart';
import 'moly_controller.dart';

/// Which plan this couple has, as the server checked it. The app never unlocks anything by itself.
@immutable
class Access {
  const Access({
    this.level = PlanLevel.fond,
    this.plan = 'fond',
    this.source = 'NONE',
    this.state = 'NONE',
    this.offer,
    this.until,
    this.billing = 'OFF',
    this.prices = const {},
  });

  Access.fromJson(Json json)
    : level = PlanLevel.values.asNameMap()[json['level']] ?? PlanLevel.fond,
      plan = json['plan'] as String? ?? 'fond',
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

  /// OFF until the owner of Moly switches buying on. SANDBOX on test servers.
  final String billing;

  /// Offer → price as the shop words it. Empty while nothing is on sale.
  final Map<String, String> prices;

  bool get canBuy => billing != 'OFF';

  /// A remembered answer is only good until the paid time ends.
  Access at(DateTime now) =>
      until != null && !until!.isAfter(now) ? Access(state: 'EXPIRED', billing: billing, prices: prices) : this;
}

class AccessController extends Notifier<Access> {
  int _asked = 0;

  @override
  Access build() {
    // Pairing, separating and signing in or out can all change the plan.
    final (phase, _, _) = ref.watch(molyProvider.select((s) => (s.phase, s.pair?.id, s.offline)));
    if (const [Phase.paired, Phase.unpaired].contains(phase)) {
      unawaited(refresh());
    } else {
      _asked++; // an answer on its way belongs to someone else
      if (phase != Phase.exploring && phase != Phase.loading) _last = null;
    }
    return phase == Phase.exploring || phase == Phase.unpaired || phase == Phase.paired
        ? (_last ?? const Access()).at(DateTime.now())
        : const Access();
  }

  Access? _last;

  Future<void> refresh() async {
    final asked = ++_asked;
    final vault = ref.read(vaultProvider);
    if (_last == null) {
      final cached = await vault.cachedAccess;
      if (asked != _asked || !ref.mounted) return;
      if (cached != null) _show(Access.fromJson(cached));
    }
    try {
      final json = await ref.read(apiProvider).call('GET', '/plan');
      if (asked != _asked || !ref.mounted) return;
      _show(Access.fromJson(json));
      await vault.cacheAccess(json);
    } on ApiFailure catch (failure) {
      if (asked != _asked || !ref.mounted || failure.code == ApiFailure.offline) return;
      _show(const Access()); // a server without plans has only the free one
    }
  }

  /// Hands a store receipt to the server. Only its answer unlocks anything.
  Future<void> verify(String store, String receipt) async {
    final json = await ref
        .read(apiProvider)
        .call('POST', '/purchases', body: {'store': store, 'receipt': receipt}, key: ApiClient.newKey());
    _asked++;
    _show(Access.fromJson(json));
    await ref.read(vaultProvider).cacheAccess(json);
  }

  void _show(Access access) {
    _last = access;
    state = access.at(DateTime.now());
  }
}

final accessProvider = NotifierProvider<AccessController, Access>(AccessController.new);
