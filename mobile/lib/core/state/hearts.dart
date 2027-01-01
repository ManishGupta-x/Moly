import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hearts are off unless a build asks for them: `--dart-define=MOLY_HEARTS=true`. Everything in this file is made up and
/// gone when the app closes. No server knows about it, no ad plays and nobody pays. See D51.
final heartsOnProvider = Provider((_) => const bool.fromEnvironment('MOLY_HEARTS'));

enum ItemKind { avatar, extra }

/// Something to unlock. The pictures are named like the items.
enum ShopItem {
  bunny(ItemKind.avatar, 200, 0xFFFFD3DF, hood: true),
  moon(ItemKind.avatar, 250, 0xFFDDD3FF, hood: true),
  cocoa(ItemKind.avatar, 150, 0xFFFFDDBE, hood: true),
  tulip(ItemKind.avatar, 180, 0xFFCDEFD8),
  bow(ItemKind.extra, 50, 0xFFFFD9E3),
  earmuffs(ItemKind.extra, 80, 0xFFE0D8FF);

  const ShopItem(this.kind, this.price, this.ground, {this.hood = false});

  final ItemKind kind;
  final int price;

  /// Behind its picture.
  final int ground;

  /// Its head is covered, so that nothing else can be worn on it.
  final bool hood;

  String get picture => 'assets/hearts/$name.webp';

  static List<ShopItem> of(ItemKind kind) => [
    for (final item in values)
      if (item.kind == kind) item,
  ];
}

enum Achievement {
  hello(1, 10),
  hugs(3, 15),
  week(7, 20),
  nights(5, 15),
  close(30, 40);

  const Achievement(this.goal, this.reward);

  final int goal;
  final int reward;
}

/// Hearts for money. The prices are samples. Real ones only ever come from a store.
enum HeartPack {
  trio(100, r'$0.99'),
  pouch(350, r'$2.99'),
  chest(700, r'$4.99');

  const HeartPack(this.hearts, this.price);

  final int hearts;
  final String price;
}

enum Reason { visit, week, achievement, ad, pack, unlock, refund, sample }

/// One line of the history. [about] is what it was for, where there is more than one.
@immutable
class HeartEntry {
  const HeartEntry(this.amount, this.reason, this.at, [this.about]);

  final int amount;
  final Reason reason;
  final DateTime at;
  final Enum? about;
}

enum AdState { ready, waiting, dayFull, none, verifying }

@immutable
class Hearts {
  const Hearts({
    required this.now,
    required this.lastVisit,
    this.streak = 0,
    this.best = 0,
    this.returned = false,
    this.entries = const [],
    this.owned = const {},
    this.worn = const {},
    this.counts = const {},
    this.adsToday = 0,
    this.nextAd,
    this.verifying = false,
    this.noAds = false,
    this.slowPayments = false,
    this.pending,
  });

  static const daily = 10, weekly = 30, perAd = 5, mostAds = 3;
  static const adPause = Duration(minutes: 30);

  /// How far this made-up clock is ahead of the real one.
  final Duration now;
  final DateTime lastVisit;
  final int streak;
  final int best;

  /// The streak began again with this visit.
  final bool returned;

  /// The newest first.
  final List<HeartEntry> entries;
  final Set<ShopItem> owned;

  /// At most one of each kind.
  final Map<ItemKind, ShopItem> worn;
  final Map<Achievement, int> counts;
  final int adsToday;
  final DateTime? nextAd;
  final bool verifying;
  final bool noAds;
  final bool slowPayments;

  /// Waits for a payment. Nothing is booked before.
  final HeartPack? pending;

  DateTime get today => DateTime.now().add(now);

  int get balance => entries.fold(0, (sum, entry) => sum + entry.amount);

  /// What today's visit earned, its bonus included.
  int get earnedToday => entries
      .where((e) => const [Reason.visit, Reason.week].contains(e.reason) && _sameDay(e.at, lastVisit))
      .fold(0, (sum, entry) => sum + entry.amount);

  /// 1 to 7. The next seven days begin again at 1, the streak itself goes on.
  int get dayOfWeek => streak == 0 ? 0 : (streak - 1) % 7 + 1;

  int progress(Achievement achievement) =>
      min(achievement.goal, achievement == Achievement.week ? best : counts[achievement] ?? 0);

  HeartEntry? reached(Achievement achievement) =>
      entries.where((e) => e.reason == Reason.achievement && e.about == achievement).firstOrNull;

  int get reachedCount => Achievement.values.where((a) => reached(a) != null).length;

  int missing(ShopItem item) => max(0, item.price - balance);

  AdState get ad => verifying
      ? AdState.verifying
      : adsToday >= mostAds
      ? AdState.dayFull
      : nextAd != null && nextAd!.isAfter(today)
      ? AdState.waiting
      : noAds
      ? AdState.none
      : AdState.ready;

  Hearts copyWith({
    Duration? now,
    DateTime? lastVisit,
    int? streak,
    int? best,
    bool? returned,
    List<HeartEntry>? entries,
    Set<ShopItem>? owned,
    Map<ItemKind, ShopItem>? worn,
    Map<Achievement, int>? counts,
    int? adsToday,
    DateTime? Function()? nextAd,
    bool? verifying,
    bool? noAds,
    bool? slowPayments,
    HeartPack? Function()? pending,
  }) => Hearts(
    now: now ?? this.now,
    lastVisit: lastVisit ?? this.lastVisit,
    streak: streak ?? this.streak,
    best: best ?? this.best,
    returned: returned ?? this.returned,
    entries: entries ?? this.entries,
    owned: owned ?? this.owned,
    worn: worn ?? this.worn,
    counts: counts ?? this.counts,
    adsToday: adsToday ?? this.adsToday,
    nextAd: nextAd == null ? this.nextAd : nextAd(),
    verifying: verifying ?? this.verifying,
    noAds: noAds ?? this.noAds,
    slowPayments: slowPayments ?? this.slowPayments,
    pending: pending == null ? this.pending : pending(),
  );

  Hearts _book(int amount, Reason reason, [Enum? about]) =>
      copyWith(entries: [HeartEntry(amount, reason, today, about), ...entries]);

  /// The first visit of a day. Any other one changes nothing.
  Hearts visited() {
    final gone = _dayNumber(today) - _dayNumber(lastVisit);
    if (gone <= 0) return this;
    final going = gone == 1 ? streak + 1 : 1;
    var next = copyWith(
      lastVisit: today,
      streak: going,
      best: max(best, going),
      returned: gone > 1,
      adsToday: 0,
      nextAd: () => null,
    )._book(daily, Reason.visit);
    if (going % 7 == 0) next = next._book(weekly, Reason.week);
    return next._rewarded();
  }

  Hearts _rewarded() {
    var next = this;
    for (final achievement in Achievement.values) {
      if (next.reached(achievement) == null && next.progress(achievement) == achievement.goal) {
        next = next._book(achievement.reward, Reason.achievement, achievement);
      }
    }
    return next;
  }
}

int _dayNumber(DateTime time) => DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch ~/ 86400000;
bool _sameDay(DateTime a, DateTime b) => _dayNumber(a) == _dayNumber(b);

/// The sample wallet: the fifth day in a row, with 250 Hearts, as in the design.
Hearts sampleHearts() {
  final now = DateTime.now();
  // Never before midnight, or it would count as another day.
  final early = DateTime(now.year, now.month, now.day, 0, 1);
  DateTime ago(int days) => DateTime(now.year, now.month, now.day - days, 9, 12);
  return Hearts(
    now: Duration.zero,
    lastVisit: early,
    streak: 5,
    best: 5,
    counts: const {Achievement.hello: 1, Achievement.hugs: 3, Achievement.nights: 3, Achievement.close: 12},
    entries: [
      HeartEntry(Hearts.daily, Reason.visit, early),
      HeartEntry(Hearts.daily, Reason.visit, ago(1)),
      HeartEntry(Achievement.hugs.reward, Reason.achievement, ago(2), Achievement.hugs),
      HeartEntry(Hearts.daily, Reason.visit, ago(2)),
      HeartEntry(Hearts.daily, Reason.visit, ago(3)),
      HeartEntry(Achievement.hello.reward, Reason.achievement, ago(4), Achievement.hello),
      HeartEntry(Hearts.daily, Reason.visit, ago(4)),
      HeartEntry(175, Reason.sample, ago(4)),
    ],
  );
}

class HeartsController extends Notifier<Hearts> {
  @override
  Hearts build() => sampleHearts();

  /// Takes the price once, whatever is tapped how often. False when it isn't possible.
  bool unlock(ShopItem item) {
    if (state.owned.contains(item) || state.missing(item) > 0) return false;
    state = state._book(-item.price, Reason.unlock, item).copyWith(owned: {...state.owned, item});
    return true;
  }

  /// Puts it on. A hood takes off what was worn on the head.
  void wear(ShopItem item) {
    if (!state.owned.contains(item)) return;
    state = state.copyWith(worn: {if (!item.hood) ...state.worn, item.kind: item});
  }

  void takeOff(ItemKind kind) => state = state.copyWith(worn: {...state.worn}..remove(kind));

  /// An ad was watched to its end. What it earns is booked a moment later, as it will be once AdMob has to confirm it.
  Future<void> watched({Duration confirms = const Duration(milliseconds: 1600)}) async {
    if (state.ad != AdState.ready) return;
    state = state.copyWith(verifying: true);
    await Future<void>.delayed(confirms);
    if (!ref.mounted || !state.verifying) return;
    state = state
        ._book(Hearts.perAd, Reason.ad)
        .copyWith(verifying: false, adsToday: state.adsToday + 1, nextAd: () => state.today.add(Hearts.adPause));
  }

  void buy(HeartPack pack) {
    if (state.pending != null) return;
    state = state.slowPayments ? state.copyWith(pending: () => pack) : state._book(pack.hearts, Reason.pack, pack);
  }

  // What can't be waited for. Only for looking at every page: these go away together with the sample.

  void visitAgainIn(int days) => state = state.copyWith(now: state.now + Duration(days: days)).visited();

  void skipPause() => state = state.copyWith(nextAd: () => null, adsToday: 0);

  void runOutOfAds() => state = state.copyWith(noAds: !state.noAds);

  void slowDownPayments() => state = state.copyWith(slowPayments: !state.slowPayments);

  /// The payment that was waited for arrives.
  void settle() {
    final pack = state.pending;
    if (pack == null) return;
    state = state._book(pack.hearts, Reason.pack, pack).copyWith(pending: () => null);
  }

  /// The store gives the money for the last pack back. What was unlocked stays, even if that leaves less than nothing.
  void refund() {
    final packs = state.entries.where((e) => e.reason == Reason.pack).length;
    final back = state.entries.where((e) => e.reason == Reason.refund).length;
    final pack = state.entries.where((e) => e.reason == Reason.pack).elementAtOrNull(back);
    if (pack == null || back >= packs) return;
    state = state._book(-pack.amount, Reason.refund, pack.about);
  }

  void spendAll() => state = state._book(-max(0, state.balance - 20), Reason.sample);

  void startOver() => state = sampleHearts();
}

final heartsProvider = NotifierProvider<HeartsController, Hearts>(HeartsController.new);
