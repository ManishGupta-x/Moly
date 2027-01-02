import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moly/core/model/models.dart';
import 'package:moly/core/network/api_client.dart';
import 'package:moly/core/platform/ads.dart';
import 'package:moly/core/platform/phone_store.dart';
import 'package:moly/core/platform/widget_bridge.dart';
import 'package:moly/core/state/hearts.dart';
import 'package:moly/core/state/moly_controller.dart';
import 'package:moly/core/storage/vault.dart';

/// Answers like the backend. `null` stands for "no connection".
class FakeServer implements HttpClientAdapter {
  final Map<String, (int, Json?)? Function(RequestOptions request)> routes = {};
  final List<RequestOptions> requests = [];

  Iterable<RequestOptions> to(String route) => requests.where((r) => '${r.method} ${r.path}' == route);

  @override
  Future<ResponseBody> fetch(RequestOptions request, Stream<Uint8List>? body, Future<void>? cancel) async {
    requests.add(request);
    final answer = routes['${request.method} ${request.path}']?.call(request);
    if (answer == null) throw DioException.connectionError(requestOptions: request, reason: 'offline');
    final (status, json) = answer;
    return ResponseBody.fromString(
      json == null ? '' : jsonEncode(json),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Remembers what the home screen would show.
class FakeWidget extends WidgetBridge {
  Pair? shown;
  bool cleared = false;
  String? token;

  @override
  Future<void> show(Pair pair) async {
    shown = pair;
    cleared = false;
  }

  @override
  Future<void> saveToken(String token) async => this.token = token;

  /// Null is a phone without pushes.
  Json? reachedAt;
  void Function()? news, moved;

  @override
  Future<Json?> get addresses async => reachedAt;

  @override
  void listen({required void Function() onNews, required void Function() onAddresses}) {
    news = onNews;
    moved = onAddresses;
  }

  /// Null is a phone without notifications. [answers] is what its owner says when the phone asks.
  Json? noticed;
  String answers = 'yes';
  int phoneAsked = 0;

  /// Android asks a second time where an iPhone doesn't.
  bool asksAgain = false;

  @override
  Future<Json?> get notices async => noticed;

  @override
  Future<Json?> setNotices({required bool on, required bool detail}) async {
    changes.add(('notices', (on, detail)));
    final asks = on && (noticed!['allowed'] == 'ask' || asksAgain);
    if (asks) phoneAsked++;
    return noticed = {'allowed': asks ? answers : noticed!['allowed'], 'on': on, 'detail': detail};
  }

  @override
  Future<void> openNoticeSettings() async => changes.add(('phone settings', null));

  @override
  Future<void> openPage(String address) async => changes.add(('page', address));

  /// Null is a phone that can't tell.
  String? zone = 'Asia/Kolkata';

  @override
  Future<String?> get timeZone async => zone;

  @override
  Future<void> clear() async {
    shown = null;
    token = null;
    cleared = true;
  }

  @override
  Future<bool> get hidden async => false;

  @override
  Future<void> putAway(String gesture) async => changes.add(('put away', gesture));

  /// Everything else that would change something outside the app.
  final List<(String, Object?)> changes = [];
  List<PlacedWidget>? onHome = [];
  bool canPlace = true;

  @override
  Future<void> setHidden(bool hidden) async => changes.add(('hidden', hidden));

  @override
  Future<bool> offerToPlace(WidgetSize size, WidgetLook look) async {
    changes.add(('place', look));
    return canPlace;
  }

  /// What an iPhone's widgets wear. Null is Android.
  WidgetLook? worn;

  @override
  Future<WidgetLook?> get chosen async => worn;

  @override
  Future<void> choose(WidgetLook look) async => changes.add(('choose', worn = look));

  @override
  Future<List<PlacedWidget>?> placed() async => onHome;

  @override
  Future<void> setLook(int id, WidgetLook look) async => changes.add(('look $id', look));

  @override
  Future<void> setDisplay(Json display) async => changes.add(('display', display));
}

const look = {'base': 'bun', 'skin': 'peach', 'hairColor': 'espresso', 'outfitColor': 'pink'};

Json statusJson(String kind, {Duration left = const Duration(hours: 1), int version = 1}) => {
  'kind': kind,
  'createdAt': DateTime.now().toUtc().subtract(const Duration(minutes: 1)).toIso8601String(),
  'expiresAt': DateTime.now().toUtc().add(left).toIso8601String(),
  'version': version,
};

/// The same for any moment, with the name and sign of one that somebody made.
Json sharedJson(Moment kind) => {
  ...statusJson(kind.wire),
  if (kind case OwnMoment(:final title, :final sign)) ...{'title': title, 'sign': sign},
};

Json pairJson({
  int revision = 1,
  Json? theirs,
  Json? mine,
  Json? reaction,
  bool paused = false,
  String name = 'Juno',
  List<String>? kinds,
  bool counts = false,
  String? since,
  String? myAvatar,
  String? theirAvatar,
}) => {
  'pairId': 'pair-1',
  'revision': revision,
  'serverTime': DateTime.now().toUtc().toIso8601String(),
  'pairedAt': '2026-12-01T10:00:00Z',
  // An older server doesn't mention it at all.
  if (counts || since != null) 'togetherSince': since,
  'me': {
    'nickname': 'Robin',
    'look': {...look, 'avatar': ?myAvatar},
    'lookRevision': 1,
    'status': mine,
    'statusVersion': 1,
    'paused': paused,
  },
  'partner': {
    'nickname': name,
    'look': {...look, 'avatar': ?theirAvatar},
    'lookRevision': 1,
    'status': theirs,
  },
  'reaction': reaction,
  'statusKinds': ?kinds,
};

const profileJson = {'nickname': 'Robin', 'look': look, 'lookRevision': 1};

/// A signed-in phone in front of [server].
Future<(ProviderContainer, FakeWidget)> phone(
  FakeServer server, {
  Map<String, String> stored = const {},
  Future<void> Function()? wait,
  bool signedIn = true,
  bool hearts = false,
  FakeAds? ads,
  PhoneStore? store,
}) async {
  FlutterSecureStorage.setMockInitialValues({if (signedIn) 'access': 'a', if (signedIn) 'refresh': 'r', ...stored});
  server.routes.putIfAbsent(
    'GET /me',
    () =>
        (_) => (200, profileJson),
  );
  server.routes.putIfAbsent(
    'POST /me/widget-token',
    () =>
        (_) => (200, {'token': 'w'}),
  );
  final widget = FakeWidget();
  final container = ProviderContainer(
    overrides: [
      apiProvider.overrideWith((ref) => ApiClient(ref.watch(vaultProvider), dio: Dio()..httpClientAdapter = server)),
      widgetBridgeProvider.overrideWithValue(widget),
      if (store != null) phoneStoreProvider.overrideWithValue(store),
      if (hearts) heartsModeProvider.overrideWithValue(HeartsMode.server),
      if (ads != null) ...[adsModeProvider.overrideWithValue(AdsMode.test), adsProvider.overrideWithValue(ads)],
    ],
  );
  addTearDown(container.dispose);
  container.listen(molyProvider, (_, _) {});
  if (hearts) container.listen(heartsProvider, (_, _) {});
  if (wait != null) {
    await wait();
  } else {
    // Until the phone has stopped asking. A fixed pause is too short on a busy computer.
    // It also has to have started: on a very busy one it may not even have asked for the first time.
    bool starting() {
      final state = container.read(molyProvider);
      return state.phase == Phase.loading && !state.offline;
    }

    final patience = Stopwatch()..start();
    for (
      var seen = -1;
      seen != server.requests.length || starting() && patience.elapsed < const Duration(seconds: 5);
    ) {
      seen = server.requests.length;
      await settle();
    }
  }
  return (container, widget);
}

/// The phone's store without Apple, Google or RevenueCat. Each purchase ends as told.
class FakeStore extends PhoneStore {
  FakeStore({String key = 'appl_fake', this.end = Sale.paid}) : super(key);

  Sale end;
  Map<String, String> costs = const {
    'plus_monthly': '€1.99',
    'plus_yearly': '€14.99',
    'pro_monthly': '€2.99',
    'pro_yearly': '€24.99',
    'lifetime': '€49.99',
  };
  bool elsewhere = false;

  /// What was asked of it, and for whom.
  final asked = <String>[];

  /// What happens while its window is open.
  Future<void> Function()? meanwhile;

  @override
  Future<Map<String, String>> prices(String buyer, {required Set<String> plans, required Set<String> once}) async {
    asked.add('prices for $buyer');
    return costs;
  }

  @override
  Future<Sale> buy(String buyer, String offer) async {
    asked.add('$offer for $buyer');
    await meanwhile?.call();
    return end;
  }

  @override
  Future<bool> paysElsewhere(String buyer) async => elsewhere;

  @override
  Future<void> restore(String buyer) async => asked.add('restore for $buyer');

  @override
  Future<void> catchUp(String buyer) async => asked.add('catch up for $buyer');

  @override
  Future<String> manage(String buyer) async => 'https://store.example/subscriptions';
}

/// Ads without Google. Each ends as told.
class FakeAds extends Ads {
  FakeAds(this.end) : super(AdsMode.test);

  AdEnd end;

  /// What Google would have passed on to the server.
  final shown = <String>[];

  @override
  Future<bool> asksFirst = Future.value(false);
  int askedAgain = 0;

  @override
  Future<void> askAgain() async => askedAgain++;

  /// What happens while it is open.
  Future<void> Function()? meanwhile;

  @override
  Future<AdEnd> show(String watch) async {
    shown.add(watch);
    await meanwhile?.call();
    return end;
  }
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 60));

/// What the real server answers, see HeartsTest.java.
Json heartsJson({
  int balance = 20,
  int streak = 1,
  int? best,
  bool returned = false,
  int earnedToday = 10,
  Json? waiting,
  int hugs = 1,
  int nights = 1,
  int moments = 1,
  Map<String, int> prices = const {'bunny': 200, 'cocoa': 150},
  Set<String> owned = const {},
  Json? ad,
}) => {
  'ad': ad,
  'balance': balance,
  'streak': streak,
  'best': best ?? streak,
  'returned': returned,
  'waiting': waiting,
  'earnedToday': waiting == null ? earnedToday : 0,
  'daily': 10,
  'weekly': 30,
  'achievements': [
    {'id': 'hello', 'goal': 1, 'reward': 10, 'progress': 1, 'reachedAt': '2027-01-01T07:01:01.288481Z'},
    {'id': 'hugs', 'goal': 3, 'reward': 15, 'progress': hugs, 'reachedAt': null},
    {'id': 'week', 'goal': 7, 'reward': 20, 'progress': streak.clamp(0, 7), 'reachedAt': null},
    {'id': 'nights', 'goal': 5, 'reward': 15, 'progress': nights, 'reachedAt': null},
    {'id': 'close', 'goal': 30, 'reward': 40, 'progress': moments, 'reachedAt': null},
  ],
  'avatars': [
    for (final MapEntry(key: id, value: price) in prices.entries)
      {'id': id, 'price': price, 'owned': owned.contains(id)},
  ],
};
