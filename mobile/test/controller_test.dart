import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moly/core/catalog.g.dart';
import 'package:moly/core/legal.dart';
import 'package:moly/core/model/models.dart';
import 'package:moly/core/network/api_client.dart';
import 'package:moly/core/state/access.dart';
import 'package:moly/core/state/appearance.dart';
import 'package:moly/core/state/moly_controller.dart';
import 'package:moly/core/storage/vault.dart';

import 'fakes.dart';

void main() {
  test('an avatar goes over whatever the server has, also when another phone changed it', () async {
    var stored = <String, String>{...look, 'hairColor': 'rose', 'outfitColor': 'picnic'};
    final saved = <Json>[];
    final server = FakeServer()
      ..routes['GET /me'] = ((_) => (200, {...profileJson, 'nickname': 'Robin', 'look': stored}))
      // The pair shows what is worn. An outfit whose plan has ended isn't, but it is still there.
      ..routes['GET /pair'] = ((_) {
        final pair = pairJson(revision: 1 + saved.length);
        return (
          200,
          {
            ...pair,
            'me': {
              ...pair['me'] as Json,
              'look': {...stored, 'outfitColor': 'pink'},
            },
          },
        );
      })
      ..routes['PUT /me/character'] = ((request) {
        saved.add(request.data as Json);
        stored = ((request.data as Json)['look'] as Map).cast();
        return (200, {...profileJson, 'look': stored});
      });
    final (container, _) = await phone(server);
    final moly = container.read(molyProvider.notifier);
    stored = {...stored, 'skin': 'cocoa'}; // on another phone
    await moly.dress('bunny');
    expect(saved.single['nickname'], 'Robin');
    expect(saved.single['look'], {
      ...look,
      'hairColor': 'rose',
      'outfitColor': 'picnic',
      'skin': 'cocoa',
      'avatar': 'bunny',
    });
    expect(container.read(molyProvider).profile!.look.avatar, 'bunny');
    await moly.dress(null);
    expect(saved.last['look'], {...look, 'hairColor': 'rose', 'outfitColor': 'picnic', 'skin': 'cocoa'});

    server.routes['PUT /me/character'] = (_) => (403, {'code': 'NOT_UNLOCKED'});
    await expectLater(moly.dress('cocoa'), throwsA(isA<ApiFailure>()));
    expect(container.read(molyProvider).profile!.look.avatar, isNull);
  });

  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeServer server;
  setUp(() => server = FakeServer());

  Matcher failsWith(String code) => throwsA(isA<ApiFailure>().having((f) => f.code, 'code', code));

  test('an older revision never replaces a newer one', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson(revision: 5, theirs: statusJson('AWAKE')));
    final (phone1, widget) = await phone(server);
    server.routes['GET /pair'] = (_) => (200, pairJson(revision: 4, theirs: statusJson('BUSY')));
    await phone1.read(molyProvider.notifier).refresh();
    expect(phone1.read(molyProvider).pair!.partner.status!.kind, StatusKind.awake);
    expect(widget.shown!.revision, 5);
  });

  test('the server hears where a phone can be reached, and a push brings the news at once', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson(revision: 1));
    server.routes['PUT /me/device'] = (_) => (204, null);
    final (phone1, widget) = await phone(server);
    expect(server.to('PUT /me/device'), isEmpty, reason: 'nothing to tell on a phone without pushes');

    widget.reachedAt = {'platform': 'IOS', 'token': 'a1', 'widgetToken': 'b2'};
    server.routes['GET /pair'] = (_) => (200, {...pairJson(), 'pairId': 'pair-2'});
    widget.news!();
    await settle();
    expect(phone1.read(molyProvider).pair!.id, 'pair-2');
    expect(server.to('PUT /me/device').single.data, widget.reachedAt);

    server.routes['GET /pair'] = (_) =>
        (200, {...pairJson(revision: 2, theirs: statusJson('AWAKE')), 'pairId': 'pair-2'});
    widget.news!();
    await settle();
    expect(phone1.read(molyProvider).pair!.partner.status!.kind, StatusKind.awake);
    expect(server.to('PUT /me/device'), hasLength(1), reason: 'told once');

    // Apple may answer late, or give a new address.
    widget.reachedAt = {...?widget.reachedAt, 'widgetToken': 'c3'};
    widget.moved!();
    await settle();
    expect(server.to('PUT /me/device').last.data, widget.reachedAt);
  });

  test('the day they count from goes to the server as a plain date and on to the widget', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson());
    final (phone1, widget) = await phone(server);
    final moly = phone1.read(molyProvider.notifier);
    expect(phone1.read(molyProvider).pair!.canCount, isFalse, reason: 'an older server');

    server.routes['GET /pair'] = (_) => (200, pairJson(revision: 2, counts: true));
    await moly.refresh();
    expect(phone1.read(molyProvider).pair!.canCount, isTrue);
    expect(phone1.read(molyProvider).pair!.togetherSince, isNull);

    server.routes['PUT /pair/anniversary'] = (request) =>
        (200, pairJson(revision: 3, counts: true, since: (request.data as Json)['date'] as String?));
    await moly.setAnniversary(DateTime.utc(2024, 2, 9));
    expect(server.to('PUT /pair/anniversary').single.data, {'pairId': 'pair-1', 'date': '2024-02-09'});
    expect(phone1.read(molyProvider).pair!.togetherSince, DateTime.utc(2024, 2, 9));
    expect(widget.shown!.raw['togetherSince'], '2024-02-09');

    server.routes['PUT /pair/anniversary'] = (_) => (200, pairJson(revision: 4, counts: true));
    await moly.setAnniversary(null);
    expect(server.to('PUT /pair/anniversary').last.data, {'pairId': 'pair-1', 'date': null});
    expect(widget.shown!.togetherSince, isNull);
  });

  test('a moment disappears by itself when its time is up', () async {
    server.routes['GET /pair'] = (_) =>
        (200, pairJson(theirs: statusJson('AWAKE', left: const Duration(milliseconds: 400))));
    final (phone1, _) = await phone(server);
    expect(phone1.read(molyProvider).pair!.partner.status, isNotNull);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(phone1.read(molyProvider).pair!.partner.status, isNull);
  });

  test('a moment this version does not know is shown neutrally instead of failing', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson(theirs: statusJson('DANCING')));
    final (phone1, _) = await phone(server);
    final status = phone1.read(molyProvider).pair!.partner.status!;
    expect(status.kind, isNull);
    expect(Pose.of(status), Pose.neutral);
  });

  test('opens with the last known pair when there is no connection, and says so', () async {
    server.routes['GET /pair'] = (_) => null;
    final (phone1, _) = await phone(
      server,
      stored: {
        'profile': jsonEncode(profileJson),
        'pair': jsonEncode(pairJson(theirs: statusJson('SLEEPING'))),
      },
    );
    final state = phone1.read(molyProvider);
    expect(state.phase, Phase.paired);
    expect(state.offline, isTrue);
    expect(state.pair!.partner.status!.kind, StatusKind.sleeping);
  });

  test('after each start the widget gets everything once, also without news', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson(revision: 5));
    final (phone1, widget) = await phone(
      server,
      stored: {'profile': jsonEncode(profileJson), 'pair': jsonEncode(pairJson(revision: 5))},
    );
    expect(widget.shown?.revision, 5, reason: 'an update may paint the characters differently');
    widget.shown = null;
    await phone1.read(molyProvider.notifier).refresh();
    expect(widget.shown, isNull, reason: 'nothing new');
  });

  test('a lost answer is asked for once more with the same key, then reported', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson());
    final (phone1, _) = await phone(server);
    await expectLater(phone1.read(molyProvider.notifier).share(StatusKind.awake), failsWith(ApiFailure.offline));
    final sent = server.to('PUT /pair/status').toList();
    expect(sent, hasLength(2));
    expect(sent[0].headers['Idempotency-Key'], sent[1].headers['Idempotency-Key']);
    expect(phone1.read(molyProvider).pair!.me.status, isNull, reason: 'nothing may look shared when it was not');
  });

  test('an emailed code may take half a minute, everything else eight seconds', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson());
    final (phone1, _) = await phone(server);
    final moly = phone1.read(molyProvider.notifier);
    (int, Json?)? late(RequestOptions request) =>
        throw DioException.receiveTimeout(timeout: request.receiveTimeout!, requestOptions: request);
    for (final (route, ask) in [
      ('POST /auth/code', () => moly.requestCode('robin@example.com')),
      ('POST /me/deletion-code', moly.requestDeletionCode),
    ]) {
      server.routes[route] = late;
      await expectLater(ask(), failsWith(ApiFailure.slow), reason: route);
      expect(server.to(route).last.receiveTimeout, const Duration(seconds: 30), reason: route);
      // Without a connection nobody waits that long, and it is still called what it is.
      expect(server.to(route).last.connectTimeout, const Duration(seconds: 8), reason: route);
      server.routes[route] = (_) => null;
      await expectLater(ask(), failsWith(ApiFailure.offline), reason: route);
    }
    server.routes['POST /auth/verify'] = late;
    await expectLater(moly.verify('robin@example.com', '123456'), failsWith(ApiFailure.offline));
    expect(server.to('POST /auth/verify').last.receiveTimeout, const Duration(seconds: 8));
  });

  test('disconnecting offline clears this phone at once and tells the server later', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson(theirs: statusJson('AWAKE')));
    final (phone1, widget) = await phone(server);
    await phone1.read(molyProvider.notifier).disconnect();
    expect(phone1.read(molyProvider).phase, Phase.unpaired);
    expect(phone1.read(molyProvider).disconnectPending, isTrue);
    expect(widget.cleared, isTrue);
    expect(widget.token, isNull, reason: 'the server still has the pair, so the widget must not be able to ask');

    server.routes['DELETE /pair'] = (_) => (204, null);
    server.routes['GET /pair'] = (_) => (404, {'code': 'NOT_PAIRED'});
    await phone1.read(molyProvider.notifier).refresh();
    expect(server.to('DELETE /pair').last.queryParameters['pairId'], 'pair-1');
    expect(phone1.read(molyProvider).disconnectPending, isFalse);
  });

  testWidgets('an open app finishes a disconnection by itself once there is a connection', (tester) async {
    server.routes['GET /pair'] = (_) => (200, pairJson());
    final (phone1, _) = await phone(server, wait: () => tester.pump(const Duration(milliseconds: 100)));
    unawaited(phone1.read(molyProvider.notifier).disconnect());
    await tester.pump(const Duration(milliseconds: 100));
    expect(phone1.read(molyProvider).disconnectPending, isTrue);
    server.routes['DELETE /pair'] = (_) => (204, null);
    server.routes['GET /pair'] = (_) => (404, {'code': 'NOT_PAIRED'});
    await tester.pump(const Duration(seconds: 21));
    await tester.pump(const Duration(milliseconds: 100));
    expect(phone1.read(molyProvider).disconnectPending, isFalse);
    phone1.dispose();
  });

  test('logging out does not lose an unfinished disconnection', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson());
    final (phone1, _) = await phone(server);
    final moly = phone1.read(molyProvider.notifier);
    await moly.disconnect();
    await moly.logOut();
    expect(phone1.read(molyProvider).phase, Phase.signedOut);

    server.routes['POST /auth/verify'] = (_) => (200, {'accessToken': 'a', 'refreshToken': 'r'});
    server.routes['DELETE /pair'] = (_) => (204, null);
    server.requests.clear();
    server.routes['GET /pair'] = (_) => (404, {'code': 'NOT_PAIRED'});
    await moly.verify('robin@example.com', '123456');
    expect(server.to('DELETE /pair').single.queryParameters['pairId'], 'pair-1');
  });

  test('an old disconnection does not block a newer pair', () async {
    server.routes['DELETE /pair'] = (_) => (409, {'code': 'PAIR_CHANGED'});
    server.routes['GET /pair'] = (_) => (200, pairJson());
    final (phone1, _) = await phone(server, stored: {'disconnect': 'an-older-pair'});
    expect(phone1.read(molyProvider).phase, Phase.paired);
    expect(phone1.read(molyProvider).disconnectPending, isFalse);
  });

  test('a pair found by a plain refresh gives the widget its token, and a late token is dropped', () async {
    server.routes['GET /pair'] = (_) => (404, {'code': 'NOT_PAIRED'});
    final (phone1, widget) = await phone(server);
    expect(widget.token, isNull);
    final moly = phone1.read(molyProvider.notifier);
    server.routes['GET /pair'] = (_) => (200, pairJson());
    await moly.refresh();
    await settle();
    expect(widget.token, 'w');

    await moly.disconnect(); // offline
    server.routes['DELETE /pair'] = (_) => (204, null);
    await moly.refresh(); // paired again, the token request is now under way
    server.routes['DELETE /pair'] = (_) => null;
    await moly.disconnect();
    await settle();
    expect(widget.token, isNull);
  });

  test('when the partner disconnects, their name and picture leave this phone', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson());
    final (phone1, widget) = await phone(server);
    server.routes['GET /pair'] = (_) => (404, {'code': 'NOT_PAIRED'});
    await phone1.read(molyProvider.notifier).refresh();
    expect(phone1.read(molyProvider).phase, Phase.unpaired);
    expect(phone1.read(molyProvider).pair, isNull);
    expect(widget.cleared, isTrue);
  });

  test('an expired access token is renewed once for parallel requests', () async {
    var valid = false;
    server.routes['GET /pair'] = (_) => valid ? (200, pairJson()) : (401, {'code': 'SESSION_EXPIRED'});
    server.routes['POST /auth/refresh'] = (_) {
      valid = true;
      return (200, {'accessToken': 'a2', 'refreshToken': 'r2'});
    };
    final (phone1, _) = await phone(server);
    valid = false;
    server.requests.clear();
    final moly = phone1.read(molyProvider.notifier);
    await Future.wait([moly.refresh(), moly.refresh(), moly.refresh()]);
    expect(server.to('POST /auth/refresh'), hasLength(1));
    expect(phone1.read(molyProvider).phase, Phase.paired);
  });

  test('a server hiccup while renewing the session does not sign anyone out', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson());
    final (phone1, _) = await phone(server);
    server.routes['GET /pair'] = (_) => (401, {'code': 'SESSION_EXPIRED'});
    server.routes['POST /auth/refresh'] = (_) => (503, {'code': 'INTERNAL_ERROR'});
    await phone1.read(molyProvider.notifier).refresh();
    expect(phone1.read(molyProvider).phase, Phase.paired);
    expect(phone1.read(molyProvider).offline, isTrue);
  });

  test('a session ended on the server signs out and clears the widget', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson());
    final (phone1, widget) = await phone(server);
    server.routes['GET /pair'] = (_) => (401, {'code': 'SESSION_EXPIRED'});
    server.routes['POST /auth/refresh'] = (_) => (401, {'code': 'SESSION_EXPIRED'});
    await phone1.read(molyProvider.notifier).refresh();
    expect(phone1.read(molyProvider).phase, Phase.signedOut);
    expect(widget.cleared, isTrue);
  });

  test('exploring stays in memory: nothing is sent, stored or put on the widget', () async {
    server.routes['GET /pair'] = (_) => (404, {'code': 'NOT_PAIRED'});
    final (phone1, widget) = await phone(server);
    final moly = phone1.read(molyProvider.notifier);
    final late = moly.refresh(); // its "not paired" must not throw anyone out of exploring
    moly.explore();
    await late;
    expect(phone1.read(molyProvider).phase, Phase.exploring);

    server.requests.clear();
    await moly.share(StatusKind.busy);
    final busy = phone1.read(molyProvider).pair!.me.status!;
    expect(busy.kind, StatusKind.busy, reason: 'previewed on this phone');
    await moly.extend(busy, const Duration(minutes: 15));
    final longer = phone1.read(molyProvider).pair!.me.status!;
    expect(longer.expiresAt.difference(busy.expiresAt), const Duration(minutes: 15));
    expect(longer.createdAt, busy.createdAt);
    expect(phone1.read(molyProvider).pair!.togetherSince, isNotNull, reason: 'shows what it looks like');
    await expectLater(moly.setAnniversary(DateTime.utc(2025, 5, 5)), failsWith('NEEDS_PARTNER'));
    await moly.send(GestureKind.hug);
    await expectLater(moly.setPaused(true), failsWith('NEEDS_PARTNER'));
    await moly.clearStatus();
    moly.nextSample();
    await moly.disconnect();
    await moly.refresh();
    expect(phone1.read(molyProvider).phase, Phase.exploring);
    expect(phone1.read(molyProvider).pair!.me.status, isNull);
    expect(server.requests, isEmpty);
    expect(widget.shown, isNull);
    expect(await phone1.read(vaultProvider).cachedPair, isNull);

    server.routes['PUT /me/character'] = (_) => (200, {...profileJson, 'nickname': 'Kim'});
    await moly.saveCharacter('Kim', Look(look));
    expect(phone1.read(molyProvider).pair!.me.nickname, 'Kim', reason: 'editing the character works without a partner');
    expect(phone1.read(molyProvider).phase, Phase.exploring);

    moly.leavePreview();
    await settle();
    expect(phone1.read(molyProvider).phase, Phase.unpaired);
    expect(phone1.read(molyProvider).pair, isNull);
  });

  test('a new end is sent with the version on screen, and an old end no longer counts', () async {
    server.routes['GET /pair'] = (_) => (
      200,
      pairJson(
        mine: statusJson('IN_MEETING', left: const Duration(milliseconds: 400), version: 7),
        kinds: ['IN_MEETING'],
      ),
    );
    final (phone1, _) = await phone(server);
    final before = phone1.read(molyProvider).pair!;
    expect(before.canChangeEnd, isTrue);
    server.routes['PATCH /pair/status'] = (_) =>
        (200, pairJson(revision: 2, mine: statusJson('IN_MEETING', version: 8), kinds: ['IN_MEETING']));
    await phone1.read(molyProvider.notifier).extend(before.me.status!, const Duration(minutes: 15));
    expect(server.to('PATCH /pair/status').single.data, {
      'pairId': 'pair-1',
      'extendMinutes': 15,
      'expectedVersion': 7,
    });
    await Future<void>.delayed(const Duration(milliseconds: 600)); // past the first end
    expect(phone1.read(molyProvider).pair!.me.status!.version, 8);

    server.routes['DELETE /pair/status'] = (_) => (200, pairJson(revision: 3, kinds: ['IN_MEETING']));
    await phone1.read(molyProvider.notifier).clearStatus();
    expect(server.to('DELETE /pair/status').single.queryParameters, {'pairId': 'pair-1', 'expectedVersion': '8'});
  });

  test('an end in the past or more than a day after sharing never leaves this phone', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson(mine: statusJson('IN_MEETING'), kinds: ['IN_MEETING']));
    final (phone1, _) = await phone(server);
    final status = phone1.read(molyProvider).pair!.me.status!;
    final moly = phone1.read(molyProvider.notifier);
    await expectLater(
      moly.changeEnd(status, DateTime.now().subtract(const Duration(minutes: 1))),
      failsWith('END_PASSED'),
    );
    await expectLater(
      moly.changeEnd(status, status.createdAt.add(const Duration(hours: 24, minutes: 1))),
      failsWith('LIMIT_REACHED'),
    );
    expect(server.to('PATCH /pair/status'), isEmpty);
  });

  test('a server from before the new moments offers only the first five and no new end', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson());
    final (phone1, _) = await phone(server);
    expect(phone1.read(molyProvider).pair!.kinds, StatusKind.first);
    expect(phone1.read(molyProvider).pair!.canChangeEnd, isFalse);
  });

  test('own moments survive being stored, and keep their place when they are changed', () async {
    const tea = OwnMoment('Tea', '🫖');
    const walk = OwnMoment('Walk', 'onway');
    server.routes['GET /pair'] = (_) => (200, pairJson(kinds: ['AWAKE', 'OWN']));
    final (container, _) = await phone(server);
    Appearance now() => container.read(appearanceProvider);
    final looks = container.read(appearanceProvider.notifier);
    await looks.keepOwn(tea);
    await looks.keepOwn(walk);
    await looks.keepOwn(tea);
    expect(now().own, [tea, walk], reason: 'once each');
    expect(now().favorites, Appearance.standardFavorites, reason: 'Home stays as it is');
    await looks.save(now().copyWith(favorites: [StatusKind.awake, tea, walk], minutes: {tea: 20}));
    const chai = OwnMoment('Chai', '☕');
    await looks.keepOwn(chai, before: tea);
    expect(now().own, [chai, walk]);
    expect(now().favorites, [StatusKind.awake, chai, walk]);
    expect(now().usual(chai), const Duration(minutes: 20));
    expect('${Appearance.fromJson(now().toJson()).toJson()}', '${now().toJson()}');
    await looks.dropOwn(chai);
    expect(now().own, [walk]);
    expect(now().favorites, [StatusKind.awake, walk]);
    expect(now().minutes, isEmpty);
    expect(
      Appearance.fromJson({
        'version': 2,
        'favorites': [chai.id, 'AWAKE'],
      }).favorites,
      [StatusKind.awake],
      reason: 'deleted elsewhere',
    );
  });

  test('a hug that was put away stays away, also after a new start, and the next one is shown', () async {
    Json hug(String id) => {...statusJson('HUG'), 'id': id};
    server.routes['GET /pair'] = (_) => (200, pairJson(reaction: hug('g1')));
    final (phone1, widget) = await phone(server);
    final moly = phone1.read(molyProvider.notifier);
    await moly.putAway(phone1.read(molyProvider).pair!.gesture!);
    expect(phone1.read(molyProvider).pair!.gesture, isNull);
    expect(widget.changes, contains(('put away', 'g1')));
    server.routes['GET /pair'] = (_) => (200, pairJson(revision: 2, reaction: hug('g1')));
    await moly.refresh();
    expect(phone1.read(molyProvider).pair!.gesture, isNull, reason: 'the server still sends it');
    expect(await phone1.read(vaultProvider).putAway, 'g1');
    final (phone2, _) = await phone(server, stored: {'put-away': 'g1'});
    expect(phone2.read(molyProvider).pair!.gesture, isNull);
    server.routes['GET /pair'] = (_) => (200, pairJson(revision: 3, reaction: hug('g2')));
    await phone2.read(molyProvider.notifier).refresh();
    expect(phone2.read(molyProvider).pair!.gesture!.id, 'g2');
    expect(
      server.requests.where((r) => r.method != 'GET' && r.path.contains('pair')),
      isEmpty,
      reason: 'nobody is told',
    );
  });

  test('a moment of one’s own goes out with its name and sign, and comes in with them', () async {
    const own = OwnMoment('Cooking', '🍳');
    server.routes['GET /pair'] = (_) => (200, pairJson(kinds: ['AWAKE', 'OWN'], theirs: sharedJson(own)));
    server.routes['PUT /pair/status'] = (_) =>
        (200, pairJson(revision: 2, mine: sharedJson(own), kinds: ['AWAKE', 'OWN']));
    final (phone1, _) = await phone(server);
    final pair = phone1.read(molyProvider).pair!;
    expect(pair.kinds, [StatusKind.awake]);
    expect(pair.takesOwn, isTrue);
    expect(pair.partner.status!.kind, own);
    await phone1.read(molyProvider.notifier).share(own, duration: const Duration(minutes: 20));
    final sent = server.to('PUT /pair/status').single.data as Json;
    expect((sent['kind'], sent['title'], sent['sign'], sent['durationMinutes']), ('OWN', 'Cooking', '🍳', 20));
    expect(phone1.read(molyProvider).pair!.me.status!.kind, own);
    await phone1.read(molyProvider.notifier).share(StatusKind.awake);
    expect(server.to('PUT /pair/status').last.data as Json, isNot(contains('title')));
  });

  group('without an account', () {
    test('looking around works offline and never leaves this phone', () async {
      final (guest, widget) = await phone(server, signedIn: false);
      final moly = guest.read(molyProvider.notifier);
      expect(guest.read(molyProvider).phase, Phase.signedOut);
      await moly.enterPreview();
      expect(guest.read(molyProvider).phase, Phase.guest);
      expect(guest.read(molyProvider).pair!.partner.status, isNotNull);

      await moly.share(StatusKind.inMeeting, duration: const Duration(minutes: 30));
      await moly.send(GestureKind.hug);
      await moly.saveCharacter('Kim', Look(look));
      moly.nextSample();
      await moly.refresh();
      await moly.clearStatus();
      expect(guest.read(molyProvider).pair!.me.nickname, 'Kim');
      expect(guest.read(accessProvider).level, PlanLevel.fond);
      guest.read(widgetDisplayProvider);
      await guest.read(appearanceProvider.notifier).save(const Appearance(style: Style(light: 'sage')));
      await settle();
      expect(server.requests, isEmpty);
      expect(widget.shown, isNull);
      expect(widget.changes, isEmpty);
      expect(await guest.read(vaultProvider).cachedPair, isNull);
      expect(await guest.read(vaultProvider).cachedProfile, isNull);

      await moly.resetPreview();
      expect(guest.read(molyProvider).pair!.me.nickname, '');
      moly.leavePreview();
      expect(guest.read(molyProvider).phase, Phase.signedOut);
    });

    test('signing in keeps the real character, and a lost answer leaves the preview as it was', () async {
      final (guest, _) = await phone(server, signedIn: false);
      final moly = guest.read(molyProvider.notifier);
      await moly.enterPreview();
      await moly.saveCharacter('Preview me', Look({...look, 'base': 'kit'}));

      server.routes['POST /auth/verify'] = (_) => (422, {'code': 'CODE_INVALID'});
      await expectLater(moly.verify('robin@example.com', '000000'), failsWith('CODE_INVALID'));
      expect(guest.read(molyProvider).phase, Phase.guest);

      server.routes['POST /auth/verify'] = (_) => (200, {'accessToken': 'a', 'refreshToken': 'r'});
      final me = server.routes.remove('GET /me')!;
      await expectLater(moly.verify('robin@example.com', '123456'), failsWith(ApiFailure.offline));
      expect(guest.read(molyProvider).phase, Phase.guest);
      expect(guest.read(molyProvider).pair!.me.nickname, 'Preview me');

      server.routes['GET /me'] = me;
      server.routes['GET /pair'] = (_) => (404, {'code': 'NOT_PAIRED'});
      await moly.verify('robin@example.com', '123456');
      expect(server.to('POST /auth/verify'), hasLength(2), reason: 'the code was used up by the second try');
      expect(guest.read(molyProvider).phase, Phase.unpaired);
      expect(guest.read(molyProvider).profile!.nickname, 'Robin');
      expect(server.to('PUT /me/character'), isEmpty);
      expect(server.to('PUT /pair/status'), isEmpty);
      expect((await moly.guestCharacter)!.nickname, 'Preview me');
    });

    test('the sample partner is never worked out from who someone is', () async {
      final (guest, _) = await phone(server, signedIn: false);
      final moly = guest.read(molyProvider.notifier);
      await moly.enterPreview();
      (String?, String?) who() {
        final pair = guest.read(molyProvider).pair!;
        return (pair.me.look.choices['base'], pair.partner.look.choices['base']);
      }

      for (final theirs in ['bun', 'kit']) {
        moly.chooseSample(theirs);
        for (final mine in ['bun', 'kit']) {
          await moly.saveCharacter('Kim', Look({...look, 'base': mine}));
          expect(who(), (mine, theirs));
          moly.nextSample();
          expect(who(), (mine, theirs));
        }
      }
      // It is kept for the next time.
      moly.chooseSample('bun');
      await moly.saveCharacter('Kim', Look(look));
      expect((await guest.read(vaultProvider).guest)!['partner'], 'bun');
    });

    test('a real partner looks the way they chose, whoever both are', () async {
      for (final mine in ['bun', 'kit']) {
        for (final theirs in ['bun', 'kit']) {
          final json = pairJson();
          (json['me'] as Map)['look'] = {...look, 'base': mine};
          (json['partner'] as Map)['look'] = {...look, 'base': theirs};
          server.routes['GET /pair'] = (_) => (200, json);
          final (phone1, _) = await phone(server);
          final pair = phone1.read(molyProvider).pair!;
          expect((pair.me.look.choices['base'], pair.partner.look.choices['base']), (mine, theirs));
        }
      }
    });

    test('continues where someone stopped looking around', () async {
      final guest = jsonEncode({'nickname': 'Kim', 'look': look, 'inside': true});
      final (phone1, _) = await phone(server, signedIn: false, stored: {'guest': guest});
      expect(phone1.read(molyProvider).phase, Phase.guest);
      expect(phone1.read(molyProvider).profile!.nickname, 'Kim');
    });
  });

  test('which terms a new account agreed to is kept with its date, until it leaves this phone', () async {
    final (phone1, _) = await phone(server, signedIn: false);
    final moly = phone1.read(molyProvider.notifier);
    final vault = phone1.read(vaultProvider);
    server.routes['POST /auth/code'] = (_) => (202, null);
    server.routes['POST /auth/verify'] = (_) => (200, {'accessToken': 'a', 'refreshToken': 'r'});
    server.routes['GET /me'] = (_) => (200, {'id': 'u1', 'nickname': null, 'look': null, 'lookRevision': 0});
    server.routes['POST /auth/logout'] = (_) => (204, null);

    await moly.verify('robin@example.com', '123456', agreed: true);
    expect(phone1.read(molyProvider).phase, Phase.needsCharacter);
    expect(phone1.read(molyProvider).agreed, isTrue);
    final kept = (await vault.agreement)!;
    expect(kept['version'], Legal.version);
    expect(DateTime.now().difference(DateTime.parse(kept['at'] as String)).inMinutes, 0);

    // With a name the account is complete. Once, the page for its character comes next.
    server.routes['PUT /me/character'] = (request) =>
        (200, {'id': 'u1', 'nickname': request.data['nickname'], 'look': request.data['look'], 'lookRevision': 1});
    server.routes['GET /pair'] = (_) => (404, {'code': 'NOT_PAIRED'});
    await moly.saveCharacter('Robin', Look(look));
    expect(phone1.read(molyProvider).phase, Phase.unpaired);
    expect(phone1.read(molyProvider).fresh, isTrue);
    await moly.saveCharacter('Robin', Look({...look, 'base': 'kit'}));
    expect(phone1.read(molyProvider).fresh, isFalse);

    await moly.logOut();
    expect(await vault.agreement, isNull);
    await moly.requestCode('kim@example.com');
    await moly.verify('kim@example.com', '123456');
    expect(phone1.read(molyProvider).phase, Phase.needsCharacter);
    expect(phone1.read(molyProvider).agreed, isFalse, reason: 'someone else agreed, not Kim');
  });

  test('deleting the account clears this phone, a wrong code changes nothing', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson());
    final (phone1, widget) = await phone(server);
    final moly = phone1.read(molyProvider.notifier);
    server.routes['DELETE /me'] = (_) => (422, {'code': 'CODE_INVALID'});
    await expectLater(moly.deleteAccount('000000'), failsWith('CODE_INVALID'));
    expect(phone1.read(molyProvider).phase, Phase.paired);

    server.routes['DELETE /me'] = (request) =>
        request.data['code'] == '123456' ? (200, {'eraseAfter': '2027-01-05T14:00:00Z'}) : null;
    await moly.deleteAccount('123456');
    expect(phone1.read(molyProvider).phase, Phase.signedOut);
    expect(widget.cleared, isTrue);
    expect(await phone1.read(vaultProvider).refreshToken, isNull);

    server.routes['POST /auth/verify'] = (_) =>
        (200, {'accessToken': 'a', 'refreshToken': 'r', 'deletionCancelled': true});
    server.routes['GET /pair'] = (_) => (404, {'code': 'NOT_PAIRED'});
    expect(await moly.verify('kim@example.com', '123456'), isTrue);
    expect(phone1.read(molyProvider).phase, Phase.unpaired);
  });
}
