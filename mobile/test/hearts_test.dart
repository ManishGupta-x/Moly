import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moly/core/state/hearts.dart';

/// The rules of the made-up wallet. The server has the same ones, see HeartsTest.java.
void main() {
  (SampleHeartsController, SampleHearts Function()) wallet() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return (container.read(sampleHeartsProvider.notifier), () => container.read(sampleHeartsProvider));
  }

  test('Hearts are off unless a build asks for them', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(heartsModeProvider), HeartsMode.off);
    expect(container.read(heartsOnProvider), isFalse);
  });

  test('the fifth day waits in the sample, and nothing is booked until it is collected', () {
    final (hearts, now) = wallet();
    expect((now().balance, now().streak, now().today, now().dayOfWeek, now().earnedToday), (240, 4, 5, 5, 0));
    expect((now().waiting!.day, now().waiting!.hearts, now().readyCount), (5, 10, 1));
    expect(hearts.collectDay(), 10);
    expect((now().balance, now().streak, now().today, now().dayOfWeek, now().earnedToday), (250, 5, 5, 5, 10));
    expect((now().waiting, now().readyCount), (null, 0));
    expect(now().collectedCount, 2);
    expect([for (final goal in now().goals) goal.progress], [1, 3, 5, 3, 12]);
  });

  test('a day is collected once', () {
    final (hearts, now) = wallet();
    hearts.collectDay();
    final before = now();
    expect(hearts.collectDay(), 0);
    hearts.comeBackIn(0);
    expect(hearts.collectDay(), 0);
    expect(now().entries, before.entries);
    expect(now().streak, 5);
  });

  test('day 7 brings 30 more and its achievement once, day 8 begins the next week, day 14 only brings the 30', () {
    final (hearts, now) = wallet();
    int next() => (hearts..comeBackIn(1)).collectDay();
    Goal week() => now().goals.singleWhere((goal) => goal.achievement == Achievement.week);
    hearts.collectDay();
    expect(next(), 10);
    expect((now().streak, now().balance, week().ready), (6, 260, false));
    expect(hearts.collect(Achievement.week), 0);
    hearts.comeBackIn(1);
    expect((now().waiting!.day, now().waiting!.hearts), (7, 40));
    expect(hearts.collectDay(), 40);
    expect((now().streak, now().dayOfWeek, now().earnedToday, now().balance), (7, 7, 40, 300));
    expect((week().ready, week().collected, now().readyCount), (true, false, 1));
    expect(hearts.collect(Achievement.week), 20);
    expect(hearts.collect(Achievement.week), 0);
    expect((week().ready, week().collected, now().readyCount), (false, true, 0));
    next();
    expect((now().streak, now().dayOfWeek, now().balance), (8, 1, 330));
    for (var i = 0; i < 6; i++) {
      next();
    }
    expect((now().streak, now().dayOfWeek, now().balance), (14, 7, 330 + 60 + 30));
    expect(now().entries.where((e) => e.about == Achievement.week), hasLength(1));
  });

  test('a missed day starts the streak again and takes nothing away', () {
    final (hearts, now) = wallet();
    hearts
      ..collectDay()
      ..unlock(ShopItem.bow)
      ..comeBackIn(2);
    expect((now().streak, now().today, now().balance), (0, 1, 200));
    hearts.collectDay();
    expect((now().streak, now().best, now().returned), (1, 5, true));
    expect(now().balance, 250 - 50 + 10);
    expect(now().owned, {ShopItem.bow});
    expect(now().collectedCount, 2);
    hearts
      ..comeBackIn(1)
      ..collectDay();
    expect((now().streak, now().returned), (2, false));
  });

  test('looking without collecting is a missed day too', () {
    final (hearts, now) = wallet();
    hearts
      ..collectDay()
      ..comeBackIn(1);
    expect((now().streak, now().today), (5, 6));
    hearts.comeBackIn(1);
    expect((now().streak, now().today, now().balance), (0, 1, 250));
  });

  test('a day counts by the calendar, also when it has 23 or 25 hours', () {
    for (final (last, next, streak) in [
      (DateTime(2027, 3, 27, 23, 59), DateTime(2027, 3, 28, 0, 1), 6),
      (DateTime(2027, 3, 28, 0, 30), DateTime(2027, 3, 29, 23, 30), 6),
      (DateTime(2027, 10, 31, 0, 30), DateTime(2027, 11, 1, 0, 10), 6),
      (DateTime(2027, 12, 31, 8), DateTime(2028, 1, 1, 7), 6),
      (DateTime(2027, 5, 1, 23, 59), DateTime(2027, 5, 3, 0, 1), 1),
      (DateTime(2027, 5, 1, 0, 1), DateTime(2027, 5, 1, 23, 59), 5),
    ]) {
      final there = SampleHearts(now: next.difference(DateTime.now()), lastVisit: last, run: 5, best: 5).collectedDay();
      expect(there.streak, streak, reason: '$last → $next');
    }
  });

  test('a price is taken once, and never more than there is', () {
    final (hearts, now) = wallet();
    hearts.collectDay();
    expect(hearts.unlock(ShopItem.bunny), isTrue);
    expect(hearts.unlock(ShopItem.bunny), isFalse);
    expect(now().balance, 50);
    expect(hearts.unlock(ShopItem.cocoa), isFalse);
    expect((now().balance, now().missing(ShopItem.cocoa)), (50, 100));
    expect(hearts.unlock(ShopItem.bow), isTrue);
    expect(now().balance, 0);
  });

  test('only what is owned can be worn, one of each kind, and nothing goes on top of a hood', () {
    final (hearts, now) = wallet();
    hearts.wear(ShopItem.tulip);
    expect(now().worn, isEmpty);
    hearts
      ..buy(HeartPack.chest)
      ..unlock(ShopItem.tulip)
      ..unlock(ShopItem.cocoa)
      ..unlock(ShopItem.bow)
      ..wear(ShopItem.bow)
      ..wear(ShopItem.tulip);
    expect(now().worn.values, unorderedEquals([ShopItem.bow, ShopItem.tulip]));
    hearts.wear(ShopItem.cocoa);
    expect(now().worn.values, [ShopItem.cocoa]);
    hearts.takeOff(ItemKind.avatar);
    expect(now().worn, isEmpty);
  });

  test('an ad earns 5, then there is a pause of half an hour, and three are enough for a day', () async {
    final (hearts, now) = wallet();
    hearts.collectDay();
    final both = [hearts.watched(confirms: Duration.zero), hearts.watched(confirms: Duration.zero)];
    expect(now().ad, AdState.verifying);
    expect(now().balance, 250, reason: 'nothing is booked before it is confirmed');
    await Future.wait(both);
    expect((now().balance, now().adsToday, now().ad), (255, 1, AdState.waiting));
    await hearts.watched(confirms: Duration.zero);
    expect(now().balance, 255);

    final ready = now().nextAd!;
    SampleHearts at(Duration before) => now().copyWith(now: ready.subtract(before).difference(DateTime.now()));
    expect(at(const Duration(seconds: 1)).ad, AdState.waiting);
    expect(at(Duration.zero).ad, AdState.ready);

    expect(now().copyWith(adsToday: 3, nextAd: () => null).ad, AdState.dayFull);
    hearts.comeBackIn(1);
    expect((now().adsToday, now().ad), (0, AdState.ready));
  });

  test('a payment that has to wait books nothing, and a refund leaves what was unlocked', () {
    final (hearts, now) = wallet();
    hearts
      ..collectDay()
      ..slowDownPayments()
      ..buy(HeartPack.pouch);
    expect((now().balance, now().pending), (250, HeartPack.pouch));
    hearts.buy(HeartPack.trio);
    expect(now().pending, HeartPack.pouch);
    hearts
      ..settle()
      ..settle();
    expect((now().balance, now().pending), (600, null));
    hearts
      ..unlock(ShopItem.moon)
      ..unlock(ShopItem.bunny)
      ..refund()
      ..refund();
    expect(now().balance, 600 - 250 - 200 - 350);
    expect(now().owned, {ShopItem.moon, ShopItem.bunny});
    expect(hearts.unlock(ShopItem.bow), isFalse);
  });

  test('every item has a picture, and the first one can be had after five visits', () {
    expect({for (final item in ShopItem.values) item.picture}, hasLength(ShopItem.values.length));
    final cheapest = ShopItem.values.map((item) => item.price).reduce((a, b) => a < b ? a : b);
    expect(cheapest, 5 * SampleHearts.perVisit);
  });
}
