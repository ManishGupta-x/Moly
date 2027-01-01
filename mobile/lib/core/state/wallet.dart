import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/models.dart';
import '../network/api_client.dart';
import '../platform/widget_bridge.dart';
import '../storage/vault.dart';
import 'hearts.dart';
import 'moly_controller.dart';

/// The wallet as the server told it. The app never works out a day or an amount by itself.
class RealHearts extends Hearts {
  RealHearts.fromJson(Json json)
    : balance = json['balance'] as int,
      streak = json['streak'] as int,
      best = json['best'] as int,
      returned = json['returned'] as bool,
      earnedToday = json['earnedToday'] as int,
      daily = json['daily'] as int,
      weekly = json['weekly'] as int,
      goals = [
        for (final goal in (json['achievements'] as List<dynamic>).cast<Json>())
          // A newer server may have some that this app has no words for.
          if (Achievement.values.asNameMap()[goal['id']] case final achievement?)
            Goal(
              achievement,
              goal: goal['goal'] as int,
              reward: goal['reward'] as int,
              progress: goal['progress'] as int,
              reachedAt: DateTime.tryParse(goal['reachedAt'] as String? ?? '')?.toLocal(),
            ),
      ],
      _avatars = {
        for (final avatar in (json['avatars'] as List<dynamic>? ?? const []).cast<Json>())
          ?ShopItem.values.asNameMap()[avatar['id']]: (avatar['price'] as int, avatar['owned'] as bool),
      };

  @override
  final int balance;
  @override
  final int streak;
  @override
  final int best;
  @override
  final bool returned;
  @override
  final int earnedToday;
  @override
  final int daily;
  @override
  final int weekly;
  @override
  final List<Goal> goals;

  /// What the server has to unlock: what it costs, and whether it is this person's own already.
  final Map<ShopItem, (int, bool)> _avatars;

  @override
  late final Set<ShopItem> owned = {
    for (final MapEntry(key: item, value: (_, owned)) in _avatars.entries)
      if (owned) item,
  };

  @override
  int? price(ShopItem item) => _avatars[item]?.$1;
}

/// Comes by once whenever Moly is opened, and keeps the last answer for when there is no connection.
class WalletController extends Notifier<RealHearts?> {
  int _asked = 0;
  RealHearts? _last;
  Timer? _midnight;

  @override
  RealHearts? build() {
    final phase = ref.watch(molyProvider.select((state) => state.phase));
    if (ref.watch(heartsModeProvider) != HeartsMode.server || !walletPhases.contains(phase)) {
      _asked++; // an answer on its way belongs to someone else
      if (phase != Phase.loading) _last = null;
      return null;
    }
    final lifecycle = AppLifecycleListener(onResume: _visit, onPause: () => _midnight?.cancel());
    ref.onDispose(() {
      lifecycle.dispose();
      _midnight?.cancel();
    });
    // Sharing a moment or sending a hug may have reached something.
    ref.listen(molyProvider.select((state) => state.pair?.revision), (before, _) {
      if (before != null && (state?.toReach ?? 0) > 0) unawaited(refresh());
    });
    // A quiet push can start the app behind a dark screen. That is no visit.
    WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed ? _visit() : unawaited(_remember());
    return _last;
  }

  void _visit() {
    // Someone may still be here when the next day begins.
    final now = DateTime.now();
    _midnight?.cancel();
    _midnight = Timer(DateTime(now.year, now.month, now.day + 1, 0, 0, 2).difference(now), _visit);
    unawaited(
      _ask(() async {
        final zone = await ref.read(widgetBridgeProvider).timeZone;
        return ref.read(apiProvider).call('POST', '/hearts/check-in', body: {'zone': zone ?? 'UTC'});
      }),
    );
  }

  /// Safe to repeat after a lost answer: the server never takes a price twice.
  Future<void> unlock(ShopItem item) async {
    try {
      final json = await ref
          .read(apiProvider)
          .call('POST', '/hearts/unlock', body: {'item': item.name, 'price': state?.price(item)});
      _asked++; // newer than any answer that is still on its way
      if (!ref.mounted) return;
      state = _last = RealHearts.fromJson(json);
      await ref.read(vaultProvider).cacheHearts(json);
    } on ApiFailure catch (failure) {
      // What is on screen was wrong, so what is true comes before the message.
      if (const ['PRICE_CHANGED', 'TOO_FEW_HEARTS'].contains(failure.code) && ref.mounted) await refresh();
      rethrow;
    }
  }

  Future<void> refresh() => _ask(() => ref.read(apiProvider).call('GET', '/hearts'));

  Future<void> _ask(Future<Json> Function() question) async {
    final asked = ++_asked;
    await _remember();
    if (!ref.mounted) return;
    try {
      final json = await question();
      if (asked != _asked || !ref.mounted) return;
      state = _last = RealHearts.fromJson(json);
      await ref.read(vaultProvider).cacheHearts(json);
    } on ApiFailure catch (failure) {
      // A server without Hearts has none to show. Any other trouble passes, and what was last known stays.
      if (asked != _asked || !ref.mounted || failure.code != 'NOT_FOUND') return;
      state = _last = null;
      await ref.read(vaultProvider).cacheHearts(null);
    }
  }

  Future<void> _remember() async {
    if (_last != null) return;
    final asked = _asked;
    final kept = await ref.read(vaultProvider).cachedHearts;
    if (kept != null && _last == null && asked == _asked && ref.mounted) state = _last = RealHearts.fromJson(kept);
  }
}

final walletProvider = NotifierProvider<WalletController, RealHearts?>(WalletController.new);

/// Every plus and minus, the newest first, page by page.
@immutable
class HeartsHistory {
  const HeartsHistory(this.entries, this.next);

  final List<HeartEntry> entries;

  /// Where the page after this one begins. Null when everything is there.
  final int? next;
}

class HistoryController extends AsyncNotifier<HeartsHistory> {
  @override
  Future<HeartsHistory> build() {
    ref.watch(walletProvider.select((hearts) => hearts?.balance)); // something new stands at the top
    return _page(null);
  }

  Future<HeartsHistory> _page(int? before) async {
    final json = await ref
        .read(apiProvider)
        .call('GET', '/hearts/history', query: before == null ? null : {'before': '$before'});
    return HeartsHistory([
      for (final entry in (json['entries'] as List<dynamic>).cast<Json>()) _entry(entry),
    ], json['next'] as int?);
  }

  /// The ones before. Fails like any other request, and can be tried again.
  Future<void> more() async {
    final now = state.value;
    if (now?.next == null) return;
    final older = await _page(now!.next);
    // Something may have been earned meanwhile. Then the list has begun anew.
    if (ref.mounted && identical(state.value, now)) {
      state = AsyncData(HeartsHistory([...now.entries, ...older.entries], older.next));
    }
  }

  static HeartEntry _entry(Json json) => HeartEntry(
    json['amount'] as int,
    switch (json['reason']) {
      'VISIT' => Reason.visit,
      'WEEK' => Reason.week,
      'ACHIEVEMENT' => Reason.achievement,
      'UNLOCK' => Reason.unlock,
      _ => Reason.other,
    },
    DateTime.parse(json['at'] as String).toLocal(),
    switch (json['reason']) {
      'UNLOCK' => ShopItem.values.asNameMap()[json['about']],
      _ => Achievement.values.asNameMap()[json['about']],
    },
  );
}

final historyProvider = AsyncNotifierProvider.autoDispose<HistoryController, HeartsHistory>(
  HistoryController.new,
  retry: (_, _) => null, // the page has a button for it
);
