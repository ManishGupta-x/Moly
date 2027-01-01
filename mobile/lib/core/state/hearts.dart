import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'moly_controller.dart';
import 'wallet.dart';

/// Where the Hearts come from. A build decides it: `--dart-define=MOLY_HEARTS=server`, or `sample`. See D51 and D52.
enum HeartsMode {
  /// Nothing of them can be seen.
  off,

  /// Made up, and gone when the app closes. Also shows what doesn't exist yet: unlocking, ads and packs.
  sample,

  /// The real wallet, as far as the server has switched it on.
  server,
}

final heartsModeProvider = Provider(
  (_) => HeartsMode.values.asNameMap()[const String.fromEnvironment('MOLY_HEARTS')] ?? HeartsMode.off,
);

final heartsOnProvider = Provider((ref) => ref.watch(heartsModeProvider) != HeartsMode.off);

/// Whoever has an account has a wallet, also without a partner.
const walletPhases = {Phase.unpaired, Phase.exploring, Phase.paired};

/// What someone has and has reached. Null without an account, while the server hasn't said anything, and when it has no
/// Hearts.
final heartsProvider = Provider<Hearts?>((ref) {
  if (!walletPhases.contains(ref.watch(molyProvider.select((state) => state.phase)))) return null;
  return switch (ref.watch(heartsModeProvider)) {
    HeartsMode.off => null,
    HeartsMode.sample => ref.watch(sampleHeartsProvider),
    HeartsMode.server => ref.watch(walletProvider),
  };
});

enum ItemKind { avatar, extra }

/// Something to unlock. The pictures are named like the items.
enum ShopItem {
  bunny(ItemKind.avatar, 200, 0xFFFFD3DF, hood: true, drawn: true),
  moon(ItemKind.avatar, 250, 0xFFDDD3FF, hood: true),
  cocoa(ItemKind.avatar, 150, 0xFFFFDDBE, hood: true, drawn: true),
  tulip(ItemKind.avatar, 180, 0xFFCDEFD8),
  bow(ItemKind.extra, 50, 0xFFFFD9E3),
  earmuffs(ItemKind.extra, 80, 0xFFE0D8FF);

  const ShopItem(this.kind, this.price, this.ground, {this.hood = false, this.drawn = false});

  final ItemKind kind;

  /// In the sample, and for someone without a wallet. What it really costs is up to the server.
  final int price;

  /// Behind its picture.
  final int ground;

  /// Its head is covered, so that nothing else can be worn on it.
  final bool hood;

  /// Drawn in every pose, so that it can really be worn. The others only have a picture for the shop.
  final bool drawn;

  String get picture => drawn ? 'assets/characters/$name/neutral.webp' : 'assets/hearts/$name.webp';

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

enum Reason { visit, week, achievement, ad, pack, unlock, refund, sample, other }

/// What someone wears right now. Only the sample keeps that by itself: a real avatar is a part of how somebody looks.
final wornProvider = Provider<Set<ShopItem>>((ref) {
  if (ref.watch(heartsModeProvider) == HeartsMode.sample) {
    return ref.watch(sampleHeartsProvider.select((hearts) => hearts.worn)).values.toSet();
  }
  final avatar = ref.watch(molyProvider.select((state) => (state.pair?.me.look ?? state.profile?.look)?.avatar));
  return {?ShopItem.values.asNameMap()[avatar]};
});

/// What to ask for an item, or null while it can't be had. Whoever has no wallet yet may still see what things cost.
final priceProvider = Provider.family<int?, ShopItem>((ref, item) {
  if (ref.watch(heartsModeProvider) == HeartsMode.sample) return item.price;
  // Never something that this version of the app can't put on anybody.
  if (!item.drawn) return null;
  final hearts = ref.watch(heartsProvider);
  return hearts == null ? item.price : hearts.price(item);
});

/// Collecting by hand. Each says how many Hearts it brought, and fails like any other request to the server.
class Collector {
  const Collector(this._ref);

  final Ref _ref;

  bool get _sample => _ref.read(heartsModeProvider) == HeartsMode.sample;

  /// What today's visit is worth. Nothing when it was collected already, on another phone for example.
  Future<int> day() async =>
      _sample ? _ref.read(sampleHeartsProvider.notifier).collectDay() : _ref.read(walletProvider.notifier).collectDay();

  Future<int> goal(Achievement achievement) async => _sample
      ? _ref.read(sampleHeartsProvider.notifier).collect(achievement)
      : _ref.read(walletProvider.notifier).collect(achievement);
}

final collectorProvider = Provider(Collector.new);

/// Unlocking and wearing. Each of them fails like any other request to the server.
class Wardrobe {
  const Wardrobe(this._ref);

  final Ref _ref;

  bool get _sample => _ref.read(heartsModeProvider) == HeartsMode.sample;

  Future<void> unlock(ShopItem item) async {
    if (!_sample) return _ref.read(walletProvider.notifier).unlock(item);
    _ref.read(sampleHeartsProvider.notifier).unlock(item);
  }

  Future<void> wear(ShopItem item) async {
    if (!_sample) return _ref.read(molyProvider.notifier).dress(item.name);
    _ref.read(sampleHeartsProvider.notifier).wear(item);
  }

  Future<void> takeOff(ItemKind kind) async {
    if (!_sample) return _ref.read(molyProvider.notifier).dress(null);
    _ref.read(sampleHeartsProvider.notifier).takeOff(kind);
  }
}

final wardrobeProvider = Provider(Wardrobe.new);

/// One line of the history. [about] is what it was for, where there is more than one.
@immutable
class HeartEntry {
  const HeartEntry(this.amount, this.reason, this.at, [this.about]);

  final int amount;
  final Reason reason;
  final DateTime at;
  final Enum? about;
}

/// The visit of today, as long as nobody has collected it.
@immutable
class Waiting {
  const Waiting(this.day, this.hearts);

  /// The day in a row that it makes.
  final int day;

  /// What it brings, its bonus included.
  final int hearts;
}

/// One achievement, and how far someone is.
@immutable
class Goal {
  const Goal(this.achievement, {required this.goal, required this.reward, required this.progress, this.collectedAt});

  final Achievement achievement;
  final int goal;
  final int reward;
  final int progress;

  /// Null while it hasn't been.
  final DateTime? collectedAt;

  bool get collected => collectedAt != null;

  /// Reached, and its Hearts wait.
  bool get ready => !collected && progress >= goal;
}

/// What the pages show, whoever keeps it.
@immutable
abstract class Hearts {
  const Hearts();

  int get balance;

  /// Days in a row, as far as they are collected. None once a day was missed.
  int get streak;
  int get best;

  /// Null once today is collected.
  Waiting? get waiting;

  /// The streak began again with this visit.
  bool get returned;

  /// What today's visit brought, its bonus included.
  int get earnedToday;

  /// What a visit is worth, and every seventh one in a row on top.
  int get daily;
  int get weekly;
  List<Goal> get goals;

  Set<ShopItem> get owned;

  /// Null while it can't be unlocked.
  int? price(ShopItem item);

  /// The day in a row that today is, collected or not.
  int get today => waiting?.day ?? streak;

  /// 1 to 7. The next seven days begin again at 1, the streak itself goes on.
  int get dayOfWeek => today == 0 ? 0 : (today - 1) % 7 + 1;

  int get collectedCount => goals.where((goal) => goal.collected).length;

  /// How many things can be collected right now.
  int get readyCount => goals.where((goal) => goal.ready).length + (waiting == null ? 0 : 1);

  /// What the achievements still hold.
  int get toReach => goals.where((goal) => !goal.collected).fold(0, (sum, goal) => sum + goal.reward);

  int missing(ShopItem item) => max(0, (price(item) ?? item.price) - balance);
}

enum AdState { ready, waiting, dayFull, none, verifying }

@immutable
class SampleHearts extends Hearts {
  const SampleHearts({
    required this.now,
    required this.lastVisit,
    this.run = 0,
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

  static const perVisit = 10, perWeek = 30, perAd = 5, mostAds = 3;
  static const adPause = Duration(minutes: 30);

  /// How far this made-up clock is ahead of the real one.
  final Duration now;

  /// When the last day was collected, and how many there were in a row by then.
  final DateTime lastVisit;
  final int run;
  @override
  final int best;
  @override
  final bool returned;

  /// The newest first.
  final List<HeartEntry> entries;
  @override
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

  DateTime get clock => DateTime.now().add(now);

  @override
  Waiting? get waiting {
    final gone = _dayNumber(clock) - _dayNumber(lastVisit);
    if (gone <= 0) return null;
    final day = gone == 1 ? run + 1 : 1;
    return Waiting(day, perVisit + (day % 7 == 0 ? perWeek : 0));
  }

  @override
  int get streak => waiting?.day == 1 ? 0 : run;

  @override
  int price(ShopItem item) => item.price;

  @override
  int get daily => perVisit;
  @override
  int get weekly => perWeek;

  @override
  int get balance => entries.fold(0, (sum, entry) => sum + entry.amount);

  @override
  int get earnedToday => entries
      .where((e) => const [Reason.visit, Reason.week].contains(e.reason) && _dayNumber(e.at) == _dayNumber(clock))
      .fold(0, (sum, entry) => sum + entry.amount);

  @override
  List<Goal> get goals => [
    for (final achievement in Achievement.values)
      Goal(
        achievement,
        goal: achievement.goal,
        reward: achievement.reward,
        progress: min(achievement.goal, achievement == Achievement.week ? best : counts[achievement] ?? 0),
        collectedAt: entries.where((e) => e.reason == Reason.achievement && e.about == achievement).firstOrNull?.at,
      ),
  ];

  AdState get ad => verifying
      ? AdState.verifying
      : adsToday >= mostAds
      ? AdState.dayFull
      : nextAd != null && nextAd!.isAfter(clock)
      ? AdState.waiting
      : noAds
      ? AdState.none
      : AdState.ready;

  SampleHearts copyWith({
    Duration? now,
    DateTime? lastVisit,
    int? run,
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
  }) => SampleHearts(
    now: now ?? this.now,
    lastVisit: lastVisit ?? this.lastVisit,
    run: run ?? this.run,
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

  SampleHearts _book(int amount, Reason reason, [Enum? about]) =>
      copyWith(entries: [HeartEntry(amount, reason, clock, about), ...entries]);

  /// Once a day. Any other time it changes nothing.
  SampleHearts collectedDay() {
    final waiting = this.waiting;
    if (waiting == null) return this;
    final next = copyWith(
      lastVisit: clock,
      run: waiting.day,
      best: max(best, waiting.day),
      returned: waiting.day == 1 && best > 0,
    )._book(perVisit, Reason.visit);
    return waiting.hearts > perVisit ? next._book(perWeek, Reason.week) : next;
  }

  SampleHearts collectedGoal(Achievement achievement) {
    final goal = goals.singleWhere((goal) => goal.achievement == achievement);
    return goal.ready ? _book(goal.reward, Reason.achievement, achievement) : this;
  }
}

int _dayNumber(DateTime time) => DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch ~/ 86400000;

/// The sample wallet: the fifth day in a row waits, and brings 250 Hearts, as in the design.
SampleHearts sampleHearts() {
  final now = DateTime.now();
  DateTime ago(int days) => DateTime(now.year, now.month, now.day - days, 9, 12);
  return SampleHearts(
    now: Duration.zero,
    lastVisit: ago(1),
    run: 4,
    best: 4,
    counts: const {Achievement.hello: 1, Achievement.hugs: 3, Achievement.nights: 3, Achievement.close: 12},
    entries: [
      HeartEntry(SampleHearts.perVisit, Reason.visit, ago(1)),
      HeartEntry(Achievement.hugs.reward, Reason.achievement, ago(2), Achievement.hugs),
      HeartEntry(SampleHearts.perVisit, Reason.visit, ago(2)),
      HeartEntry(SampleHearts.perVisit, Reason.visit, ago(3)),
      HeartEntry(Achievement.hello.reward, Reason.achievement, ago(4), Achievement.hello),
      HeartEntry(SampleHearts.perVisit, Reason.visit, ago(4)),
      HeartEntry(175, Reason.sample, ago(4)),
    ],
  );
}

class SampleHeartsController extends Notifier<SampleHearts> {
  @override
  SampleHearts build() => sampleHearts();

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
        ._book(SampleHearts.perAd, Reason.ad)
        .copyWith(verifying: false, adsToday: state.adsToday + 1, nextAd: () => state.clock.add(SampleHearts.adPause));
  }

  void buy(HeartPack pack) {
    if (state.pending != null) return;
    state = state.slowPayments ? state.copyWith(pending: () => pack) : state._book(pack.hearts, Reason.pack, pack);
  }

  int collectDay() => _collected(state.collectedDay());

  int collect(Achievement achievement) => _collected(state.collectedGoal(achievement));

  int _collected(SampleHearts next) {
    final before = state.balance;
    state = next;
    return next.balance - before;
  }

  // What can't be waited for. Only for looking at every page: these go away together with the sample.

  void comeBackIn(int days) => state = state.copyWith(
    now: state.now + Duration(days: days),
    adsToday: 0,
    nextAd: () => null,
  );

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

final sampleHeartsProvider = NotifierProvider<SampleHeartsController, SampleHearts>(SampleHeartsController.new);
