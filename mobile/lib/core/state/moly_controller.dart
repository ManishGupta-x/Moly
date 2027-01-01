import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../legal.dart';
import '../character_art.dart';
import '../model/models.dart';
import '../network/api_client.dart';
import '../platform/widget_bridge.dart';
import '../storage/vault.dart';

enum Phase {
  loading,
  signedOut,

  /// Looking around without an account. Everything stays on this phone, the server is never asked.
  guest,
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
    this.agreed = false,
    this.fresh = false,
    this.serverAhead = Duration.zero,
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

  /// Whether a new account has agreed to the terms. Only looked up while its character is missing.
  final bool agreed;

  /// The account was created a moment ago. Before anything else comes the page for its character.
  final bool fresh;

  /// How far the server's clock is ahead of this phone's.
  final Duration serverAhead;

  /// The partner is made up and nothing leaves this phone.
  bool get previewing => phase == Phase.guest || phase == Phase.exploring;

  /// Now, by the clock that wrote [pair].
  DateTime get now => DateTime.now().add(serverAhead);

  MolyState copyWith({
    Phase? phase,
    Profile? profile,
    Pair? pair,
    DateTime? syncedAt,
    bool? offline,
    bool? justPaired,
    bool? fresh,
    Duration? serverAhead,
  }) => MolyState(
    phase: phase ?? this.phase,
    profile: profile ?? this.profile,
    pair: pair ?? this.pair,
    syncedAt: syncedAt ?? this.syncedAt,
    offline: offline ?? this.offline,
    justPaired: justPaired ?? this.justPaired,
    disconnectPending: disconnectPending,
    agreed: agreed,
    fresh: fresh ?? this.fresh,
    serverAhead: serverAhead ?? this.serverAhead,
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
  Pair? _latest;

  /// [_latest] is what this phone remembered from last time, maybe with an older version of Moly.
  bool _remembered = false;
  Timer? _expiry;
  Timer? _poll;

  /// The gesture that was put away on this phone. The server still sends it until it runs out.
  String? _putAway;

  /// The pair whose widget token this run of the app has already renewed.
  String? _widgetTokenFor;

  /// The addresses for pushes that the server has. Apple may change them, so they are compared whenever the app returns.
  String? _toldAddresses;

  /// Pushes are a bonus: Apple drops some, and there may be none at all. So an open app also asks. Stops as soon as the
  /// app leaves the foreground.
  static const _pollEvery = Duration(seconds: 20);

  @override
  MolyState build() {
    final lifecycle = AppLifecycleListener(
      onResume: () {
        _watchExpiry();
        _startPolling();
        unawaited(refresh());
        if (state.phase == Phase.paired) unawaited(_tellAddresses());
      },
      onPause: () => _poll?.cancel(),
    );
    _widget.listen(
      onNews: () => unawaited(refresh()),
      onAddresses: () {
        if (state.phase == Phase.paired) unawaited(_tellAddresses());
      },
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
      final guest = await _vault.guest;
      state = const MolyState(phase: Phase.signedOut);
      if (guest?['inside'] == true) await enterPreview();
      return;
    }
    _putAway = await _vault.putAway;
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

  /// The server answers only after the mail server took the email, which can be slow.
  static const _mailing = Duration(seconds: 30);

  Future<void> requestCode(String email) async {
    // Only left over when a sign-in worked but its answer about the account never came. This may be someone else.
    await _vault.clear();
    await _api.call('POST', '/auth/code', body: {'email': email}, signedIn: false, patience: _mailing);
  }

  /// Keeps which terms were agreed to, and when.
  Future<void> agree() => _vault.saveAgreement(Legal.version, DateTime.now());

  /// True when this sign-in kept an account that was about to be erased. [agreed] when the terms were ticked before.
  Future<bool> verify(String email, String code, {bool agreed = false}) async {
    var kept = false;
    // A code works once. After a lost connection the second try only has to ask who this is.
    if (await _vault.refreshToken == null) {
      final tokens = await _api.call('POST', '/auth/verify', body: {'email': email, 'code': code}, signedIn: false);
      await _vault.saveTokens(tokens);
      kept = tokens['deletionCancelled'] == true;
    }
    if (agreed) await agree();
    // A preview ends here. Its made-up partner must not pass for a real account.
    final before = state;
    _generation++;
    _expiry?.cancel();
    state = const MolyState(phase: Phase.signedOut);
    await refresh();
    if (state.phase == Phase.signedOut) {
      state = before;
      throw const ApiFailure(ApiFailure.offline);
    }
    if (before.phase == Phase.guest) {
      final guest = before.profile!;
      await _vault.saveGuest({'nickname': guest.nickname, 'look': guest.look.choices, 'inside': false});
    }
    _startPolling();
    return kept;
  }

  Future<void> saveCharacter(String nickname, Look look) async {
    if (state.phase == Phase.guest) {
      state = state.copyWith(
        profile: Profile(nickname: nickname, look: look),
      );
      _showSample();
      return _saveGuest(inside: true);
    }
    final json = await _api.call('PUT', '/me/character', body: {'nickname': nickname, 'look': look.choices});
    await _vault.cacheProfile(json);
    state = state.copyWith(
      profile: Profile.fromJson(json),
      phase: state.pair == null ? Phase.unpaired : null,
      fresh: state.phase == Phase.needsCharacter,
    );
    if (state.phase == Phase.exploring) _showSample();
    await refresh();
  }

  /// Puts an avatar on, or takes off the one that is worn. Everything below it stays as the server has it, also when another
  /// phone changed it.
  Future<void> dress(String? avatar) async {
    final now = Profile.fromJson(await _api.call('GET', '/me'))!;
    await saveCharacter(now.nickname, avatar == null ? now.look.without('avatar') : now.look.with_('avatar', avatar));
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

  Future<void> requestDeletionCode() => _api.call('POST', '/me/deletion-code', patience: _mailing);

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
    if (state.previewing) return; // "not paired" would end it, and leaving asks again
    if (state.phase == Phase.signedOut && await _vault.refreshToken == null) return;
    final generation = _generation;
    try {
      await _retryDisconnect();
      if (state.profile == null) {
        final json = await _api.call('GET', '/me');
        if (generation != _generation) return;
        final profile = Profile.fromJson(json);
        if (profile == null) {
          final agreed = (await _vault.agreement)?['version'] == Legal.version;
          if (generation != _generation) return;
          state = MolyState(phase: Phase.needsCharacter, syncedAt: DateTime.now(), agreed: agreed);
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

  Future<void> share(Moment kind, {Duration? duration}) async {
    if (state.previewing) return _showSample(mine: _sampleStatus(kind, duration));
    await _write(
      'PUT',
      '/pair/status',
      (pair) => {
        'kind': kind.wire,
        if (kind case OwnMoment(:final title, :final sign)) ...{'title': title, 'sign': sign},
        'durationMinutes': (duration ?? kind.usual).inMinutes,
        'expectedVersion': pair.myStatusVersion,
      },
    );
  }

  /// Moves the end of what I'm sharing. When it was shared stays the same.
  Future<void> changeEnd(Status status, DateTime until) async {
    if (!until.isAfter(state.now)) throw const ApiFailure('END_PASSED');
    if (until.isAfter(status.createdAt.add(longestMoment))) throw const ApiFailure('LIMIT_REACHED');
    if (state.previewing) {
      return _showSample(
        mine: Status(kind: status.kind, createdAt: status.createdAt, expiresAt: until, version: status.version),
      );
    }
    await _write(
      'PATCH',
      '/pair/status',
      (_) => {'expiresAt': until.toUtc().toIso8601String(), 'expectedVersion': status.version},
    );
  }

  /// The server adds the time, so two quick taps or a lost answer can't add it twice by accident.
  Future<void> extend(Status status, Duration by) async {
    if (state.previewing) return changeEnd(status, status.expiresAt.add(by));
    await _write('PATCH', '/pair/status', (_) => {'extendMinutes': by.inMinutes, 'expectedVersion': status.version});
  }

  /// Ends exactly what is on screen, never something shared from another phone in the meantime.
  Future<void> clearStatus() async {
    if (state.previewing) return _showSample(clearMine: true);
    final version = state.pair?.me.status?.version;
    await _write('DELETE', '/pair/status', null, query: {'expectedVersion': ?version?.toString()});
  }

  Future<void> send(GestureKind kind) async {
    if (state.previewing) return;
    await _write('POST', '/pair/interactions', (pair) {
      // "Free now" answers a call window, so it must not arrive after the window has closed.
      final answered = pair.partner.status;
      final contextual = kind == GestureKind.freeNow && answered?.kind == StatusKind.freeForCall;
      return {'kind': kind.wire, if (contextual) 'replyToVersion': answered!.version};
    });
  }

  /// Seen, and out of the way, here and on the widgets of this phone. The partner isn't told.
  Future<void> putAway(Gesture gesture) async {
    if (state.pair case final pair?) state = state.copyWith(pair: pair.at(state.now, putAway: gesture.id));
    if (state.previewing) return;
    _putAway = gesture.id;
    await _vault.savePutAway(gesture.id);
    await _widget.putAway(gesture.id);
  }

  Future<void> setPaused(bool paused) => _write('PUT', '/pair/sharing', (_) => {'paused': paused});

  /// The day we count from, the same one for both of us. Null takes it away.
  Future<void> setAnniversary(DateTime? day) =>
      _write('PUT', '/pair/anniversary', (_) => {'date': day?.toIso8601String().substring(0, 10)});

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
  Future<void> _write(
    String method,
    String path,
    Json Function(Pair pair)? body, {
    Map<String, String> query = const {},
  }) async {
    if (state.previewing) throw const ApiFailure(ApiFailure.needsPartner);
    final generation = _generation;
    final pair = _latest;
    if (pair == null) return;
    final key = ApiClient.newKey();
    Future<Json> send() => _api.call(
      method,
      path,
      key: key,
      body: body == null ? null : {'pairId': pair.id, ...body(pair)},
      query: body == null ? {'pairId': pair.id, ...query} : null,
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

  // --- previews: before signing in, and before pairing ------------------------

  /// What the sample partner shows, one after another.
  static const _samples = [
    (StatusKind.missingYou, null),
    (StatusKind.inMeeting, GestureKind.hug),
    (StatusKind.freeForCall, null),
    (StatusKind.needHug, null),
    (StatusKind.sleeping, GestureKind.kiss),
    (StatusKind.studying, null),
    (StatusKind.awake, GestureKind.missYouToo),
  ];
  int _sample = 0;

  /// Straight into a sample home, also without a connection. Continues with the character tried last time.
  Future<void> enterPreview() async {
    final kept = await _vault.guest ?? const {};
    final draft = Profile.fromJson(kept);
    // You and the sample partner start as different characters, only to tell them apart. Both can be changed.
    final kit = {...(await CharacterManifest.instance).defaults.choices, 'base': 'kit', 'outfitColor': 'charcoal'};
    if (state.phase != Phase.signedOut || await _vault.refreshToken != null) return;
    _generation++;
    _sample = 0;
    _sampleBase = kept['partner'] as String? ?? _firstBase;
    state = MolyState(
      phase: Phase.guest,
      profile: draft ?? Profile(nickname: '', look: Look(kit)),
    );
    _showSample();
    await _saveGuest(inside: true);
  }

  Future<void> resetPreview() async {
    if (state.phase != Phase.guest) return;
    await _vault.saveGuest(null);
    state = const MolyState(phase: Phase.signedOut);
    await enterPreview();
  }

  Future<void> _saveGuest({required bool inside}) {
    final me = state.profile!;
    return _vault.saveGuest({
      'nickname': me.nickname,
      'look': me.look.choices,
      'partner': _sampleBase,
      'inside': inside,
    });
  }

  /// The character from the preview, as a suggestion for a new account.
  Future<Profile?> get guestCharacter async => Profile.fromJson(await _vault.guest ?? const {});

  /// Opens the whole app for someone who has no partner yet. Nothing here reaches the server, the storage or the widget.
  void explore() {
    if (state.phase != Phase.unpaired || state.profile == null) return;
    _generation++; // an answer that is still on its way must not end it
    _sample = 0;
    _showSample();
  }

  void nextSample() {
    if (!state.previewing) return;
    _sample = (_sample + 1) % _samples.length;
    _showSample();
  }

  /// Back to where the preview was opened.
  void leavePreview() {
    _expiry?.cancel();
    if (state.phase == Phase.guest) {
      _generation++;
      unawaited(_saveGuest(inside: false));
      state = const MolyState(phase: Phase.signedOut);
    }
    if (state.phase != Phase.exploring) return;
    state = MolyState(phase: Phase.unpaired, profile: state.profile, syncedAt: state.syncedAt);
    unawaited(refresh());
  }

  Status _sampleStatus(Moment kind, [Duration? duration]) {
    final now = DateTime.now();
    return Status(kind: kind, createdAt: now, expiresAt: now.add(duration ?? kind.usual), version: 0);
  }

  /// Who the sample partner is. Never worked out from who you are: that would be a guess about whom people love.
  String _sampleBase = _firstBase;
  static const _firstBase = 'bun';

  void chooseSample(String base) {
    if (!state.previewing || base == _sampleBase) return;
    _sampleBase = base;
    _showSample();
  }

  void _showSample({Status? mine, bool clearMine = false}) {
    final me = state.profile!;
    final (theirs, gesture) = _samples[_sample];
    final now = DateTime.now();
    final id = 'sample-$_sample';
    // My own changes don't make the partner's moment any newer.
    final before = state.pair?.id == id ? state.pair : null;
    state = MolyState(
      phase: state.phase == Phase.guest ? Phase.guest : Phase.exploring,
      profile: me,
      syncedAt: state.syncedAt,
      pair: Pair(
        id: id,
        revision: 0,
        serverTime: now,
        me: Person(nickname: me.nickname, look: me.look, status: clearMine ? null : mine ?? state.pair?.me.status),
        partner: Person(
          nickname: 'Juno',
          look: Look({'base': _sampleBase, 'skin': 'honey', 'hairColor': 'chestnut', 'outfitColor': 'pink'}),
          // Shared a moment ago, as it would be with a real partner.
          status: before != null
              ? before.partner.status
              : Status(
                  kind: theirs,
                  createdAt: now.subtract(const Duration(minutes: 2)),
                  expiresAt: now.add(theirs.usual),
                  version: 0,
                ),
        ),
        myStatusVersion: 0,
        paused: false,
        gesture: before != null || gesture == null
            ? before?.gesture
            : Gesture(
                id: 'sample-$_sample',
                kind: gesture,
                createdAt: now,
                expiresAt: now.add(const Duration(hours: 1)),
              ),
        raw: const {},
        kinds: StatusKind.values,
        takesOwn: true,
        canChangeEnd: true,
        togetherSince: dayOf(now.subtract(const Duration(days: 268))),
        canCount: true,
      ),
    );
    _watchExpiry();
  }

  void _accept(Pair pair, {bool fresh = true}) {
    final before = _latest;
    if (before != null && before.id == pair.id && pair.revision < before.revision) return;
    final news = before?.id != pair.id || before?.revision != pair.revision;
    // Once after each start also without news: an update may paint the characters differently.
    final tells = news || _remembered;
    _latest = pair;
    _remembered = !fresh;
    if (fresh) {
      unawaited(_vault.cachePair(pair.raw));
      if (tells) unawaited(_widget.show(pair));
      if (_widgetTokenFor != pair.id) {
        unawaited(_renewWidgetToken(pair.id));
        unawaited(_tellAddresses());
      }
    }
    state = state.copyWith(
      phase: Phase.paired,
      profile: Profile(nickname: pair.me.nickname, look: pair.me.look, id: state.profile?.id),
      serverAhead: fresh ? pair.serverTime.difference(DateTime.now()) : null,
      offline: !fresh,
      syncedAt: fresh ? DateTime.now() : pair.serverTime.toLocal(),
    );
    state = state.copyWith(pair: pair.at(state.now, putAway: _putAway));
    _watchExpiry();
  }

  /// Takes out what has run out by now, and comes back for the next end.
  void _watchExpiry() {
    _expiry?.cancel();
    final pair = state.pair;
    if (pair == null) return;
    final now = state.now;
    final current = pair.at(now);
    final next = current.nextExpiry;
    // Phones may sleep past a timer. The app also looks whenever it returns to the foreground.
    if (next != null) _expiry = Timer(next.difference(now) + const Duration(milliseconds: 50), _watchExpiry);
    if (current.me.status != pair.me.status ||
        current.partner.status != pair.partner.status ||
        current.gesture != pair.gesture) {
      state = state.copyWith(pair: current);
    }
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
      fresh: state.fresh,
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
    _toldAddresses = null; // they went with the session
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

  /// Best effort. Without it the widget still refreshes by itself, only later.
  Future<void> _tellAddresses() async {
    final generation = _generation;
    final addresses = await _widget.addresses;
    final told = jsonEncode(addresses);
    if (addresses == null || generation != _generation || told == _toldAddresses) return;
    _toldAddresses = told;
    try {
      await _api.call('PUT', '/me/device', body: addresses);
    } on ApiFailure {
      if (_toldAddresses == told) _toldAddresses = null; // tried again when the app returns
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
