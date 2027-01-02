import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/models.dart';
import '../network/api_client.dart';
import '../platform/widget_bridge.dart';
import '../storage/vault.dart';
import 'hearts.dart';
import 'moly_controller.dart';

/// What watching an ad earns, and when the next one may be watched.
class AdOffer {
  AdOffer.fromJson(Json json)
    : reward = json['reward'] as int,
      pauseMinutes = json['pauseMinutes'] as int,
      perDay = json['perDay'] as int,
      left = json['left'] as int,
      next = DateTime.tryParse(json['next'] as String? ?? '')?.toLocal();

  final int reward;
  final int pauseMinutes;
  final int perDay;

  /// Today.
  final int left;

  /// When the pause after the last one is over.
  final DateTime? next;
}

/// The wallet as the server told it. The app never works out a day or an amount by itself.
class RealHearts extends Hearts {
  RealHearts.fromJson(Json json)
    : balance = json['balance'] as int,
      streak = json['streak'] as int,
      best = json['best'] as int,
      returned = json['returned'] as bool,
      waiting = switch (json['waiting']) {
        final Json waiting => Waiting(waiting['day'] as int, waiting['hearts'] as int),
        _ => null,
      },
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
              collectedAt: DateTime.tryParse(goal['reachedAt'] as String? ?? '')?.toLocal(),
            ),
      ],
      ad = switch (json['ad']) {
        final Json ad => AdOffer.fromJson(ad),
        _ => null,
      },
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
  final Waiting? waiting;
  @override
  final int earnedToday;
  @override
  final int daily;
  @override
  final int weekly;
  @override
  final List<Goal> goals;

  /// Null where there are none, like on a server from before.
  final AdOffer? ad;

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

/// Looks whenever Moly is opened, and keeps the last answer for when there is no connection. Nothing is collected by itself.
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
    final lifecycle = AppLifecycleListener(onResume: _look, onPause: () => _midnight?.cancel());
    ref.onDispose(() {
      lifecycle.dispose();
      _midnight?.cancel();
    });
    // Sharing a moment or sending a hug may have reached something.
    ref.listen(molyProvider.select((state) => state.pair?.revision), (before, _) {
      if (before != null && (state?.toReach ?? 0) > 0) unawaited(refresh());
    });
    // A quiet push can start the app behind a dark screen, where nobody looks.
    WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed ? _look() : unawaited(_remember());
    return _last;
  }

  void _look() {
    // Someone may still be here when the next day begins.
    final now = DateTime.now();
    _midnight?.cancel();
    _midnight = Timer(DateTime(now.year, now.month, now.day + 1, 0, 0, 2).difference(now), _look);
    unawaited(refresh());
  }

  /// The server needs it to tell which day it is here.
  Future<String> get _zone async => await ref.read(widgetBridgeProvider).timeZone ?? 'UTC';

  /// Today's visit. The server counts it once, whatever is sent how often.
  Future<int> collectDay() => _change('/hearts/check-in', (zone) => {'zone': zone});

  Future<int> collect(Achievement achievement) => _change('/hearts/collect', (_) => {'achievement': achievement.name});

  /// Sends something that changes the wallet, and says by how much it did.
  Future<int> _change(String path, Json Function(String zone) body) async {
    final before = state?.balance ?? 0;
    final zone = await _zone;
    final Json json;
    try {
      json = await ref.read(apiProvider).call('POST', path, query: {'zone': zone}, body: body(zone));
    } on ApiFailure catch (failure) {
      // What is on screen was wrong, so what is true comes before the message.
      if (const ['PRICE_CHANGED', 'TOO_FEW_HEARTS', 'NOT_REACHED', 'NOT_FOUND'].contains(failure.code) && ref.mounted) {
        await refresh();
      }
      // For this app "not found" is about an invitation.
      if (failure.code == 'NOT_FOUND') throw const ApiFailure('HEARTS_OFF');
      rethrow;
    }
    _asked++; // newer than any answer that is still on its way
    final now = RealHearts.fromJson(json);
    if (!ref.mounted) return 0;
    state = _last = now;
    await ref.read(vaultProvider).cacheHearts(json);
    return now.balance - before;
  }

  /// Safe to repeat after a lost answer: the server never takes a price twice.
  Future<void> unlock(ShopItem item) {
    final price = state?.price(item);
    return _change('/hearts/unlock', (_) => {'item': item.name, 'price': price});
  }

  /// Before an ad is shown. The answer goes to Google with it, and says nothing about the person.
  Future<String> announceAd() async {
    try {
      return (await ref.read(apiProvider).call('POST', '/hearts/ads'))['id'] as String;
    } on ApiFailure catch (failure) {
      if (failure.code == 'AD_TOO_SOON' && ref.mounted) await refresh(); // watched on another phone
      if (failure.code == 'NOT_FOUND') throw const ApiFailure('HEARTS_OFF');
      rethrow;
    }
  }

  /// Waits for the pause that follows a watched ad. Google usually says within seconds that it was watched, or even while
  /// it is still open. So [before] is how things stood before it began.
  Future<bool> adArrives(DateTime? before) async {
    bool arrived() => state?.ad?.next != null && state!.ad!.next != before;
    for (final seconds in const [1, 1, 2, 2, 3, 4, 6, 8]) {
      if (arrived()) return true;
      await Future<void>.delayed(Duration(seconds: seconds));
      if (!ref.mounted) return false;
      await refresh();
      if (!ref.mounted) return false;
    }
    return arrived();
  }

  Future<void> refresh() =>
      _ask(() async => ref.read(apiProvider).call('GET', '/hearts', query: {'zone': await _zone}));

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
      'AD' => Reason.ad,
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
