import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moly/core/model/models.dart';
import 'package:moly/core/network/api_client.dart';
import 'package:moly/core/platform/ads.dart';
import 'package:moly/core/state/ads.dart';
import 'package:moly/core/state/hearts.dart';
import 'package:moly/core/state/moly_controller.dart';
import 'package:moly/core/state/wallet.dart';
import 'package:moly/core/storage/vault.dart';

import 'fakes.dart';

/// The real wallet: when the app asks the server for it, and what it shows when there is no answer.
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  void to(AppLifecycleState state) => binding.handleAppLifecycleStateChanged(state);
  setUp(() => to(AppLifecycleState.resumed));
  tearDown(() => to(AppLifecycleState.resumed));

  const visit = 'POST /hearts/check-in', look = 'GET /hearts', collect = 'POST /hearts/collect';
  final waits = heartsJson(balance: 10, streak: 5, waiting: {'day': 6, 'hearts': 10}, hugs: 3);

  FakeServer server({Json? hearts, bool paired = true}) => FakeServer()
    ..routes['GET /pair'] = ((_) => paired ? (200, pairJson()) : (404, {'code': 'NOT_PAIRED'}))
    ..routes[visit] = ((_) => (200, hearts ?? heartsJson()))
    ..routes[look] = ((_) => (200, hearts ?? heartsJson()));

  test('opening Moly only looks, with the time zone of the phone', () async {
    final moly = server();
    final (container, _) = await phone(moly, hearts: true);
    expect(moly.to(visit), isEmpty);
    expect(moly.to(look).single.queryParameters, {'zone': 'Asia/Kolkata'});
    final hearts = container.read(heartsProvider)!;
    expect((hearts.balance, hearts.streak, hearts.dayOfWeek, hearts.earnedToday), (20, 1, 1, 10));
    expect((hearts.collectedCount, hearts.readyCount, hearts.waiting), (1, 0, null));
    expect(hearts.toReach, 15 + 20 + 15 + 40);
    expect(hearts.goals.first.collectedAt!.toUtc(), DateTime.utc(2027, 1, 1, 7, 1, 1, 288, 481));
  });

  test('today and an achievement wait until they are collected, each for itself', () async {
    final moly = server(hearts: waits);
    final (container, _) = await phone(moly, hearts: true);
    Hearts hearts() => container.read(heartsProvider)!;
    expect((hearts().waiting!.day, hearts().waiting!.hearts, hearts().readyCount), (6, 10, 2));
    expect((hearts().streak, hearts().today, hearts().dayOfWeek), (5, 6, 6));
    moly
      ..routes[visit] = ((_) => (200, heartsJson(balance: 20, streak: 6, hugs: 3)))
      ..routes[collect] = ((_) => (200, heartsJson(balance: 35, streak: 6)));
    final collector = container.read(collectorProvider);
    final late = container.read(walletProvider.notifier).refresh(); // its answer must not bring the day back
    expect(await collector.day(), 10);
    await late;
    expect(moly.to(visit).single.data, {'zone': 'Asia/Kolkata'});
    expect((hearts().waiting, hearts().streak, hearts().balance), (null, 6, 20));
    expect((await container.read(vaultProvider).cachedHearts)!['balance'], 20);
    expect(await collector.goal(Achievement.hugs), 15);
    expect(moly.to(collect).single.data, {'achievement': 'hugs'});
    expect(hearts().balance, 35);
    // Another phone was faster: nothing is brought, and nobody celebrates.
    expect(await collector.day(), -15);
  });

  test('what can’t be collected says so, and the wallet shows what is true', () async {
    final moly = server(hearts: waits);
    final (container, _) = await phone(moly, hearts: true);
    final collector = container.read(collectorProvider);
    Matcher failure(String code) => throwsA(isA<ApiFailure>().having((failure) => failure.code, 'code', code));
    moly.routes[visit] = (_) => null;
    await expectLater(collector.day(), failure(ApiFailure.offline));
    expect(container.read(heartsProvider)!.waiting, isNotNull);
    moly
      ..routes[collect] = ((_) => (409, {'code': 'NOT_REACHED'}))
      ..routes[look] = ((_) => (200, heartsJson(balance: 12)));
    await expectLater(collector.goal(Achievement.hugs), failure('NOT_REACHED'));
    expect((container.read(heartsProvider)!.balance, container.read(heartsProvider)!.readyCount), (12, 0));
    moly.routes[collect] = (_) => (404, {'code': 'NOT_FOUND'});
    await expectLater(collector.goal(Achievement.hugs), failure('HEARTS_OFF'));
  });

  test('coming back looks again, and a phone that can’t tell its zone still does', () async {
    final moly = server();
    final (_, widget) = await phone(moly, hearts: true);
    widget.zone = null;
    to(AppLifecycleState.inactive);
    to(AppLifecycleState.hidden);
    to(AppLifecycleState.paused);
    await settle();
    expect(moly.to(look), hasLength(1));
    to(AppLifecycleState.hidden);
    to(AppLifecycleState.inactive);
    to(AppLifecycleState.resumed);
    await settle();
    expect([for (final request in moly.to(look)) request.queryParameters['zone']], ['Asia/Kolkata', 'UTC']);
    expect(moly.to(visit), isEmpty);
  });

  test('a push that starts the app behind a dark screen asks for nothing', () async {
    to(AppLifecycleState.inactive);
    to(AppLifecycleState.hidden);
    final moly = server();
    await phone(moly, hearts: true);
    expect(moly.to(look), isEmpty);
    to(AppLifecycleState.inactive);
    to(AppLifecycleState.resumed);
    await settle();
    expect(moly.to(look), hasLength(1));
  });

  test('nobody needs a partner for it, but an account', () async {
    final alone = server(paired: false);
    final (container, _) = await phone(alone, hearts: true);
    expect(container.read(molyProvider).phase, Phase.unpaired);
    expect(container.read(heartsProvider)!.balance, 20);

    final nobody = server();
    final (guest, _) = await phone(nobody, hearts: true, signedIn: false);
    await guest.read(molyProvider.notifier).enterPreview();
    await settle();
    expect(guest.read(molyProvider).phase, Phase.guest);
    expect(guest.read(heartsProvider), isNull);
    expect(nobody.requests, isEmpty);
  });

  test('a server without Hearts has none to show, and what was remembered goes too', () async {
    final moly = server()..routes[look] = ((_) => (404, {'code': 'NOT_FOUND'}));
    final (container, _) = await phone(moly, hearts: true, stored: {'hearts': jsonEncode(heartsJson())});
    expect(container.read(heartsProvider), isNull);
    expect(await container.read(vaultProvider).cachedHearts, isNull);
  });

  test('a build without Hearts never asks', () async {
    final moly = server();
    final (container, _) = await phone(moly);
    expect(container.read(heartsProvider), isNull);
    expect(moly.requests.where((request) => request.path.startsWith('/hearts')), isEmpty);
  });

  test('without a connection the last answer stays, and nothing is earned', () async {
    final moly = FakeServer();
    final (container, _) = await phone(
      moly,
      hearts: true,
      stored: {
        'hearts': jsonEncode(heartsJson(balance: 70, streak: 6)),
        'profile': jsonEncode(profileJson),
        'pair': jsonEncode(pairJson()),
      },
    );
    expect(container.read(molyProvider).offline, isTrue);
    expect((container.read(heartsProvider)!.balance, container.read(heartsProvider)!.streak), (70, 6));
    // Back online, it looks when Moly comes to the front again.
    moly
      ..routes['GET /pair'] = ((_) => (200, pairJson()))
      ..routes[look] = ((_) => (200, heartsJson(balance: 110, streak: 7, earnedToday: 40)));
    to(AppLifecycleState.inactive);
    to(AppLifecycleState.resumed);
    await settle();
    await settle();
    expect(container.read(heartsProvider)!.balance, 110);
    expect((await container.read(vaultProvider).cachedHearts)!['balance'], 110);
  });

  test('a trouble on the server takes nothing away', () async {
    final moly = server();
    final (container, _) = await phone(moly, hearts: true);
    moly.routes[look] = (_) => (500, {'code': 'INTERNAL_ERROR'});
    await container.read(walletProvider.notifier).refresh();
    expect(container.read(heartsProvider)!.balance, 20);
  });

  test('what was shared may have reached something, so the app looks again', () async {
    final moly = server();
    final (container, _) = await phone(moly, hearts: true);
    expect(moly.to(look), hasLength(1));
    moly
      ..routes['PUT /pair/status'] = ((_) => (200, pairJson(revision: 2, mine: statusJson('SLEEPING'))))
      ..routes[look] = ((_) => (200, heartsJson(balance: 35, nights: 5)));
    await container.read(molyProvider.notifier).share(StatusKind.sleeping);
    await settle();
    expect(moly.to(look), hasLength(2));
    expect(
      container.read(heartsProvider)!.goals.singleWhere((goal) => goal.achievement == Achievement.nights).ready,
      isTrue,
    );
    expect(container.read(heartsProvider)!.balance, 35);
  });

  test('a late answer never replaces a newer one', () async {
    final moly = server();
    final (container, _) = await phone(moly, hearts: true);
    final wallet = container.read(walletProvider.notifier);
    var count = 0;
    moly.routes[look] = (_) => (200, heartsJson(balance: 100 + ++count));
    await Future.wait([wallet.refresh(), wallet.refresh(), wallet.refresh()]);
    expect(container.read(heartsProvider)!.balance, 100 + count);
  });

  test('unlocking sends the price that was shown, and keeps the answer', () async {
    final moly = server(hearts: heartsJson(balance: 260))
      ..routes['POST /hearts/unlock'] = ((_) => (200, heartsJson(balance: 60, owned: {'bunny'})));
    final (container, _) = await phone(moly, hearts: true);
    expect(container.read(heartsProvider)!.price(ShopItem.bunny), 200);
    expect(container.read(heartsProvider)!.price(ShopItem.moon), isNull);
    final wallet = container.read(walletProvider.notifier);
    final late = wallet.refresh(); // asked before, and its answer must not bring the 260 back
    await wallet.unlock(ShopItem.bunny);
    await late;
    expect(moly.to('POST /hearts/unlock').single.data, {'item': 'bunny', 'price': 200});
    expect(container.read(heartsProvider)!.balance, 60);
    expect(container.read(heartsProvider)!.owned, {ShopItem.bunny});
    expect((await container.read(vaultProvider).cachedHearts)!['balance'], 60);
  });

  test('a price that has changed is shown before anybody can pay it', () async {
    final moly = server(hearts: heartsJson(balance: 260));
    final (container, _) = await phone(moly, hearts: true);
    moly
      ..routes['POST /hearts/unlock'] = ((_) => (409, {'code': 'PRICE_CHANGED'}))
      ..routes[look] = ((_) => (200, heartsJson(balance: 260, prices: {'bunny': 220, 'cocoa': 150})));
    await expectLater(
      container.read(walletProvider.notifier).unlock(ShopItem.bunny),
      throwsA(isA<ApiFailure>().having((failure) => failure.code, 'code', 'PRICE_CHANGED')),
    );
    expect(container.read(heartsProvider)!.price(ShopItem.bunny), 220);
    expect(container.read(heartsProvider)!.owned, isEmpty);
  });

  test('the shop, the characters and the app know the same avatars', () {
    Json file(String path) => jsonDecode(File(path).readAsStringSync()) as Json;
    final sold = ((file('../contracts/catalog.json')['hearts'] as Json)['avatars'] as Json).keys.toSet();
    final worn = (file('../contracts/character-manifest.json')['options'] as Json)['avatar'] as List<dynamic>;
    expect(sold, worn.toSet());
    expect({
      for (final item in ShopItem.values)
        if (item.drawn) item.name,
    }, sold);
    expect(
      File('assets/characters/manifest.json').readAsStringSync(),
      File('../contracts/character-manifest.json').readAsStringSync(),
    );
  });

  test('logging out forgets the wallet', () async {
    final moly = server()..routes['POST /auth/logout'] = ((_) => (204, null));
    final (container, _) = await phone(moly, hearts: true);
    expect(await container.read(vaultProvider).cachedHearts, isNotNull);
    await container.read(molyProvider.notifier).logOut();
    await settle();
    expect(container.read(heartsProvider), isNull);
    expect(await container.read(vaultProvider).cachedHearts, isNull);
  });

  test('achievements that this app doesn’t know are left out', () {
    final json = heartsJson();
    (json['achievements'] as List).add({'id': 'later', 'goal': 1, 'reward': 1, 'progress': 1, 'reachedAt': null});
    expect(RealHearts.fromJson(json).goals, hasLength(Achievement.values.length));
  });

  test('the history comes page by page, and a page that fails can be asked for again', () async {
    Json entry(int id, String reason, String about, int amount) => {
      'id': id,
      'amount': amount,
      'reason': reason,
      'about': about,
      'at': '2027-01-01T07:01:01.288481Z',
    };
    final moly = server();
    moly.routes['GET /hearts/history'] = (request) => request.queryParameters['before'] == null
        ? (
            200,
            {
              'entries': [entry(3, 'ACHIEVEMENT', 'hello', 10), entry(2, 'WEEK', '2027-01-01', 30)],
              'next': 2,
            },
          )
        : null;
    final (container, _) = await phone(moly, hearts: true);
    container.listen(historyProvider, (_, _) {});
    var history = await container.read(historyProvider.future);
    expect(
      [for (final e in history.entries) (e.reason, e.about, e.amount)],
      [(Reason.achievement, Achievement.hello, 10), (Reason.week, null, 30)],
    );
    final more = container.read(historyProvider.notifier).more;
    await expectLater(more(), throwsA(isA<ApiFailure>()));
    expect(container.read(historyProvider).value!.entries, hasLength(2));

    moly.routes['GET /hearts/history'] = (request) => (
      200,
      {
        'entries': [entry(1, 'SOMETHING_NEW', 'x', 1)],
        'next': null,
      },
    );
    await more();
    history = container.read(historyProvider).value!;
    expect((history.entries.length, history.entries.last.reason, history.next), (3, Reason.other, null));
    await more();
    expect(moly.to('GET /hearts/history'), hasLength(3));
  });

  group('an ad for Hearts', () {
    Json offer({int left = 3, String? next}) => {
      'reward': 5,
      'pauseMinutes': 30,
      'perDay': 3,
      'left': left,
      'next': next,
    };
    const announce = 'POST /hearts/ads', next = '2030-01-01T10:30:00Z';

    test('our server announces it, and its word alone earns something', () async {
      final ads = FakeAds(AdEnd.watched);
      var confirmed = false;
      final moly = server()
        ..routes[announce] = ((_) => (200, {'id': 'w-1'}))
        ..routes[look] = ((_) =>
            (200, confirmed ? heartsJson(balance: 25, ad: offer(left: 2, next: next)) : heartsJson(ad: offer())));
      final (container, _) = await phone(moly, hearts: true, ads: ads);
      final watching = container.read(adWatchingProvider.notifier);
      expect(container.read(walletProvider)!.ad!.left, 3);
      expect(await watching.watch(), AdEnd.watched);
      expect(ads.shown, ['w-1']);
      expect(container.read(walletProvider)!.balance, 20, reason: 'Google hasn’t confirmed it yet');
      final arriving = watching.arrives();
      expect(container.read(adWatchingProvider), AdMood.checking);
      confirmed = true;
      expect(await arriving, isTrue);
      expect(container.read(adWatchingProvider), AdMood.fine);
      final hearts = container.read(walletProvider)!;
      expect((hearts.balance, hearts.ad!.left, hearts.ad!.next!.toUtc()), (25, 2, DateTime.utc(2030, 1, 1, 10, 30)));
    });

    test('Google can be quicker than whoever closes the ad', () async {
      final ads = FakeAds(AdEnd.watched);
      var confirmed = false;
      final moly = server()
        ..routes[announce] = ((_) => (200, {'id': 'w-1'}))
        ..routes[look] = ((_) =>
            (200, confirmed ? heartsJson(balance: 25, ad: offer(left: 2, next: next)) : heartsJson(ad: offer())));
      final (container, _) = await phone(moly, hearts: true, ads: ads);
      ads.meanwhile = () async {
        confirmed = true;
        await container.read(walletProvider.notifier).refresh(); // as Moly does when it comes back into view
      };
      final watching = container.read(adWatchingProvider.notifier);
      await watching.watch();
      final looked = moly.to(look).length;
      expect(await watching.arrives(), isTrue);
      expect(moly.to(look).length, looked, reason: 'it was there already');
    });

    test('without an ad to show the button rests, and nothing is waited for', () async {
      final moly = server(hearts: heartsJson(ad: offer()))..routes[announce] = ((_) => (200, {'id': 'w-1'}));
      final (container, _) = await phone(moly, hearts: true, ads: FakeAds(AdEnd.none));
      expect(await container.read(adWatchingProvider.notifier).watch(), AdEnd.none);
      expect(container.read(adWatchingProvider), AdMood.none);
    });

    test('too soon, because another phone was quicker: the app looks again', () async {
      final ads = FakeAds(AdEnd.watched);
      final moly = server(hearts: heartsJson(ad: offer()))..routes[announce] = ((_) => (409, {'code': 'AD_TOO_SOON'}));
      final (container, _) = await phone(moly, hearts: true, ads: ads);
      final looked = moly.to(look).length;
      await expectLater(
        container.read(adWatchingProvider.notifier).watch(),
        throwsA(isA<ApiFailure>().having((f) => f.code, 'code', 'AD_TOO_SOON')),
      );
      expect(ads.shown, isEmpty, reason: 'nobody watches one for nothing');
      expect(moly.to(look).length, looked + 1);
    });

    test('who was asked about ads first can answer differently later', () async {
      final ads = FakeAds(AdEnd.closed);
      final moly = server(hearts: heartsJson(ad: offer()))..routes[announce] = ((_) => (200, {'id': 'w-1'}));
      final (container, _) = await phone(moly, hearts: true, ads: ads);
      container.listen(adChoicesProvider, (_, _) {});
      await container.read(adWatchingProvider.notifier).watch();
      expect(await container.read(adChoicesProvider.future), isFalse);
      ads.asksFirst = Future.value(true);
      await container.read(adWatchingProvider.notifier).watch();
      expect(await container.read(adChoicesProvider.future), isTrue);
    });

    test('a server from before knows none, and no build has them by itself', () async {
      final (container, _) = await phone(server(hearts: heartsJson()..remove('ad')), hearts: true);
      expect(container.read(walletProvider)!.ad, isNull);
      expect(container.read(adsModeProvider), AdsMode.off);
    });
  });
}
