import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:moly/core/model/models.dart';
import 'package:moly/core/network/api_client.dart';
import 'package:moly/core/state/moly_controller.dart';
import 'package:moly/core/storage/vault.dart';

import 'fakes.dart';

void main() {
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

  test('a lost answer is asked for once more with the same key, then reported', () async {
    server.routes['GET /pair'] = (_) => (200, pairJson());
    final (phone1, _) = await phone(server);
    await expectLater(phone1.read(molyProvider.notifier).share(StatusKind.awake), failsWith(ApiFailure.offline));
    final sent = server.to('PUT /pair/status').toList();
    expect(sent, hasLength(2));
    expect(sent[0].headers['Idempotency-Key'], sent[1].headers['Idempotency-Key']);
    expect(phone1.read(molyProvider).pair!.me.status, isNull, reason: 'nothing may look shared when it was not');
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
    await expectLater(moly.share(StatusKind.busy), failsWith('NEEDS_PARTNER'));
    expect(phone1.read(molyProvider).pair!.me.status!.kind, StatusKind.busy, reason: 'previewed on this phone');
    await expectLater(moly.send(GestureKind.hug), failsWith('NEEDS_PARTNER'));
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

    moly.stopExploring();
    await settle();
    expect(phone1.read(molyProvider).phase, Phase.unpaired);
    expect(phone1.read(molyProvider).pair, isNull);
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
