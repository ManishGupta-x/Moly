import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/models.dart';
import '../network/api_client.dart';
import '../platform/widget_bridge.dart';
import '../storage/vault.dart';

enum Phase {
  loading,
  signedOut,
  needsCharacter,
  unpaired,

  /// Looking around the whole app with a sample partner. [MolyState.pair] is made up and never leaves memory.
  exploring,
  paired,
}

@immutable
class MolyState {
  const MolyState({
    this.phase = Phase.loading,
    this.profile,
    this.pair,
    this.syncedAt,
    this.offline = false,
    this.justPaired = false,
    this.disconnectPending = false,
  });

  final Phase phase;
  final Profile? profile;

  /// Expired moments are already removed.
  final Pair? pair;

  /// When the server last answered. Shown whenever [offline] is true.
  final DateTime? syncedAt;
  final bool offline;
  final bool justPaired;
  final bool disconnectPending;

  MolyState copyWith({
    Phase? phase,
    Profile? profile,
    Pair? pair,
    DateTime? syncedAt,
    bool? offline,
    bool? justPaired,
  }) => MolyState(
    phase: phase ?? this.phase,
    profile: profile ?? this.profile,
    pair: pair ?? this.pair,
    syncedAt: syncedAt ?? this.syncedAt,
    offline: offline ?? this.offline,
    justPaired: justPaired ?? this.justPaired,
    disconnectPending: disconnectPending,
  );
}

/// Who is signed in, who they are paired with and what both share right now. The server is always right:
/// every write answers with the whole pair, and older revisions are ignored.
class MolyController extends Notifier<MolyState> {
  late final Vault _vault = ref.read(vaultProvider);
  late final ApiClient _api = ref.read(apiProvider);
  late final WidgetBridge _widget = ref.read(widgetBridgeProvider);

  /// Rises when the account or pair on this phone changes, so late answers for the old one are dropped.
  int _generation = 0;
  Duration _serverAhead = Duration.zero;
  Pair? _latest;
  Timer? _expiry;
  Timer? _poll;

  /// The pair whose widget token this run of the app has already renewed.
  String? _widgetTokenFor;

  /// Without a push provider an open app has to ask. Stops as soon as the app leaves the foreground.
  static const _pollEvery = Duration(seconds: 20);

  @override
  MolyState build() {
    final lifecycle = AppLifecycleListener(
      onResume: () {
        _startPolling();
        unawaited(refresh());
      },
      onPause: () => _poll?.cancel(),
    );
    ref.onDispose(() {
      lifecycle.dispose();
      _expiry?.cancel();
      _poll?.cancel();
    });
    unawaited(_start());
    return const MolyState();
  }

  Future<void> _start() async {
    if (await _vault.refreshToken == null) {
      state = const MolyState(phase: Phase.signedOut);
      return;
    }
    // Show the last known state straight away. refresh() corrects it.
    final profile = await _vault.cachedProfile;
    final pair = await _vault.cachedPair;
    if (profile != null && pair != null) {
      state = MolyState(phase: Phase.paired, profile: Profile.fromJson(profile), offline: true);
      _accept(Pair.fromJson(pair), fresh: false);
    } else if (profile != null) {
      state = MolyState(
        phase: Phase.unpaired,
        profile: Profile.fromJson(profile),
        offline: true,
        disconnectPending: await _vault.pendingDisconnect != null,
      );
    }
    await refresh();
    _startPolling();
  }

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(_pollEvery, (_) {
      if (state.phase == Phase.paired || state.disconnectPending) unawaited(refresh());
    });
  }

  // --- account --------------------------------------------------------------

  Future<void> requestCode(String email) => _api.call('POST', '/auth/code', body: {'email': email}, signedIn: false);

  /// True when this sign-in kept an account that was about to be erased.
  Future<bool> verify(String email, String code) async {
    final tokens = await _api.call('POST', '/auth/verify', body: {'email': email, 'code': code}, signedIn: false);
    await _vault.saveTokens(tokens);
    await refresh();
    _startPolling();
    return tokens['deletionCancelled'] == true;
  }

  Future<void> saveCharacter(String nickname, Look look) async {
    final json = await _api.call('PUT', '/me/character', body: {'nickname': nickname, 'look': look.choices});
    await _vault.cacheProfile(json);
    state = state.copyWith(profile: Profile.fromJson(json), phase: state.pair == null ? Phase.unpaired : null);
    if (state.phase == Phase.exploring) _showSample();
    await refresh();
  }

  Future<void> logOut() async {
    try {
      await _retryDisconnect();
      await _api.call('POST', '/auth/logout');
    } on ApiFailure {
      // Signing out must work offline. The server session then ends by expiry, and an unfinished
      // disconnection stays noted for the next sign-in.
    }
    await _forgetEverything();
  }

  Future<void> requestDeletionCode() => _api.call('POST', '/me/deletion-code');

  /// Ends the pairing and every session at once. Signing in again within a week keeps the account.
  Future<void> deleteAccount(String code) async {
    try {
      await _api.call('DELETE', '/me', body: {'code': code});
    } on ApiFailure catch (failure) {
      // Also the answer to a repeat after a lost success.
      if (failure.code == 'SESSION_EXPIRED') await _forgetEverything();
      rethrow;
    }
    await _forgetEverything();
  }

  // --- pair -----------------------------------------------------------------

  /// Fetches the truth. Never throws: failures show up as [MolyState.offline].
  Future<void> refresh() async {
    if (state.phase == Phase.exploring) return; // "not paired" would end it, and leaving asks again
    final generation = _generation;
    try {
      await _retryDisconnect();
      if (state.profile == null) {
        final json = await _api.call('GET', '/me');
        if (generation != _generation) return;
        final profile = Profile.fromJson(json);
        if (profile == null) {
          state = MolyState(phase: Phase.needsCharacter, syncedAt: DateTime.now());
          return;
        }
        await _vault.cacheProfile(json);
        state = state.copyWith(profile: profile);
      }
      final pair = Pair.fromJson(await _api.call('GET', '/pair'));
      if (generation == _generation) _accept(pair);
    } on ApiFailure catch (failure) {
      if (generation != _generation) return;
      await _handle(failure);
      // Whatever went wrong, what is on screen wasn't confirmed just now.
      if (generation == _generation) state = state.copyWith(offline: true);
    }
  }

  Future<void> share(StatusKind kind, {Duration? duration}) {
    // Exploring shows the pose here, then _write says that it went nowhere.
    if (state.phase == Phase.exploring) _showSample(mine: _sampleStatus(kind, duration));
    return _write(
      'PUT',
      '/pair/status',
      (pair) => {
        'kind': kind.wire,
        'durationMinutes': (duration ?? kind.usual).inMinutes,
        'expectedVersion': pair.myStatusVersion,
      },
    );
  }

  Future<void> clearStatus() async {
    if (state.phase == Phase.exploring) return _showSample(clearMine: true);
    await _write('DELETE', '/pair/status', null);
  }

  Future<void> send(GestureKind kind) => _write('POST', '/pair/interactions', (pair) {
    // "Free now" answers a call window, so it must not arrive after the window has closed.
    final answered = pair.partner.status;
    final contextual = kind == GestureKind.freeNow && answered?.kind == StatusKind.freeForCall;
    return {'kind': kind.wire, if (contextual) 'replyToVersion': answered!.version};
  });

  Future<void> setPaused(bool paused) => _write('PUT', '/pair/sharing', (_) => {'paused': paused});

  void celebrated() => state = state.copyWith(justPaired: false);

  /// Called when an invite reports that both people confirmed.
  Future<void> paired() async {
    await refresh();
    if (state.phase == Phase.paired) state = state.copyWith(justPaired: true);
  }

  /// This phone forgets the partner at once, even offline. The server is told as soon as it can be reached while
  /// the app is open.
  Future<void> disconnect() async {
    final pair = _latest;
    if (pair == null) return;
    await _vault.savePendingDisconnect(pair.id);
    await _forgetPair();
    await refresh();
  }

  Future<void> _retryDisconnect() async {
    final pairId = await _vault.pendingDisconnect;
    if (pairId == null) return;
    try {
      await _api.call('DELETE', '/pair', query: {'pairId': pairId});
    } on ApiFailure catch (failure) {
      // Either way that pair is over.
      if (!const {'NOT_PAIRED', 'PAIR_CHANGED'}.contains(failure.code)) rethrow;
    }
    await _vault.savePendingDisconnect(null);
    state = MolyState(phase: state.phase, profile: state.profile, syncedAt: state.syncedAt);
  }

  /// Sends one change. After a lost answer it asks once more with the same key, then gives up visibly:
  /// a moment is never delivered later than the person thinks.
  Future<void> _write(String method, String path, Json Function(Pair pair)? body) async {
    if (state.phase == Phase.exploring) throw const ApiFailure(ApiFailure.needsPartner);
    final generation = _generation;
    final pair = _latest;
    if (pair == null) return;
    final key = ApiClient.newKey();
    Future<Json> send() => _api.call(
      method,
      path,
      key: key,
      body: body == null ? null : {'pairId': pair.id, ...body(pair)},
      query: body == null ? {'pairId': pair.id} : null,
    );
    try {
      Json json;
      try {
        json = await send();
      } on ApiFailure catch (failure) {
        if (failure.code != ApiFailure.offline) rethrow;
        json = await send();
      }
      if (generation == _generation) _accept(Pair.fromJson(json));
    } on ApiFailure catch (failure) {
      if (generation == _generation) {
        await _handle(failure);
        if (const {'STATUS_CHANGED', 'MOMENT_PASSED', 'PAIR_CHANGED'}.contains(failure.code)) await refresh();
      }
      rethrow;
    }
  }

  // --- exploring --------------------------------------------------------------

  /// What the sample partner shows, one after another.
  static const _samples = [
    (StatusKind.missingYou, null),
    (StatusKind.awake, GestureKind.hug),
    (StatusKind.freeForCall, null),
    (StatusKind.sleeping, null),
    (StatusKind.busy, GestureKind.kiss),
  ];
  int _sample = 0;

  /// Opens the whole app without a partner. Nothing here reaches the server, the storage or the widget.
  void explore() {
    if (state.phase != Phase.unpaired || state.profile == null) return;
    _generation++; // an answer that is still on its way must not end it
    _sample = 0;
    _showSample();
  }

  void nextSample() {
    _sample = (_sample + 1) % _samples.length;
    _showSample();
  }

  void stopExploring() {
    if (state.phase != Phase.exploring) return;
    state = MolyState(phase: Phase.unpaired, profile: state.profile, syncedAt: state.syncedAt);
    unawaited(refresh());
  }

  Status _sampleStatus(StatusKind kind, [Duration? duration]) {
    final now = DateTime.now();
    return Status(kind: kind, createdAt: now, expiresAt: now.add(duration ?? kind.usual), version: 0);
  }

  void _showSample({Status? mine, bool clearMine = false}) {
    final me = state.profile!;
    final (theirs, gesture) = _samples[_sample];
    final now = DateTime.now();
    state = MolyState(
      phase: Phase.exploring,
      profile: me,
      syncedAt: state.syncedAt,
      pair: Pair(
        id: 'sample',
        revision: 0,
        serverTime: now,
        me: Person(nickname: me.nickname, look: me.look, status: clearMine ? null : mine ?? state.pair?.me.status),
        partner: Person(
          nickname: 'Juno',
          look: Look({
            // The character you didn't pick.
            'base': me.look.choices['base'] == 'bun' ? 'kit' : 'bun',
            'skin': 'honey',
            'hairColor': 'chestnut',
            'outfitColor': 'pink',
          }),
          status: _sampleStatus(theirs),
        ),
        myStatusVersion: 0,
        paused: false,
        gesture: gesture == null
            ? null
            : Gesture(
                id: 'sample-$_sample',
                kind: gesture,
                createdAt: now,
                expiresAt: now.add(const Duration(hours: 1)),
              ),
        raw: const {},
      ),
    );
  }

  void _accept(Pair pair, {bool fresh = true}) {
    final before = _latest;
    if (before != null && before.id == pair.id && pair.revision < before.revision) return;
    _latest = pair;
    if (fresh) {
      _serverAhead = pair.serverTime.difference(DateTime.now());
      unawaited(_vault.cachePair(pair.raw));
      if (before?.id != pair.id || before?.revision != pair.revision) unawaited(_widget.show(pair));
      if (_widgetTokenFor != pair.id) unawaited(_renewWidgetToken(pair.id));
    }
    state = state.copyWith(
      phase: Phase.paired,
      profile: Profile(nickname: pair.me.nickname, look: pair.me.look),
      offline: !fresh,
      syncedAt: fresh ? DateTime.now() : pair.serverTime.toLocal(),
    );
    _showUnexpired();
  }

  void _showUnexpired() {
    final now = DateTime.now().add(_serverAhead);
    final current = _latest!.at(now);
    state = state.copyWith(pair: current);
    _expiry?.cancel();
    final next = current.nextExpiry;
    if (next != null) _expiry = Timer(next.difference(now) + const Duration(milliseconds: 50), _showUnexpired);
  }

  Future<void> _handle(ApiFailure failure) async {
    switch (failure.code) {
      case ApiFailure.offline:
        state = state.copyWith(offline: true);
      case 'SESSION_EXPIRED':
        await _forgetEverything();
      case 'NOT_PAIRED' || 'PAIR_CHANGED':
        await _forgetPair();
    }
  }

  Future<void> _forgetPair() async {
    _generation++;
    _latest = null;
    _widgetTokenFor = null;
    _expiry?.cancel();
    final pending = await _vault.pendingDisconnect != null;
    state = MolyState(
      phase: Phase.unpaired,
      profile: state.profile,
      syncedAt: DateTime.now(),
      disconnectPending: pending,
    );
    await _vault.cachePair(null);
    // Without a token the widget can't fetch the partner again while the server still has the pair.
    await _widget.clear();
  }

  Future<void> _forgetEverything() async {
    _generation++;
    _latest = null;
    _widgetTokenFor = null;
    _expiry?.cancel();
    _poll?.cancel();
    state = const MolyState(phase: Phase.signedOut);
    await _vault.clear();
    await _widget.clear();
  }

  Future<void> _renewWidgetToken(String pairId) async {
    final generation = _generation;
    _widgetTokenFor = pairId;
    try {
      final json = await _api.call('POST', '/me/widget-token');
      if (generation == _generation) await _widget.saveToken(json['token'] as String);
    } on ApiFailure {
      // The next refresh tries again. Until then the widget keeps its old token.
      if (generation == _generation) _widgetTokenFor = null;
    }
  }

  // --- invites (shown by one screen, so they don't live in the app state) ----

  Future<Json> createInvite() async {
    await _retryDisconnect(); // the server allows one pair at a time
    return _api.call('POST', '/invites');
  }

  Future<Invite> claimInvite(String code) async {
    await _retryDisconnect();
    return Invite.fromJson(await _api.call('POST', '/invites/claim', body: {'code': code}));
  }

  Future<Invite> invite(String id) async => Invite.fromJson(await _api.call('GET', '/invites/$id'));
  Future<Invite?> currentInvite() async {
    final json = await _api.call('GET', '/invites/current');
    return json.isEmpty ? null : Invite.fromJson(json);
  }

  Future<Invite> confirmInvite(String id) async =>
      Invite.fromJson(await _api.call('POST', '/invites/$id/confirm', body: {'consent': true}));
  Future<void> closeInvite(String id) => _api.call('DELETE', '/invites/$id');
}

final molyProvider = NotifierProvider<MolyController, MolyState>(MolyController.new);
