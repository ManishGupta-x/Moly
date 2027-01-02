import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moly/app.dart';
import 'package:moly/core/app_version.dart';
import 'package:moly/core/catalog.g.dart';
import 'package:moly/core/character_art.dart';
import 'package:moly/core/legal.dart';
import 'package:moly/core/localization/strings.dart';
import 'package:moly/core/model/models.dart';
import 'package:moly/core/platform/ads.dart';
import 'package:moly/core/platform/phone_store.dart';
import 'package:moly/core/platform/sounds.dart';
import 'package:moly/core/platform/widget_bridge.dart';
import 'package:moly/core/routing/router.dart';
import 'package:moly/core/network/api_client.dart';
import 'package:moly/core/state/access.dart';
import 'package:moly/core/state/appearance.dart';
import 'package:moly/core/state/guide.dart';
import 'package:moly/core/state/hearts.dart';
import 'package:moly/core/state/intro.dart';
import 'package:moly/core/state/language.dart';
import 'package:moly/core/state/moly_controller.dart';
import 'package:moly/core/state/notices.dart';
import 'package:moly/core/state/wallet.dart';
import 'package:moly/core/storage/vault.dart';
import 'package:moly/core/theme/app_theme.dart';
import 'package:moly/core/theme/tokens.g.dart';
import 'package:moly/core/theme/vivid.dart';
import 'package:moly/features/auth/progress_track.dart';
import 'package:moly/features/guide/guide_steps.dart';
import 'package:moly/features/hearts/daily_greeting.dart';
import 'package:moly/features/hearts/hearts_parts.dart';
import 'package:moly/features/pairing/two_places.dart';
import 'package:moly/features/partner/partner_screen.dart';
import 'package:moly/features/settings/settings_screen.dart';
import 'package:moly/features/shell/tab_shell.dart';
import 'package:moly/shared/components/code_field.dart';
import 'package:moly/shared/components/couple_scene.dart';
import 'package:moly/shared/components/decide_bar.dart';
import 'package:moly/shared/components/moly_character.dart';
import 'package:moly/shared/components/moly_page.dart';
import 'package:moly/shared/components/legal.dart';
import 'package:moly/shared/components/live_time.dart';
import 'package:moly/shared/components/liveliness.dart';
import 'package:moly/shared/components/moments.dart';
import 'package:moly/shared/components/my_moment.dart';
import 'package:moly/shared/components/names.dart';
import 'package:moly/shared/components/room_header.dart';
import 'package:moly/shared/components/sections.dart';
import 'package:moly/shared/components/widget_picture.dart';

import '../tool/widget_words.dart';
import 'fakes.dart';

/// The app with a fixed state: no network, no storage.
class _Fixed extends MolyController {
  _Fixed(this.fixed);

  final MolyState fixed;

  @override
  MolyState build() => fixed;

  /// What the server knows about an invite, one answer after another. The last one stays.
  static List<Invite> invites = [];

  Invite? get _invite => invites.length > 1 ? invites.removeAt(0) : invites.firstOrNull;

  @override
  Future<Invite?> currentInvite() async => _invite;

  @override
  Future<Invite> invite(String id) async => _invite!;

  /// The codes that were tried, and what trying one ends with. Null when it works.
  final joined = <String>[];
  ApiFailure? joinFails;

  @override
  Future<Invite> claimInvite(String code) async {
    joined.add(code);
    if (joinFails case final failure?) throw failure;
    return invites.first;
  }

  @override
  Future<Invite> confirmInvite(String id) async {
    done.add('yes');
    return _invite!;
  }

  @override
  Future<void> closeInvite(String id) async => done.add('close');

  @override
  Future<void> requestDeletionCode() async {}

  void show(MolyState next) => state = next;

  int codes = 0;

  /// What asking for a code ends with, or null when it works.
  ApiFailure? codeFails;

  @override
  Future<void> requestCode(String email) async {
    codes++;
    if (codeFails case final failure?) throw failure;
  }

  bool? verifiedAgreed;

  /// What the server knows about the account. Null while it doesn't matter.
  MolyState? account;
  final tried = <String>[];

  @override
  Future<bool> verify(String email, String code, {bool agreed = false}) async {
    tried.add(code);
    verifiedAgreed = agreed;
    if (account case final account?) {
      state = const MolyState(phase: Phase.signedOut);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      state = account;
    }
    return false;
  }

  final done = <String>[];

  final days = <DateTime?>[];

  @override
  Future<void> setAnniversary(DateTime? day) async => days.add(day);

  @override
  Future<void> extend(Status status, Duration by) async => done.add('extend ${by.inMinutes}');

  @override
  Future<void> changeEnd(Status status, DateTime until) async =>
      done.add('change end ${(until.difference(state.now).inSeconds / 60).round()}');

  @override
  Future<void> clearStatus() async => done.add('end');

  @override
  Future<void> send(GestureKind kind) async => state.previewing ? super.send(kind) : done.add('send ${kind.wire}');

  @override
  Future<void> agree() async => done.add('agree');

  ApiFailure? dressFails;

  @override
  Future<void> dress(String? avatar) async {
    if (dressFails case final failure?) throw failure;
    done.add('dress $avatar');
    Json wearing(Json person) => {
      ...person,
      'look': {...(person['look'] as Json)..remove('avatar'), 'avatar': ?avatar},
    };
    final raw = state.pair!.raw;
    state = state.copyWith(
      pair: Pair.fromJson({
        ...raw,
        'me': wearing({...raw['me'] as Json}),
      }),
    );
  }

  final looks = <Look>[];

  @override
  Future<void> saveCharacter(String nickname, Look look) async {
    done.add('save $nickname');
    looks.add(look);
    if (state.fresh) state = state.copyWith(fresh: false);
  }

  @override
  Future<void> logOut() async => done.add('log out');

  @override
  void chooseSample(String base) => done.add('sample $base');

  bool enteredPreview = false;

  @override
  Future<void> enterPreview() async => enteredPreview = true;

  void Function(Moment kind, Duration? duration)? onShare;

  @override
  Future<void> share(Moment kind, {Duration? duration}) async {
    if (state.previewing) return super.share(kind, duration: duration);
    onShare!(kind, duration);
  }
}

/// The free plan, without asking a server.
class _NoShop extends AccessController {
  _NoShop([this.fixed = const Access()]);

  final Access fixed;

  /// What the server says when it is asked right before a purchase. Null while it can't be reached.
  Access? really;
  final bought = <String>[];

  /// What is unlocked after something was bought.
  Access? then;

  @override
  Access build() => fixed;

  @override
  Future<void> refresh() async {}

  @override
  Future<Access> check() async => state = really ?? (throw const ApiFailure(ApiFailure.offline));

  @override
  Future<void> verify(String store, String receipt) async {
    bought.add(receipt.split(':').first);
    if (then case final then?) state = then;
  }
}

/// A wallet that the server told of, without asking one.
Json _offer({int left = 3, String? next}) => {'reward': 5, 'pauseMinutes': 30, 'perDay': 3, 'left': left, 'next': next};

class _Wallet extends WalletController {
  _Wallet(this.fixed);

  final RealHearts fixed;

  @override
  RealHearts? build() => fixed;

  void lose() => state = null;

  final unlocked = <ShopItem>[];
  ApiFailure? fails;

  /// Whether Google's word reaches the server.
  bool confirms = true;

  @override
  Future<String> announceAd() async => fails == null ? 'w-1' : throw fails!;

  @override
  Future<bool> adArrives(DateTime? before) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!confirms) return false;
    final next = DateTime.now().add(const Duration(minutes: 30)).toUtc().toIso8601String();
    state = RealHearts.fromJson(
      heartsJson(
        balance: state!.balance + 5,
        ad: _offer(left: 2, next: next),
      ),
    );
    return true;
  }

  @override
  Future<void> refresh() async {}

  /// Null stands for today.
  final collected = <Achievement?>[];

  @override
  Future<int> collectDay() async => _bring(null, state!.waiting?.hearts ?? 0);

  @override
  Future<int> collect(Achievement achievement) async => _bring(achievement, achievement.reward);

  Future<int> _bring(Achievement? what, int worth) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    if (fails case final failure?) throw failure;
    collected.add(what);
    final hearts = state!;
    final waiting = what == null ? null : hearts.waiting;
    state = RealHearts.fromJson(
      heartsJson(
        balance: hearts.balance + worth,
        streak: what == null ? hearts.today : hearts.streak,
        earnedToday: worth,
        waiting: waiting == null ? null : {'day': waiting.day, 'hearts': waiting.hearts},
        hugs: what == Achievement.hugs ? 1 : hearts.goals[1].progress,
      ),
    );
    return worth;
  }

  @override
  Future<void> unlock(ShopItem item) async {
    if (fails case final failure?) throw failure;
    unlocked.add(item);
    state = RealHearts.fromJson(
      heartsJson(
        balance: state!.balance - state!.price(item)!,
        streak: state!.streak,
        owned: {for (final own in state!.owned) own.name, item.name},
      ),
    );
  }
}

/// Only writes down what would have been heard.
class _Ears extends Sounds {
  _Ears();

  final heard = <MolySound>[];
  bool prepared = false;

  @override
  Future<void> prepare() async => prepared = true;

  @override
  Future<void> play(MolySound sound) async => heard.add(sound);
}

late ProviderContainer _container;
late _Ears _ears;

/// Lets a page with a legal text read its file, which needs real time.
Future<void> reading(WidgetTester tester) async {
  for (var i = 0; i < 50 && find.text('Save or share a copy').evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Also ends the timers behind the app, which the test would otherwise find running.
Future<void> close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  _container.dispose();
}

/// The page on top, also when it was opened on top of another one.
String _place(GoRouter router) {
  final top = router.routerDelegate.currentConfiguration.last;
  return (top is ImperativeRouteMatch ? top.matches.uri : router.routerDelegate.currentConfiguration.uri).toString();
}

Future<void> Function(Finder finder, {bool settle}) tapper(WidgetTester tester) => (finder, {settle = true}) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  if (settle) await tester.pumpAndSettle();
};

void main() {
  late CharacterManifest manifest;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    manifest = await CharacterManifest.instance;
    // Real letter widths. The default test font would hide or invent overflows.
    await (FontLoader('Baloo 2')..addFont(rootBundle.load('assets/fonts/Baloo2.ttf'))).load();
    // Comes with Flutter. Apple's own font can't be loaded here, and is about as wide.
    final fonts = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    for (final name in const ['Roboto', 'CupertinoSystemText', 'CupertinoSystemDisplay']) {
      final loader = FontLoader(name);
      for (final weight in const ['Regular', 'Medium', 'Bold']) {
        loader.addFont(File('$fonts/Roboto-$weight.ttf').readAsBytes().then(ByteData.sublistView));
      }
      await loader.load();
    }
  });

  final me = Profile.fromJson(profileJson);
  Pair pair({
    Json? theirs,
    Json? mine,
    Json? reaction,
    bool paused = false,
    String name = 'Juno',
    List<String>? kinds,
    bool counts = false,
    String? since,
  }) => Pair.fromJson(
    pairJson(
      theirs: theirs,
      mine: mine,
      reaction: reaction,
      paused: paused,
      name: name,
      kinds: kinds,
      counts: counts,
      since: since,
    ),
  );

  /// So many days ago, as the server writes it.
  String ago(int days) {
    final now = DateTime.now();
    return DateTime.utc(now.year, now.month, now.day - days).toIso8601String().substring(0, 10);
  }

  MolyState paired(Pair pair, {bool offline = false, bool justPaired = false}) => MolyState(
    phase: Phase.paired,
    profile: me,
    pair: pair,
    offline: offline,
    justPaired: justPaired,
    syncedAt: DateTime.now(),
  );
  final hug = {...statusJson('HUG'), 'id': 'g1'};

  final all = [for (final kind in StatusKind.values) kind.wire, OwnMoment.kind];

  final cases = <String, (MolyState, String?)>{
    'splash offline': (const MolyState(offline: true), null),
    'welcome': (const MolyState(phase: Phase.signedOut), null),
    'sign in': (const MolyState(phase: Phase.signedOut), '/sign-in'),
    'sign up': (const MolyState(phase: Phase.signedOut), '/sign-in?new=1'),
    'terms': (const MolyState(phase: Phase.signedOut), '/terms'),
    'privacy': (const MolyState(phase: Phase.signedOut), '/privacy'),
    'name': (const MolyState(phase: Phase.needsCharacter, agreed: true), null),
    'name, not asked yet': (const MolyState(phase: Phase.needsCharacter), null),
    'create character': (MolyState(phase: Phase.unpaired, profile: me, fresh: true), null),
    'pair': (MolyState(phase: Phase.unpaired, profile: me, disconnectPending: true), null),
    'pair, ready to explore': (MolyState(phase: Phase.unpaired, profile: me), null),
    'home, exploring': (
      MolyState(
        phase: Phase.exploring,
        profile: me,
        pair: pair(theirs: statusJson('AWAKE'), reaction: hug),
      ),
      null,
    ),
    'invite closed': (MolyState(phase: Phase.unpaired, profile: me), '/invite'),
    'together': (paired(pair(), justPaired: true), null),
    'home, nothing shared': (paired(pair()), null),
    'home, everything at once': (
      paired(
        pair(theirs: statusJson('FREE_FOR_CALL'), mine: statusJson('MISSING_YOU'), reaction: hug, paused: true),
        offline: true,
      ),
      null,
    ),
    'home, longest name': (
      paired(pair(theirs: statusJson('AWAKE'), name: 'Maximiliana-Alexandrine', reaction: hug)),
      null,
    ),
    'home, a day to add': (paired(pair(theirs: statusJson('AWAKE'), counts: true)), null),
    'home, long together': (
      paired(pair(theirs: statusJson('AWAKE'), mine: statusJson('MISSING_YOU'), since: ago(1000))),
      null,
    ),
    for (final kind in StatusKind.values)
      'partner, ${kind.wire}': (paired(pair(theirs: statusJson(kind.wire))), '/home/partner'),
    'partner, nothing shared': (paired(pair(), offline: true), '/home/partner'),
    'home, meeting running': (
      paired(pair(theirs: statusJson('NEED_HUG'), mine: statusJson('IN_MEETING'), kinds: all)),
      null,
    ),
    'home, looking around': (
      MolyState(
        phase: Phase.guest,
        profile: me,
        pair: pair(theirs: statusJson('IN_MEETING'), kinds: all),
      ),
      null,
    ),
    'moments': (paired(pair(mine: statusJson('IN_MEETING'), kinds: all)), '/moments?kind=IN_MEETING'),
    'a moment of one’s own': (paired(pair(kinds: all)), '/own-moment'),
    'a moment of one’s own, changed': (paired(pair(kinds: all)), '/own-moment?of=OWN%20%F0%9F%8D%B3%20Cooking'),
    'widgets': (paired(pair(theirs: statusJson('AWAKE'))), '/widgets'),
    'personalize': (paired(pair(theirs: statusJson('AWAKE'))), '/personalize'),
    'plans': (paired(pair()), '/plans'),
    'settings': (paired(pair()), '/settings'),
    'delete account': (paired(pair()), '/delete-account'),
    'guide': (paired(pair(kinds: all)), '/guide'),
    'guide, sending love': (paired(pair()), '/guide?at=1'),
    'guide, how the widget looks': (paired(pair(name: 'Maximiliana-Alexandrine')), '/guide?part=widget'),
    'guide, a step': (paired(pair()), '/guide?part=steps&at=1'),
  };

  Future<GoRouter> open(
    WidgetTester tester,
    MolyState state,
    String? path, {
    double text = 1,
    Size? size,
    FakeWidget? widgets,
    void Function(Moment kind, Duration? duration)? onShare,
    bool intro = false,
    bool? guideDue,
    bool lively = false,
    Access access = const Access(),
    bool hearts = false,
    RealHearts? real,
    FakeAds? ads,
    PhoneStore? store,
    bool waiting = false,
    bool greets = false,
    Map<String, String> stored = const {},
  }) async {
    FlutterSecureStorage.setMockInitialValues({...stored});
    rootBundle.clear(); // a file read by an earlier test would never arrive in this one
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size ?? (text == 1 ? const Size(393, 852) : const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final container = _container = ProviderContainer(
      overrides: [
        molyProvider.overrideWith(() => _Fixed(state)..onShare = onShare),
        accessProvider.overrideWith(() => _NoShop(access)),
        manifestProvider.overrideWith((ref) => manifest),
        introProvider.overrideWith(() => Intro(plays: intro)),
        guideProvider.overrideWith(() => Guide(guideDue)),
        livelyProvider.overrideWithValue(lively),
        widgetBridgeProvider.overrideWithValue(widgets ?? FakeWidget()),
        if (store != null) phoneStoreProvider.overrideWithValue(store),
        heartsModeProvider.overrideWithValue(
          real != null
              ? HeartsMode.server
              : hearts
              ? HeartsMode.sample
              : HeartsMode.off,
        ),
        if (real != null) walletProvider.overrideWith(() => _Wallet(real)),
        if (ads != null) ...[adsModeProvider.overrideWithValue(AdsMode.test), adsProvider.overrideWithValue(ads)],
        greetsProvider.overrideWithValue(greets),
        soundsProvider.overrideWithValue(_ears = _Ears()),
      ],
    );
    // Most tests begin after today was collected.
    if (hearts && !waiting) container.read(sampleHeartsProvider.notifier).collectDay();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const MolyApp()));
    await tester.pump(const Duration(milliseconds: 600));
    final router = container.read(routerProvider);
    if (path != null) {
      router.go(path);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      if (LegalText.values.any((text) => text.path == path)) await reading(tester);
    }
    return router;
  }

  for (final MapEntry(key: name, value: (state, path)) in cases.entries) {
    testWidgets('$name: readable, tappable and labelled', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, state, path);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
      await close(tester);
    });
    testWidgets('$name: small phone with 200% text does not overflow', (tester) async {
      await open(tester, state, path, text: 2);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
    testWidgets('$name: fits on its side and on the smallest phone', (tester) async {
      await open(tester, state, path, size: const Size(740, 340));
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }

  Invite invited({bool someone = false, bool yes = false}) => Invite.fromJson({
    'inviteId': 'i1',
    'state': someone ? 'CONFIRMING' : 'WAITING',
    'expiresAt': DateTime.now().toUtc().add(const Duration(minutes: 14, seconds: 30)).toIso8601String(),
    'partner': someone ? {'nickname': 'Maximiliana-Alexandrine', 'look': look} : null,
    'youConfirmed': yes,
  });
  final alone = MolyState(phase: Phase.unpaired, profile: me);
  Finder letters() => find.descendant(of: find.byKey(const ValueKey('invite-code')), matching: find.byType(TextField));

  for (final (name, path, invite) in [
    ('entering a code', '/pair', null),
    ('invite, waiting', '/invite?code=K7M4RX2P', invited()),
    ('invite, somebody came', '/invite', invited(someone: true)),
    ('invite, I said yes', '/invite', invited(someone: true, yes: true)),
  ]) {
    testWidgets('$name: readable, tappable, and fits on small phones and with large text', (tester) async {
      final semantics = tester.ensureSemantics();
      _Fixed.invites = [?invite];
      addTearDown(() => _Fixed.invites = []);
      for (final (size, text) in const [
        (Size(393, 852), 1.0),
        (Size(320, 568), 1.0),
        (Size(740, 340), 1.0),
        (Size(320, 568), 2.0),
      ]) {
        await open(tester, alone, path, size: size, text: text);
        await tester.pump(const Duration(milliseconds: 600));
        if (invite == null) {
          final have = find.text('I have a code');
          await tester.ensureVisible(have);
          await tester.tap(have);
          await tester.pump(const Duration(milliseconds: 600));
          tester.view.viewInsets = const FakeViewPadding(bottom: 200);
          await tester.pump(const Duration(milliseconds: 600));
        }
        expect(tester.takeException(), isNull, reason: '$size, $text');
        if (text == 1 && size.width == 393) {
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }
        tester.view.resetViewInsets();
        await close(tester);
      }
      semantics.dispose();
    });
  }

  testWidgets('an invite code is typed in small letters and joins by itself in capitals', (tester) async {
    _Fixed.invites = [invited(someone: true)];
    addTearDown(() => _Fixed.invites = []);
    final router = await open(tester, alone, null);
    final moly = _container.read(molyProvider.notifier) as _Fixed;
    _Fixed.invites = [];
    final tap = tapper(tester);
    router.go('/pair');
    await tester.pumpAndSettle();
    await tap(find.text('I have a code'));
    final field = tester.widget<TextField>(letters());
    expect(field.textCapitalization, TextCapitalization.characters);
    expect(field.enableSuggestions, isTrue, reason: 'or Android takes it for a password and offers no capitals');
    String shown() => field.controller!.text;
    for (final (typed, code) in [('k', 'K'), ('K7', 'K7'), ('K7m', 'K7M'), ('K7M4 ', 'K7M4'), ('K7M4r', 'K7M4R')]) {
      await tester.enterText(letters(), typed);
      await tester.pump();
      expect(shown(), code);
    }
    expect(moly.joined, isEmpty);
    expect(find.text('Join'), findsOneWidget);
    // The last letter joins. When that goes wrong, the code stays and the button tries again.
    moly.joinFails = const ApiFailure('INVITE_CLOSED');
    await tester.enterText(letters(), 'K7M4rx2p');
    await tester.pumpAndSettle();
    expect(moly.joined, ['K7M4RX2P']);
    expect(shown(), 'K7M4RX2P');
    expect(find.text(Strings.of(tester.element(find.text('Join'))).errorInviteClosed), findsOneWidget);
    await tap(find.text('Join'));
    expect(moly.joined, hasLength(2));
    // The arrow goes back one step, and nothing stays behind.
    await tap(find.byTooltip('Back'));
    expect(find.text('Create an invite'), findsOneWidget);
    await tap(find.text('I have a code'));
    expect(tester.widget<TextField>(letters()).controller!.text, isEmpty);
    // The whole message can be pasted.
    moly.joinFails = null;
    _Fixed.invites = [invited(someone: true)];
    await tester.enterText(letters(), 'Want to pair up on Moly? My code is K7M4RX2P');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(moly.joined.last, 'K7M4RX2P');
    expect(router.state.uri.path, '/invite');
    expect(find.text('Pair with Maximiliana-Alexandrine?'), findsOneWidget);
    await close(tester);
  });

  test('a pasted invite is found in every form, and other texts are left out', () {
    String after(String before, String pasted) => const InviteCode()
        .formatEditUpdate(TextEditingValue(text: before), TextEditingValue(text: before + pasted))
        .text;
    for (final text in ['K7M4RX2P', 'k7m4rx2p', 'K7M4 RX2P', 'K7M4-RX2P', 'code: K7M4RX2P.', ' K7M4RX2P\n']) {
      expect(after('', text), 'K7M4RX2P', reason: text);
      expect(after('AB', text), 'K7M4RX2P', reason: 'in place of what was there');
    }
    expect(after('AB', 'see you at the station'), 'AB');
    expect(after('', 'https://example.com/hello'), '');
  });

  testWidgets('an invite shows its code, copies it, and the free place fills when somebody comes', (tester) async {
    addTearDown(() => _Fixed.invites = []);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final router = await open(tester, alone, '/pair');
    _Fixed.invites = [invited(), invited(someone: true), invited(someone: true, yes: true)];
    router.go('/invite?code=K7M4RX2P');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Your person'), findsOneWidget);
    expect(find.textContaining('14:'), findsOneWidget, reason: 'how long it still works');
    await tester.tap(find.byKey(const ValueKey('copy')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(copied, 'K7M4RX2P');
    expect(find.text('Copied'), findsOneWidget);
    // It asks every three seconds.
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Your person'), findsNothing);
    expect(find.text('Pair with Maximiliana-Alexandrine?'), findsOneWidget);
    final said = find.descendant(of: find.byType(TwoPlaces), matching: find.byIcon(Icons.check_rounded));
    expect(said, findsNothing);
    await tester.tap(find.text('Confirm pairing'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(said, findsOneWidget, reason: 'my yes is seen on my picture');
    expect(find.text('Confirm pairing'), findsNothing);
    await close(tester);
  });

  group('Hearts', () {
    final there = paired(pair(theirs: statusJson('AWAKE'), kinds: all));
    final guest = MolyState(
      phase: Phase.guest,
      profile: me,
      pair: pair(theirs: statusJson('AWAKE')),
    );
    SampleHeartsController wallet() => _container.read(sampleHeartsProvider.notifier);
    SampleHearts now() => _container.read(sampleHeartsProvider);

    testWidgets('stay out of sight until a build switches them on', (tester) async {
      final router = await open(tester, there, null);
      expect(tester.widget<SlidingTabs>(find.byType(SlidingTabs)).tabs, hasLength(3));
      expect(find.text('Shop'), findsNothing);
      expect(find.byKey(const ValueKey('balance')).hitTestable(), findsNothing);
      expect(find.byKey(const ValueKey('streak-row')), findsNothing);
      for (final path in const ['/shop', '/hearts', '/streak', '/shop-item?id=bunny']) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(_place(router), '/home', reason: path);
      }
      router.go('/settings');
      await tester.pumpAndSettle();
      expect(find.text('My streak on Home'), findsNothing);
      await close(tester);
    });

    for (final (name, state, path) in [
      ('home', there, '/home'),
      ('shop', there, '/shop'),
      ('shop, looking around', guest, '/shop'),
      ('an avatar', there, '/shop-item?id=moon'),
      ('an extra, looking around', guest, '/shop-item?id=earmuffs'),
      ('streak', there, '/streak'),
      ('achievements', there, '/achievements'),
      ('get Hearts', there, '/hearts'),
      ('get Hearts, looking around', guest, '/hearts'),
      ('get Hearts, offline', paired(pair(), offline: true), '/hearts'),
      ('history', there, '/heart-history'),
      ('collection', there, '/collection'),
      ('settings', there, '/settings'),
      ('delete account', there, '/delete-account'),
    ]) {
      testWidgets('$name: readable, tappable, labelled, and fits everywhere', (tester) async {
        final semantics = tester.ensureSemantics();
        for (final (size, text) in const [
          (Size(393, 852), 1.0),
          (Size(740, 340), 1.0),
          (Size(320, 568), 1.0),
          (Size(320, 568), 2.0),
        ]) {
          await open(tester, state, path, size: size, text: text, hearts: true);
          expect(tester.takeException(), isNull, reason: '$size, $text');
          if (size.width == 393) {
            await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
            await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          }
          await close(tester);
        }
        semantics.dispose();
      });
    }

    testWidgets('fit in every state on a small phone with large text', (tester) async {
      for (final (path, change) in <(String, void Function(SampleHeartsController))>[
        ('/shop-item?id=moon', (c) => c.spendAll()),
        (
          '/shop-item?id=bow',
          (c) => c
            ..unlock(ShopItem.bow)
            ..wear(ShopItem.bow),
        ),
        ('/streak', (c) => c.comeBackIn(4)),
        ('/streak', (c) => c.comeBackIn(1)),
        ('/home', (c) => c.comeBackIn(1)),
        ('/hearts', (c) => c.runOutOfAds()),
        (
          '/hearts',
          (c) => c
            ..slowDownPayments()
            ..buy(HeartPack.pouch),
        ),
        (
          '/hearts',
          (c) => c
            ..buy(HeartPack.trio)
            ..unlock(ShopItem.moon)
            ..refund(),
        ),
        ('/collection', (c) => c.unlock(ShopItem.moon)),
      ]) {
        await open(tester, there, '/home', text: 2, hearts: true);
        change(wallet());
        unawaited(_container.read(routerProvider).push(path));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 400)); // a payment that waits never settles
        }
        expect(tester.takeException(), isNull, reason: path);
        await close(tester);
      }
    });

    testWidgets('their small windows fit a small phone with large text', (tester) async {
      await open(tester, there, '/achievements', text: 2, hearts: true);
      final tap = tapper(tester);
      await tap(find.byKey(const ValueKey('goal-hello')));
      expect(find.textContaining('Earned on'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tap(find.text('Done'));
      _container.read(routerProvider).go('/shop-item?id=bunny');
      await tester.pumpAndSettle();
      await tap(find.byKey(const ValueKey('unlock')));
      expect(tester.takeException(), isNull);
      await tap(find.byKey(const ValueKey('wear-later')));
      _container.read(routerProvider).go('/hearts');
      await tester.pumpAndSettle();
      await tap(find.byKey(const ValueKey('try-states')));
      expect(tester.takeException(), isNull);
      await tap(find.text('Come back tomorrow'));
      expect((now().streak, now().waiting!.day), (5, 6));
      await close(tester);
    });

    testWidgets('stand on Home as a balance and one line, and lead to the shop', (tester) async {
      final router = await open(tester, there, null, hearts: true);
      expect(find.descendant(of: find.byKey(const ValueKey('balance')), matching: find.text('250')), findsOneWidget);
      expect(
        [for (final (_, name) in tester.widget<SlidingTabs>(find.byType(SlidingTabs)).tabs) name],
        ['Home', 'Widgets', 'Shop', 'Personalize'],
      );
      await tester.tap(find.byKey(const ValueKey('balance')));
      await tester.pumpAndSettle();
      expect(_place(router), '/hearts');
      router.pop();
      await tester.pumpAndSettle();
      final tap = tapper(tester);
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -260));
      await tester.pumpAndSettle();
      expect(find.text('5-day streak'), findsOneWidget);
      await tap(find.byKey(const ValueKey('streak-row')));
      expect(find.text('5 days in a row!'), findsOneWidget);
      await tap(find.byKey(const ValueKey('to-shop')));
      expect(_place(router), '/shop');
      await close(tester);
    });

    testWidgets('unlocking shows what is left, and the new one can be worn at once', (tester) async {
      final router = await open(tester, there, '/shop', hearts: true);
      final tap = tapper(tester);
      await tap(find.byKey(const ValueKey('item-bunny')));
      expect(find.text('After unlocking'), findsOneWidget);
      await tap(find.text('Unlock for 200 Hearts'));
      expect(find.text('50 Hearts left'), findsOneWidget);
      expect(now().balance, 50);
      await tap(find.byKey(const ValueKey('wear-now')));
      await tester.pump(const Duration(seconds: 6));
      expect(now().worn[ItemKind.avatar], ShopItem.bunny);
      expect(find.text('Wearing'), findsOneWidget);
      expect(find.textContaining('Unlock for'), findsNothing);
      router.pop();
      await tester.pumpAndSettle();
      await tap(find.byKey(const ValueKey('collection')));
      expect(find.text('Berry Bunny'), findsOneWidget);
      await tap(find.byKey(const ValueKey('item-you')));
      expect(now().worn, isEmpty);
      await close(tester);
    });

    testWidgets('too few lead to what is free, and to the packs without buying one', (tester) async {
      await open(tester, there, '/shop', hearts: true);
      wallet().spendAll();
      final tap = tapper(tester);
      await tap(find.byKey(const ValueKey('item-moon')));
      expect(find.text('Still needed'), findsOneWidget);
      expect(find.text('230'), findsOneWidget);
      expect(find.textContaining(r'$'), findsNothing);
      for (final way in const ['visit', 'achievements', 'ad']) {
        expect(find.byKey(ValueKey('way-$way')), findsOneWidget);
      }
      await tap(find.byKey(const ValueKey('buy-hearts')));
      expect(_place(_container.read(routerProvider)), '/hearts');
      expect(now().balance, 20);
      _container.read(routerProvider).pop();
      await tester.pumpAndSettle();
      await tap(find.text('Maybe later'));
      expect(find.text('Pick a new look'), findsOneWidget);
      await close(tester);
    });

    testWidgets('an extra doesn’t go on top of a hood', (tester) async {
      await open(tester, there, '/shop', hearts: true);
      wallet()
        ..unlock(ShopItem.cocoa)
        ..unlock(ShopItem.bow)
        ..wear(ShopItem.cocoa);
      final tap = tapper(tester);
      await tap(find.text('Extras'));
      await tap(find.byKey(const ValueKey('item-bow')));
      await tap(find.byKey(const ValueKey('wear')));
      expect(find.text('Doesn’t go with Cocoa Bear'), findsOneWidget);
      expect(now().worn.values, [ShopItem.cocoa]);
      await tester.pump(const Duration(seconds: 6));
      await close(tester);
    });

    testWidgets('someone who looks around is asked to sign in, and spends nothing', (tester) async {
      final router = await open(tester, guest, '/shop', hearts: true);
      expect(find.byKey(const ValueKey('balance')), findsNothing);
      final tap = tapper(tester);
      await tap(find.byKey(const ValueKey('item-bunny')));
      await tap(find.text('Unlock for 200 Hearts'));
      expect(_place(router), startsWith('/sign-in'));
      expect(now().owned, isEmpty);
      await tester.pump(const Duration(seconds: 6));
      await close(tester);
    });

    testWidgets('an ad that is closed early earns nothing and starts no pause', (tester) async {
      await open(tester, there, '/hearts', hearts: true);
      final tap = tapper(tester);
      await tap(find.byKey(const ValueKey('watch')), settle: false);
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.byKey(const ValueKey('close-ad')));
      await tester.pumpAndSettle();
      expect(find.text('Closed early. No Hearts this time'), findsOneWidget);
      expect((now().balance, now().ad), (250, AdState.ready));
      await tester.pump(const Duration(seconds: 6));

      await tap(find.byKey(const ValueKey('watch')), settle: false);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('On its way…'), findsOneWidget);
      expect(now().balance, 250);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('255 Hearts'), findsOneWidget);
      expect(find.text('Available in 30 min'), findsOneWidget);
      expect(find.byKey(const ValueKey('watch')), findsNothing);
      await close(tester);
    });

    testWidgets('a pack asks first, says that nobody pays, and can wait for its payment', (tester) async {
      await open(tester, there, '/hearts', hearts: true);
      final tap = tapper(tester);
      await tap(find.byKey(const ValueKey('pack-trio')));
      expect(find.textContaining('nobody pays'), findsOneWidget);
      await tap(find.text('Cancel'));
      expect(now().balance, 250);
      await tap(find.byKey(const ValueKey('pack-trio')));
      await tap(find.text('Pretend to buy'));
      expect(now().balance, 350);
      await tester.pump(const Duration(seconds: 6));
      wallet().slowDownPayments();
      await tester.pump();
      await tap(find.byKey(const ValueKey('pack-chest')));
      await tap(find.text('Pretend to buy'), settle: false);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Waiting for the payment'), findsOneWidget);
      expect(now().balance, 350);
      await close(tester);
    });

    testWidgets('nothing can be spent, earned or bought without a connection', (tester) async {
      await open(tester, paired(pair(), offline: true), '/shop-item?id=bunny', hearts: true);
      await tester.tap(find.byKey(const ValueKey('unlock')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(now().owned, isEmpty);
      expect(find.textContaining('You seem to be offline'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      _container.read(routerProvider).go('/hearts');
      await tester.pumpAndSettle();
      expect(find.text('You’re offline'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('pack-trio')));
      await tester.tap(find.byKey(const ValueKey('pack-trio')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Pretend to buy'), findsNothing);
      await tester.pump(const Duration(seconds: 6));
      await close(tester);
    });

    testWidgets('the streak can be hidden, and stays hidden', (tester) async {
      final router = await open(tester, there, '/settings', hearts: true);
      await tapper(tester)(find.byKey(const ValueKey('streak')));
      router.go('/home');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('streak-row')), findsNothing);
      expect(find.byKey(const ValueKey('balance')), findsOneWidget);
      final kept = _container.read(appearanceProvider);
      expect(Appearance.fromJson(kept.toJson()).streak, isFalse);
      expect(const Appearance().toJson().containsKey('streak'), isFalse);
      await close(tester);
    });

    testWidgets('are mentioned before an account is deleted', (tester) async {
      await open(tester, there, '/delete-account', hearts: true);
      expect(find.textContaining('Your 250 Hearts'), findsOneWidget);
      await close(tester);
      await open(tester, there, '/delete-account');
      expect(find.textContaining('Hearts'), findsNothing);
      await close(tester);
    });

    group('from the real wallet', () {
      RealHearts told({
        int balance = 60,
        int streak = 6,
        bool returned = false,
        int? best,
        Set<String> owned = const {},
        Json? waiting,
        int hugs = 1,
        Json? ad,
      }) => RealHearts.fromJson(
        heartsJson(
          ad: ad,
          balance: balance,
          streak: streak,
          best: best,
          returned: returned,
          owned: owned,
          waiting: waiting,
          hugs: hugs,
        ),
      );

      /// Day [day] waits, and so do the hugs.
      RealHearts waits(int day) =>
          told(streak: day - 1, waiting: {'day': day, 'hearts': day % 7 == 0 ? 40 : 10}, hugs: 3);

      for (final (name, path, hearts) in [
        ('home', '/home', told()),
        ('home, something waits', '/home', waits(1)),
        ('shop', '/shop', told()),
        ('shop, something waits', '/shop', waits(6)),
        ('widgets', '/widgets', waits(6)),
        ('personalize', '/personalize', waits(6)),
        ('an extra', '/shop-item?id=bow', told()),
        ('an avatar, too few', '/shop-item?id=bunny', told()),
        ('streak', '/streak', told()),
        ('streak, something waits', '/streak', waits(7)),
        ('achievements', '/achievements', told()),
        ('achievements, something waits', '/achievements', waits(6)),
        ('get Hearts', '/hearts', told()),
        ('get Hearts, something waits', '/hearts', waits(6)),
        ('collection', '/collection', told()),
      ]) {
        testWidgets('$name: readable, tappable, labelled, and fits everywhere', (tester) async {
          final semantics = tester.ensureSemantics();
          for (final (size, text) in const [
            (Size(393, 852), 1.0),
            (Size(740, 340), 1.0),
            (Size(320, 568), 1.0),
            (Size(320, 568), 2.0),
          ]) {
            await open(tester, there, path, size: size, text: text, real: hearts);
            expect(tester.takeException(), isNull, reason: '$size, $text');
            if (size.width == 393) {
              await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
              await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
            }
            await close(tester);
          }
          semantics.dispose();
        });
      }

      testWidgets('today is collected where it stands on Home, and can be heard', (tester) async {
        await open(tester, there, '/home', real: waits(6), lively: false);
        final shop = _container.read(walletProvider.notifier) as _Wallet;
        final tap = tapper(tester);
        await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -260));
        await tester.pumpAndSettle();
        expect(find.text('5-day streak'), findsOneWidget);
        expect(find.text('+10 Hearts'), findsOneWidget);
        expect(_ears.heard, isEmpty);
        expect(_ears.prepared, isTrue);
        await tap(find.byKey(const ValueKey('collect-day')), settle: false);
        expect(_ears.heard, isEmpty, reason: 'the server hasn’t said yes yet');
        await tester.pump(const Duration(milliseconds: 30));
        await tester.pump(const Duration(milliseconds: 200));
        expect(_ears.heard, [MolySound.collect]);
        expect(find.text('+10'), findsOneWidget, reason: 'flies up from the button');
        await tester.pumpAndSettle();
        expect(find.text('+10'), findsNothing);
        expect(shop.collected, [null]);
        expect(find.text('6-day streak'), findsOneWidget);
        expect(find.text('+10 Hearts today'), findsOneWidget);
        expect(find.byKey(const ValueKey('collect-day')), findsNothing);
        _container.read(routerProvider).go('/achievements');
        await tester.pumpAndSettle();
        bool dot() => tester.widget<SoftPlus>(find.byType(SoftPlus)).dot;
        expect(dot(), isTrue, reason: 'the hugs still wait');
        await tap(find.byKey(const ValueKey('collect-hugs')));
        expect(shop.collected, [null, Achievement.hugs]);
        expect(dot(), isFalse);
        await close(tester);
      });

      testWidgets('an achievement waits to be collected, and the ways there say so', (tester) async {
        final router = await open(tester, there, '/hearts', real: waits(6));
        final shop = _container.read(walletProvider.notifier) as _Wallet;
        final tap = tapper(tester);
        expect(find.text('Collect'), findsOneWidget);
        expect(
          find.descendant(of: find.byKey(const ValueKey('to-achievements')), matching: find.text('1')),
          findsOneWidget,
        );
        await tap(find.byKey(const ValueKey('to-achievements')));
        await tap(find.byKey(const ValueKey('collect-hugs')));
        expect(shop.collected, [Achievement.hugs]);
        expect(_ears.heard, [MolySound.achievement]);
        expect(find.byKey(const ValueKey('collect-hugs')), findsNothing);
        router.pop();
        await tester.pumpAndSettle();
        expect(find.text('75 Hearts'), findsOneWidget);
        expect(find.byKey(const ValueKey('collect-day')), findsOneWidget, reason: 'today still waits');
        await close(tester);
      });

      testWidgets('what couldn’t be collected is said, without a sound', (tester) async {
        await open(tester, there, '/streak', real: waits(6));
        final shop = _container.read(walletProvider.notifier) as _Wallet;
        shop.fails = const ApiFailure(ApiFailure.offline);
        await tapper(tester)(find.text('Collect 10 Hearts'));
        expect(find.textContaining('You seem to be offline'), findsOneWidget);
        expect(find.text('Collect 10 Hearts'), findsOneWidget);
        expect(_ears.heard, isEmpty);
        await tester.pump(const Duration(seconds: 6));
        await close(tester);
      });

      testWidgets('every sound is a file that the app has with it', (tester) async {
        for (final sound in MolySound.values) {
          final file = await rootBundle.load('assets/sounds/${sound.name}.wav');
          expect(String.fromCharCodes(file.buffer.asUint8List(file.offsetInBytes, 4)), 'RIFF', reason: sound.name);
          // Android keeps a sound of up to a megabyte ready.
          expect(file.lengthInBytes, lessThan(400000), reason: sound.name);
        }
      });

      testWidgets('nothing is heard once the sounds are off', (tester) async {
        final router = await open(tester, there, '/settings', real: waits(6));
        final tap = tapper(tester);
        await tap(find.byKey(const ValueKey('sounds')));
        expect(Appearance.fromJson(_container.read(appearanceProvider).toJson()).sounds, isFalse);
        expect(const Appearance().toJson().containsKey('sounds'), isFalse);
        router.go('/streak');
        await tester.pumpAndSettle();
        await tap(find.text('Collect 10 Hearts'));
        expect((_container.read(walletProvider.notifier) as _Wallet).collected, [null]);
        expect(_ears.heard, isEmpty);
        await close(tester);
      });

      group('the greeting of the day', () {
        final greeting = find.byKey(const ValueKey('daily-close'));
        Future<void> wait(WidgetTester tester) async {
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
        }

        testWidgets('comes up on Home, is collected with one tap and leaves by itself', (tester) async {
          await open(tester, there, null, real: waits(7), greets: true);
          expect(greeting, findsNothing, reason: 'Home comes first');
          await wait(tester);
          expect(greeting, findsOneWidget);
          expect(find.text('7 days in a row!'), findsOneWidget);
          expect(find.text('A whole week! 30 extra Hearts for you'), findsOneWidget);
          await tester.tap(find.text('Collect 40 Hearts'));
          await wait(tester);
          expect(_ears.heard, [MolySound.celebrate]);
          expect((_container.read(walletProvider.notifier) as _Wallet).collected, [null]);
          expect(find.text('Collect 40 Hearts'), findsNothing);
          await tester.pump(const Duration(seconds: 3));
          await tester.pumpAndSettle();
          expect(greeting, findsNothing);
          await close(tester);
        });

        testWidgets('comes once a day, also when it is only closed, and the day can still be collected', (
          tester,
        ) async {
          final router = await open(tester, there, null, real: waits(6), greets: true);
          await wait(tester);
          expect(find.text('One more day to 30 extra Hearts'), findsOneWidget);
          await tester.tap(greeting);
          await tester.pumpAndSettle();
          router.go('/shop');
          await tester.pumpAndSettle();
          router.go('/home');
          await wait(tester);
          expect(greeting, findsNothing);
          expect(_ears.heard, isEmpty);
          router.go('/hearts');
          await tester.pumpAndSettle();
          expect(find.byKey(const ValueKey('collect-day')), findsOneWidget);
          final kept = (await _container.read(vaultProvider).greeted)!;
          await close(tester);
          // The next start of the app on the same day, and the one on the day after.
          await open(tester, there, null, real: waits(6), greets: true, stored: {'greeted': kept});
          await wait(tester);
          expect(greeting, findsNothing);
          await close(tester);
          await open(tester, there, null, real: waits(7), greets: true, stored: {'greeted': kept});
          await wait(tester);
          expect(greeting, findsOneWidget);
          await close(tester);
        });

        testWidgets('waits for Home, and for a connection', (tester) async {
          final router = await open(tester, there, '/shop', real: waits(6), greets: true);
          await wait(tester);
          expect(greeting, findsNothing);
          unawaited(router.push('/settings'));
          await wait(tester);
          expect(greeting, findsNothing);
          router.go('/home');
          await wait(tester);
          await wait(tester);
          expect(greeting, findsOneWidget);
          await close(tester);
          await open(tester, paired(pair(), offline: true), null, real: waits(6), greets: true);
          await wait(tester);
          expect(greeting, findsNothing);
          await close(tester);
        });

        testWidgets('never comes when today is collected, or for somebody who hides the streak', (tester) async {
          await open(tester, there, null, real: told(), greets: true);
          await wait(tester);
          expect(greeting, findsNothing);
          await close(tester);
          final router = await open(tester, there, '/settings', real: waits(6), greets: true);
          await tapper(tester)(find.byKey(const ValueKey('streak')));
          router.go('/home');
          await wait(tester);
          await wait(tester);
          expect(greeting, findsNothing);
          expect(find.byKey(const ValueKey('streak-row')), findsNothing);
          expect(
            find.bySemanticsLabel(RegExp('2 to collect')),
            findsOneWidget,
            reason: 'the balance still tells that something waits',
          );
          await close(tester);
        });

        testWidgets('fits a small phone with large text, and welcomes someone back', (tester) async {
          await open(
            tester,
            there,
            null,
            text: 2,
            real: told(streak: 0, best: 9, waiting: {'day': 1, 'hearts': 10}),
            greets: true,
          );
          await wait(tester);
          expect(find.text('Welcome back'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await close(tester);
        });
      });

      testWidgets('an ad earns what the server says, once Google has confirmed it', (tester) async {
        final ads = FakeAds(AdEnd.closed);
        await open(
          tester,
          there,
          '/hearts',
          real: told(ad: _offer()),
          ads: ads,
        );
        final tap = tapper(tester);
        final watch = find.byKey(const ValueKey('watch'));
        expect(find.text('Every 30 min · Up to 3 a day'), findsOneWidget);
        expect(find.text('Watch ad for 5 Hearts'), findsOneWidget);
        expect(find.byKey(const ValueKey('ad-soon')), findsNothing);
        await tap(watch);
        expect(find.text('Closed early. No Hearts this time'), findsOneWidget);
        expect(find.text('60 Hearts'), findsOneWidget);
        await tester.pump(const Duration(seconds: 6));

        ads.end = AdEnd.watched;
        await tap(watch, settle: false);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('On its way…'), findsOneWidget);
        expect(find.text('60 Hearts'), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(find.text('65 Hearts'), findsOneWidget);
        expect(find.text('Available in 30 min'), findsOneWidget);
        expect(watch, findsNothing);
        await tester.pump(const Duration(seconds: 6));
        await close(tester);
      });

      testWidgets('an ad that isn’t there, a late word from Google, and a day that is full', (tester) async {
        final ads = FakeAds(AdEnd.none);
        await open(
          tester,
          there,
          '/hearts',
          real: told(ad: _offer()),
          ads: ads,
        );
        final tap = tapper(tester);
        final watch = find.byKey(const ValueKey('watch'));
        await tap(watch);
        expect(find.text('No ad right now'), findsOneWidget);
        await tester.pump(const Duration(minutes: 1));
        await tester.pumpAndSettle();
        expect(watch, findsOneWidget);
        (_container.read(walletProvider.notifier) as _Wallet).confirms = false;
        ads.end = AdEnd.watched;
        await tap(watch, settle: false);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(find.text('Your Hearts are on their way'), findsOneWidget);
        await tester.pump(const Duration(seconds: 6));
        await close(tester);
        await open(
          tester,
          there,
          '/hearts',
          real: told(ad: _offer(left: 0)),
          ads: ads,
        );
        expect(find.text('See you tomorrow'), findsOneWidget);
        await close(tester);
      });

      testWidgets('the question about ads can be answered again, but only where there is one', (tester) async {
        final ads = FakeAds(AdEnd.closed);
        final again = find.byKey(const ValueKey('ad-choices'));
        await open(
          tester,
          there,
          '/settings',
          real: told(ad: _offer()),
          ads: ads,
        );
        expect(again, findsNothing);
        await close(tester);
        await open(
          tester,
          there,
          '/settings',
          real: told(ad: _offer()),
          ads: ads,
          stored: {'ad-choices': 'yes'},
        );
        await tapper(tester)(again);
        expect(ads.askedAgain, 1);
        await close(tester);
        await open(tester, there, '/settings', real: told(), stored: {'ad-choices': 'yes'});
        expect(again, findsNothing, reason: 'a build without ads');
        await close(tester);
      });

      testWidgets('packs can be seen but not bought yet, and what isn’t drawn says so', (tester) async {
        final router = await open(tester, there, '/hearts', real: told());
        expect(find.text('60 Hearts'), findsOneWidget);
        expect(find.textContaining(r'$'), findsNothing);
        expect(find.byKey(const ValueKey('watch')), findsNothing);
        expect(find.text('Buy Hearts'), findsOneWidget);
        expect(find.text('Soon'), findsNWidgets(4));
        await tapper(tester)(find.byKey(const ValueKey('ad-soon')));
        expect(find.text('Ads for Hearts open soon'), findsOneWidget);
        await tester.pump(const Duration(seconds: 6));
        await tapper(tester)(find.byKey(const ValueKey('pack-trio')));
        expect(find.text('Heart packs open soon'), findsOneWidget);
        expect(find.text('60 Hearts'), findsOneWidget);
        await tester.pump(const Duration(seconds: 6));
        expect(find.byKey(const ValueKey('try-states')), findsNothing);
        router.go('/shop');
        await tester.pumpAndSettle();
        expect(find.text('Opens soon'), findsNWidgets(4));
        expect(find.text('200'), findsOneWidget);
        for (final later in const ['bow', 'moon']) {
          router.go('/shop-item?id=$later');
          await tester.pumpAndSettle();
          expect(find.text('Opens soon'), findsOneWidget);
          expect(find.byKey(const ValueKey('unlock')), findsNothing);
        }
        router.go('/shop-item?id=bunny');
        await tester.pumpAndSettle();
        expect(find.text('140'), findsOneWidget);
        expect(find.byKey(const ValueKey('buy-hearts')), findsOneWidget);
        expect(find.byKey(const ValueKey('way-visit')), findsOneWidget);
        expect(find.descendant(of: find.byKey(const ValueKey('way-ad')), matching: find.text('Soon')), findsOneWidget);
        await close(tester);
      });

      testWidgets(
        'what someone has stands at the same place on every tab, as high as the settings and flush with the cards',
        (tester) async {
          final router = await open(tester, there, '/home', real: told());
          // The capsule itself. What can be tapped is larger.
          final capsule = find.descendant(
            of: find.byKey(const ValueKey('balance')).hitTestable(),
            matching: find.byWidgetPredicate((widget) => widget is Container && widget.decoration is ShapeDecoration),
          );
          final places = <Rect>{};
          for (final tab in const ['/home', '/widgets', '/shop', '/personalize']) {
            router.go(tab);
            await tester.pumpAndSettle();
            final pill = tester.getRect(capsule);
            expect((pill.right, pill.height), (393.0 - 20, 40.0), reason: tab);
            places.add(pill);
            if (tab == '/shop') continue;
            final settings = tester.getRect(find.byTooltip('Settings').hitTestable());
            expect(settings.center.dy, pill.center.dy, reason: tab);
            expect(settings.center.dx - 40 / 2, 20, reason: tab);
          }
          expect(places, hasLength(1));
          await tester.tap(find.byTooltip('Settings').hitTestable());
          await tester.pumpAndSettle();
          expect(_place(router), '/settings');
          await close(tester);
        },
      );

      for (final (phone, edge) in const [('an iPhone', 34.0), ('a phone with buttons', 48.0), ('no edge', 0.0)]) {
        testWidgets('messages on a tab stand above the bar with the tabs, on $phone', (tester) async {
          tester.view.padding = tester.view.viewPadding = FakeViewPadding(top: 59, bottom: edge);
          addTearDown(tester.view.reset);
          final router = await open(tester, there, '/shop', real: told());
          // The bar that can be seen. The words behind it fade out a little higher.
          final bar = tester.getRect(
            find.descendant(
              of: find.byType(SlidingTabs),
              matching: find.byWidgetPredicate((w) => w is Container && w.decoration is ShapeDecoration),
            ),
          );
          Rect note(String words) =>
              tester.getRect(find.ancestor(of: find.text(words), matching: find.byType(Material)).first);
          await tester.tap(find.byKey(const ValueKey('shelf-hearts')));
          await tester.pumpAndSettle();
          await tapper(tester)(find.byKey(const ValueKey('pack-trio')));
          expect(bar.top - note('Heart packs open soon').bottom, closeTo(12, 0.1));
          await tester.pump(const Duration(seconds: 6));
          await tapper(tester)(find.byKey(const ValueKey('ad-soon')));
          expect(bar.top - note('Ads for Hearts open soon').bottom, closeTo(12, 0.1));
          await tester.pump(const Duration(seconds: 6));
          // Elsewhere there is no bar, and it stands low.
          router.go('/hearts');
          await tester.pumpAndSettle();
          await tapper(tester)(find.byKey(const ValueKey('pack-trio')));
          expect(note('Heart packs open soon').bottom, greaterThan(bar.top));
          await close(tester);
        });
      }

      testWidgets('the shop is one page: a tap scrolls there, and the choice follows a finger', (tester) async {
        await open(tester, there, '/shop', real: told());
        bool isChosen(String shelf) =>
            tester.getSemantics(find.byKey(ValueKey('shelf-$shelf'))).flagsCollection.isSelected.toBoolOrNull() ??
            false;
        String chosen() => const ['avatars', 'extras', 'hearts'].where(isChosen).single;
        final semantics = tester.ensureSemantics();
        await tester.pump();
        final under = tester.getRect(find.byKey(const ValueKey('shelf-extras'))).bottom;
        expect(chosen(), 'avatars');
        await tester.tap(find.text('Extras'));
        await tester.pumpAndSettle();
        expect(chosen(), 'extras');
        expect(tester.getRect(find.text('Finishing touches')).top, inInclusiveRange(under, under + 50));
        await tester.tap(find.byKey(const ValueKey('shelf-hearts')));
        await tester.pumpAndSettle();
        expect(chosen(), 'hearts');
        expect(tester.getRect(find.text('Get Hearts')).top, inInclusiveRange(under, under + 50));
        final list = find.byKey(const PageStorageKey('shop'));
        await tester.drag(list, const Offset(0, 420));
        await tester.pumpAndSettle();
        expect(chosen(), 'extras');
        await tester.drag(list, const Offset(0, 900));
        await tester.pumpAndSettle();
        expect(chosen(), 'avatars');
        await tapper(tester)(find.byKey(const ValueKey('to-streak')));
        expect(_place(_container.read(routerProvider)), '/streak');
        semantics.dispose();
        await close(tester);
      });

      testWidgets('an avatar is unlocked, worn and taken off again', (tester) async {
        await open(tester, there, '/shop-item?id=bunny', real: told(balance: 260));
        final tap = tapper(tester);
        final shop = _container.read(walletProvider.notifier) as _Wallet;
        final moly = _container.read(molyProvider.notifier) as _Fixed;
        await tap(find.text('Unlock for 200 Hearts'));
        expect(shop.unlocked, [ShopItem.bunny]);
        expect(_ears.heard, [MolySound.celebrate]);
        expect(find.text('60 Hearts left'), findsOneWidget);
        await tap(find.byKey(const ValueKey('wear-now')));
        expect(moly.done, ['dress bunny']);
        expect(find.text('Wearing'), findsOneWidget);
        expect(find.textContaining('Sample'), findsNothing);
        await tap(find.byKey(const ValueKey('take-off')));
        expect(moly.done, ['dress bunny', 'dress null']);
        expect(find.byKey(const ValueKey('wear')), findsOneWidget);
        await close(tester);
      });

      testWidgets('what the server refuses is said, and changes nothing', (tester) async {
        await open(tester, there, '/shop-item?id=cocoa', real: told(balance: 260));
        final tap = tapper(tester);
        (_container.read(walletProvider.notifier) as _Wallet).fails = const ApiFailure('PRICE_CHANGED');
        await tap(find.byKey(const ValueKey('unlock')));
        expect(find.text('The price has just changed. Have another look.'), findsOneWidget);
        expect(find.text('Unlocked!'), findsNothing);
        await tester.pump(const Duration(seconds: 6));
        await close(tester);
        await open(tester, there, '/shop-item?id=cocoa', real: told(balance: 0, owned: {'cocoa'}));
        (_container.read(molyProvider.notifier) as _Fixed).dressFails = const ApiFailure(ApiFailure.offline);
        await tap(find.byKey(const ValueKey('wear')));
        expect(find.textContaining('You seem to be offline'), findsOneWidget);
        expect(find.byKey(const ValueKey('wear')), findsOneWidget);
        await tester.pump(const Duration(seconds: 6));
        await close(tester);
      });

      MolyState inBunny() => MolyState(
        phase: Phase.paired,
        profile: Profile.fromJson({
          ...profileJson,
          'look': {...look, 'avatar': 'bunny'},
        }),
        pair: Pair.fromJson(pairJson(myAvatar: 'bunny', theirAvatar: 'cocoa', kinds: all)),
        syncedAt: DateTime.now(),
      );

      testWidgets('the character page offers the avatars someone owns, and hides the outfits below them', (
        tester,
      ) async {
        await open(tester, inBunny(), '/character', real: told(owned: {'bunny', 'cocoa'}));
        tester.view.physicalSize = const Size(393, 2600);
        await tester.pumpAndSettle();
        final tap = tapper(tester);
        bool chosen(int which) => tester
            .getSemantics(find.bySemanticsLabel('Character $which of 4'))
            .flagsCollection
            .isSelected
            .toBoolOrNull()!;
        final semantics = tester.ensureSemantics();
        await tester.pump();
        expect(chosen(3), isTrue);
        expect(find.text('Outfit'), findsNothing);
        expect(find.text('Patterned outfits'), findsNothing);
        expect(find.text('Skin'), findsOneWidget);
        await tap(find.bySemanticsLabel('Character 2 of 4'));
        expect(chosen(2), isTrue);
        expect(find.text('Outfit'), findsOneWidget);
        // An outfit from a plan that is only tried doesn't stand in the way of an avatar.
        await tap(find.byKey(const ValueKey('outfit-picnic')));
        expect(find.text('See plans'), findsOneWidget);
        await tap(find.bySemanticsLabel('Character 4 of 4'));
        expect(find.text('See plans'), findsNothing);
        await tap(find.text('That’s me'));
        final saved = (_container.read(molyProvider.notifier) as _Fixed).looks.single;
        expect(saved.choices, {...look, 'base': 'kit', 'avatar': 'cocoa'});
        semantics.dispose();
        await close(tester);
      });

      testWidgets('outfits are shown on the characters, not hidden below an avatar', (tester) async {
        await open(tester, inBunny(), '/plans', real: told(owned: {'bunny'}));
        await tester.pumpAndSettle();
        final shown = tester.widgetList<MolyCharacter>(
          find.descendant(of: find.byType(CoupleScene), matching: find.byType(MolyCharacter)),
        );
        expect([for (final person in shown) person.look.avatar], [null, null]);
        expect([for (final person in shown) person.look.choices['outfitColor']], ['rose', 'rose']);
        await close(tester);
      });

      testWidgets('both avatars sit in the room, and in the collection one’s own character waits', (tester) async {
        final router = await open(tester, inBunny(), '/home', real: told(owned: {'bunny'}));
        Iterable<String?> worn(Finder where) => tester
            .widgetList<MolyCharacter>(find.descendant(of: where, matching: find.byType(MolyCharacter)))
            .map((person) => person.look.avatar);
        expect(worn(find.byType(CoupleScene)), ['cocoa', 'bunny']);
        router.go('/collection');
        await tester.pumpAndSettle();
        expect(worn(find.byKey(const ValueKey('item-you'))), [null]);
        expect(worn(find.byKey(const ValueKey('item-bunny'))), ['bunny']);
        await tester.tap(find.byKey(const ValueKey('item-you')));
        await tester.pumpAndSettle();
        expect((_container.read(molyProvider.notifier) as _Fixed).done, ['dress null']);
        await close(tester);
      });

      testWidgets('the pages say what the server said', (tester) async {
        final router = await open(tester, there, '/streak', real: told(streak: 1, best: 9, returned: true));
        expect(find.text('Welcome back'), findsOneWidget);
        expect(find.text('Your best: 9 days'), findsOneWidget);
        expect(find.text('Day 1 of 7'), findsOneWidget);
        router.go('/achievements');
        await tester.pumpAndSettle();
        expect(find.text('1 of 5 unlocked'), findsOneWidget);
        expect(find.text('Send a hug on 3 days.'), findsOneWidget);
        await close(tester);
      });

      testWidgets('the shop closes when the server turns out to have none', (tester) async {
        await open(tester, there, '/home', real: told());
        List<String> tabs() => [
          for (final (_, name) in tester.widget<SlidingTabs>(find.byType(SlidingTabs)).tabs) name,
        ];
        expect(tabs(), ['Home', 'Widgets', 'Shop', 'Personalize']);
        (_container.read(walletProvider.notifier) as _Wallet).lose();
        await tester.pumpAndSettle();
        expect(tabs(), ['Home', 'Widgets', 'Personalize']);
        expect(find.byKey(const ValueKey('streak-row')), findsNothing);
        await tester.tap(find.text('Personalize').last);
        await tester.pumpAndSettle();
        expect(_place(_container.read(routerProvider)), '/personalize');
        expect(tester.widget<SlidingTabs>(find.byType(SlidingTabs)).here, 2);
        await close(tester);
      });
    });

    test('prices and quiet words can be read in every theme', () {
      for (final palette in molyPalettes.values) {
        final theme = molyTheme(palette);
        final colors = theme.colorScheme;
        final heart = theme.extension<MolyStyle>()!.heart;
        final tag = heart.withValues(alpha: 0.12).over(colors.secondary);
        expect(contrast(colors.primary, tag), greaterThanOrEqualTo(4.5), reason: '${palette.id}, price');
        expect(contrast(colors.onSurface, tag), greaterThanOrEqualTo(4.5), reason: '${palette.id}, cost');
        final ground = Color.alphaBlend(colors.onSurface.withValues(alpha: 0.07), colors.secondary);
        final words = Color.alphaBlend(colors.onSurface.withValues(alpha: 0.86), ground);
        expect(contrast(words, ground), greaterThanOrEqualTo(4.5), reason: '${palette.id}, waiting');
      }
    });
  });

  testWidgets('delete account, code step: fits at 200% text, and six digits alone delete nothing', (tester) async {
    await open(tester, paired(pair()), '/delete-account', text: 2);
    await tester.ensureVisible(find.text('Email me a code'));
    await tester.tap(find.text('Email me a code'));
    await tester.pumpAndSettle();
    // _Fixed has no server: anything beyond typing would throw.
    await tester.enterText(find.byKey(const ValueKey('code')), '123456');
    await tester.pumpAndSettle();
    expect(find.text('Delete my account'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('a widget tap opens the partner with home underneath', (tester) async {
    final router = await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/home/partner');
    expect(router.canPop(), isTrue);
    router.pop();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/home');
    await close(tester);
  });

  testWidgets('a widget tap that arrives before the first screen is kept', (tester) async {
    EarlyLink.listen();
    const message = MethodCall('pushRouteInformation', {'location': 'moly://app/home/partner'});
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/navigation',
      const JSONMethodCodec().encodeMethodCall(message),
      null,
    );
    final router = await open(tester, paired(pair(theirs: statusJson('AWAKE'))), null);
    expect(router.state.uri.path, '/home/partner');
    await close(tester);
  });

  testWidgets('the stage decides which screens open', (tester) async {
    final router = await open(tester, const MolyState(phase: Phase.signedOut), '/home');
    expect(router.state.uri.path, '/welcome');
    await close(tester);
  });

  testWidgets('the first screen leads to a new account, to signing in and straight into the app', (tester) async {
    final router = await open(tester, const MolyState(phase: Phase.signedOut), null);
    final tap = tapper(tester);
    bool typing() => tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;
    await tap(find.text('Create account'), settle: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(typing(), isFalse, reason: 'the keyboard waits for the page');
    await tester.pumpAndSettle();
    expect(typing(), isTrue);
    expect(router.state.uri.toString(), '/sign-in?new=1');
    router.pop();
    await tester.pumpAndSettle();
    await tap(find.textContaining('Already have an account?'));
    expect(router.state.uri.toString(), '/sign-in');
    router.pop();
    await tester.pumpAndSettle();
    await tap(find.text('Continue as guest'));
    expect((_container.read(molyProvider.notifier) as _Fixed).enteredPreview, isTrue);
    await close(tester);
  });

  group('the guide', () {
    const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
    final next = find.byKey(const ValueKey('next'));
    final skip = find.byKey(const ValueKey('skip'));
    final guest = MolyState(
      phase: Phase.guest,
      profile: me,
      pair: pair(theirs: statusJson('AWAKE'), kinds: all),
    );

    testWidgets('opens once for someone new, and skipping it is enough', (tester) async {
      final router = await open(tester, const MolyState(), null);
      final moly = _container.read(molyProvider.notifier) as _Fixed;
      moly.show(const MolyState(phase: Phase.signedOut));
      await tester.pumpAndSettle();
      expect(_place(router), '/welcome');
      expect(await _container.read(vaultProvider).guideDue, isTrue, reason: 'also when Moly is closed before home');
      moly.show(guest);
      await tester.pumpAndSettle();
      expect(_place(router), '/guide');
      await tester.tap(skip);
      await tester.pumpAndSettle();
      expect(_place(router), '/home');
      expect(await _container.read(vaultProvider).guideDue, isFalse);

      // Signing out and in again on this phone is nothing new.
      moly.show(const MolyState(phase: Phase.signedOut));
      await tester.pumpAndSettle();
      moly.show(paired(pair()));
      await tester.pumpAndSettle();
      expect(_place(router), '/home');
      await close(tester);
    });

    testWidgets('leaves everybody else alone', (tester) async {
      for (final due in const [null, false]) {
        final router = await open(tester, paired(pair()), null, guideDue: due);
        expect(_place(router), '/home');
        await close(tester);
      }
    });

    testWidgets('waits for the page about the two of you, and for someone who comes from the widget', (tester) async {
      final router = await open(tester, paired(pair(), justPaired: true), null, guideDue: true);
      expect(_place(router), '/together');
      (_container.read(molyProvider.notifier) as _Fixed).show(paired(pair()));
      await tester.pumpAndSettle();
      expect(_place(router), '/guide');
      router.go('/home/partner');
      await tester.pumpAndSettle();
      expect(_place(router), '/home/partner');
      await close(tester);
    });

    testWidgets('shows every step with a picture and where to tap', (tester) async {
      final iPhone = defaultTargetPlatform == TargetPlatform.iOS;
      final router = await open(tester, paired(pair()), null, guideDue: true);
      final seen = <String>[];
      for (var page = 0; page < 20 && find.byType(PageView).evaluate().isNotEmpty; page++) {
        if (find.byType(GuideCouple).evaluate().isNotEmpty) {
          seen.add('couple');
          for (final shot in const ['ios_his', 'ios_home']) {
            await tester.runAsync(() => rootBundle.load('assets/images/guide_$shot.webp'));
          }
        }
        for (final phone in tester.widgetList<GuidePhone>(find.byType(GuidePhone))) {
          seen.add(phone.shot);
          await tester.runAsync(() => rootBundle.load('assets/images/guide_${phone.shot}.webp'));
          if (phone.step case final step?) {
            expect(const Rect.fromLTRB(0, 0, 1, 1).intersect(step.tap), step.tap, reason: 'on the screen');
            expect(find.text(step.title), findsOneWidget);
          }
        }
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
      expect(
        seen,
        iPhone
            ? ['couple', 'ios_hold', 'ios_edit', 'ios_menu', 'ios_find', 'ios_size']
            : ['android_home', 'android_add', 'android_ask'],
      );
      expect(_place(router), iPhone ? '/home' : '/widgets', reason: 'where Android adds it');
      expect(_container.read(guideProvider), isFalse);
      await close(tester);
    }, variant: phones);

    testWidgets('a finger turns the pages, and going back turns them back', (tester) async {
      await open(tester, paired(pair()), null, guideDue: true);
      expect(find.text('Share a moment'), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 900);
      await tester.pumpAndSettle();
      expect(find.text('Send some love'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^2 of ')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Share a moment'), findsOneWidget);
      // Two quick taps are two pages.
      await tester.tap(next);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('On your home screen'), findsOneWidget);
      await close(tester);
    }, variant: phones);

    testWidgets('its first page shows one moment after another, and shares none', (tester) async {
      await open(tester, paired(pair(kinds: all)), '/guide');
      expect(find.text('Love you'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2400));
      await tester.pumpAndSettle();
      expect(find.text('Free for a call'), findsOneWidget);
      expect((_container.read(molyProvider.notifier) as _Fixed).done, isEmpty);
      await close(tester);
    });

    testWidgets('its couple is a girl and a boy, whoever is looking', (tester) async {
      await open(tester, paired(pair(kinds: all)), '/guide');
      final CoupleScene(pair: Pair(:me, :partner)) = tester.widget<CoupleScene>(find.byType(CoupleScene));
      expect((me.look.choices['base'], partner.look.choices['base']), ('bun', 'kit'));
      await close(tester);
    });

    testWidgets('on an iPhone the page is bright behind the pink phones, and only there', (tester) async {
      for (final (place, bright) in const [
        ('?at=0', 0),
        ('?at=1', 0),
        ('?at=2', 1),
        ('?at=3', 1),
        ('?part=steps', 1),
      ]) {
        await open(tester, paired(pair(kinds: all)), '/guide$place');
        expect(tester.widget<AnimatedOpacity>(find.byKey(const ValueKey('bright'))).opacity, bright, reason: place);
        await close(tester);
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('on an iPhone each of the two phones shows its widget in full', (tester) async {
      for (final size in const [Size(320, 568), Size(375, 667), Size(402, 874), Size(440, 956), Size(1024, 1366)]) {
        await open(tester, paired(pair()), '/guide?part=widget', size: size);
        final area = tester.getRect(find.byType(GuideCouple));
        final [his, hers] = [
          for (final shot in const ['ios_his', 'ios_home'])
            tester.getRect(
              find.byWidgetPredicate((widget) => widget is Image && '${widget.image}'.contains('guide_$shot.')),
            ),
        ];
        Rect widgetOn(Rect screen) => Rect.fromLTRB(
          screen.left + 0.065 * screen.width,
          screen.top + 0.103 * screen.height,
          screen.right - 0.065 * screen.width,
          screen.top + 0.291 * screen.height,
        );
        expect(widgetOn(his).bottom, lessThan(hers.top), reason: '$size: the front one covers it');
        if (size.height > 600) {
          expect(area.bottom - widgetOn(hers).bottom, greaterThan(40), reason: '$size: it fades out');
        }
        for (final place in [widgetOn(his), widgetOn(hers)]) {
          expect(place.left, greaterThanOrEqualTo(area.left), reason: '$size');
          expect(place.right, lessThanOrEqualTo(area.right), reason: '$size');
        }
        await close(tester);
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('can be read again from the settings', (tester) async {
      final router = await open(tester, paired(pair()), '/settings');
      await tapper(tester)(find.byKey(const ValueKey('guide')));
      expect(_place(router), '/guide');
      await tester.tap(skip);
      await tester.pumpAndSettle();
      expect(_place(router), '/settings');
      await close(tester);
    });

    testWidgets('begins with the widget for two who just found each other', (tester) async {
      final router = await open(tester, paired(pair(), justPaired: true), null, guideDue: false);
      await tapper(tester)(find.text('Add widget'));
      expect(_place(router), '/guide?part=widget');
      expect(find.text('See Juno without opening Moly.'), findsOneWidget);
      await close(tester);
    });

    testWidgets('a step shows only the part of the phone where the finger goes', (tester) async {
      final marks = find.byWidgetPredicate((widget) => '${widget.runtimeType}' == '_TapHere');
      final iPhone = defaultTargetPlatform == TargetPlatform.iOS;
      for (final size in const [Size(320, 568), Size(375, 667), Size(402, 780), Size(1024, 1366)]) {
        for (var at = 0; at < (iPhone ? 5 : 2); at++) {
          await open(tester, paired(pair()), '/guide?part=steps&at=$at', size: size);
          final place = tester.getRect(find.byType(GuidePhone));
          final mark = tester.getRect(find.descendant(of: find.byType(GuidePhone), matching: marks));
          expect(place.contains(mark.topLeft), isTrue, reason: '$at on $size: $mark in $place');
          expect(place.contains(mark.bottomRight), isTrue, reason: '$at on $size: $mark in $place');
          final screen = tester.getSize(find.descendant(of: find.byType(GuidePhone), matching: find.byType(Image)));
          expect(screen.height / screen.width, closeTo((iPhone ? 1391 : 1422) / 640, 0.01));
          final frame = tester.getSize(
            find.descendant(of: find.byType(GuidePhone), matching: find.byType(Container)).first,
          );
          expect(screen.width / frame.width, closeTo(0.944, 0.01), reason: 'a thin frame on both sides');
          final part = tester.getSize(
            find.descendant(of: find.byType(GuidePhone), matching: find.byType(ClipRect)).first,
          );
          expect(part.height, lessThan(screen.height * 0.75), reason: 'close enough to see what to tap');
          await close(tester);
        }
      }
    }, variant: phones);
  });

  group('the characters', () {
    /// Whether anything still moves, a while after the page has come up.
    Future<bool> moving(WidgetTester tester) async {
      for (var i = 0; i < 12; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40))); // their pictures
        await tester.pump(const Duration(milliseconds: 100));
      }
      // Between two frames of calm movement nothing is planned for a moment.
      await tester.binding.delayed(const Duration(milliseconds: 40));
      return tester.binding.hasScheduledFrame;
    }

    testWidgets('breathe on the page in sight, and only there', (tester) async {
      final router = await open(tester, paired(pair(theirs: statusJson('AWAKE'))), null, lively: true);
      expect(await moving(tester), isTrue);
      expect(find.byType(LivelyPicture), findsNWidgets(2));
      router.go('/widgets');
      expect(await moving(tester), isFalse, reason: 'nobody sees them now');
      router.go('/home');
      expect(await moving(tester), isTrue);
      unawaited(router.push('/settings'));
      expect(await moving(tester), isFalse, reason: 'another page lies above');
      await close(tester);
    });

    testWidgets('sit still for someone who asked for less motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await open(tester, paired(pair(theirs: statusJson('AWAKE'))), null, lively: true);
      expect(await moving(tester), isFalse);
      expect(find.byType(LivelyPicture), findsNothing);
      await close(tester);
    });

    testWidgets('a drawing springs at a touch and rests again, and sways while its moment is shared', (tester) async {
      Future<void> show({required bool sways}) => tester.pumpWidget(
        ProviderScope(
          overrides: [livelyProvider.overrideWithValue(true)],
          child: Center(
            child: LivelyThing(
              sways: sways,
              child: const SizedBox.square(dimension: 50, child: ColoredBox(color: Colors.pink)),
            ),
          ),
        ),
      );
      final box = find.byType(ColoredBox);
      double height() {
        final drawn = tester.renderObject<RenderBox>(box).getTransformTo(null);
        return MatrixUtils.transformRect(drawn, Offset.zero & const Size.square(50)).height;
      }

      await show(sways: false);
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.tap(box);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      expect(height(), lessThan(48));
      await tester.pumpAndSettle();
      expect(height(), closeTo(50, 0.2));
      await show(sways: true);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.binding.delayed(const Duration(milliseconds: 40));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pumpWidget(const SizedBox());
    });

    test('everybody has a drawing for every pose, and it comes with the app', () async {
      expect(Pose.of(Status.fromJson(statusJson('EATING'))), Pose.eating);
      for (final (people, layers) in [
        (manifest.options['base']!, ['', '_skin', '_hairColor', '_outfitColor']),
        (manifest.options['avatar']!, ['', '_skin', '_hairColor']), // they bring their own clothes
      ]) {
        for (final person in people) {
          for (final pose in Pose.values) {
            for (final layer in layers) {
              // Out of the app's own files. A folder that isn't listed in pubspec.yaml would be missing here.
              final file = await rootBundle.load('assets/characters/$person/${pose.asset}$layer.webp');
              expect(file.lengthInBytes, greaterThan(500), reason: '$person ${pose.asset}$layer');
            }
          }
        }
      }
    });

    test('keep their feet on the ground, and never jump', () {
      for (final pose in Pose.values) {
        final life = Liveliness(pose);
        var last = life.at(0.5, 0.1);
        var widest = 0.0;
        for (var frame = 0; frame < 60 * 20; frame++) {
          life.pass(1 / 60);
          expect(life.at(0.4, Liveliness.feet).distance, 0, reason: '$pose');
          final head = life.at(0.5, 0.1);
          expect((head - last).distance, lessThan(0.002), reason: '$pose moves softly');
          widest = max(widest, head.distance);
          last = head;
        }
        expect(widest, inInclusiveRange(0.008, 0.045), reason: '$pose can be seen, and is not wild');
      }
    });

    test('spring when they change, and come to rest again', () {
      final (life, calm) = (Liveliness(Pose.neutral), Liveliness(Pose.neutral));
      life.spring();
      double apart() => (life.at(0.5, 0.1) - calm.at(0.5, 0.1)).distance;
      var most = 0.0;
      for (var frame = 0; frame < 90; frame++) {
        life.pass(1 / 60);
        calm.pass(1 / 60);
        most = max(most, apart());
      }
      expect(most, greaterThan(0.02));
      expect(apart(), lessThan(0.0005));
    });

    test('have a hand to wave, a heart to beat and a phone to ring', () {
      for (final someone in [
        for (final base in manifest.options['base']!) Look({'base': base}),
        for (final avatar in manifest.options['avatar']!) Look({'base': 'bun', 'avatar': avatar}),
      ]) {
        final base = someone.key;
        for (final (pose, doing) in const [
          (Pose.awake, Doing.wave),
          (Pose.heartHug, Doing.beat),
          (Pose.freeForCall, Doing.ring),
          (Pose.needHug, Doing.reach),
        ]) {
          final details = Detail.of(someone, pose);
          expect(details.map((detail) => detail.doing), everyElement(doing), reason: '$base $pose');
          expect(details, isNotEmpty);
          for (final detail in details) {
            double far(double x, double y) =>
                [for (var t = 0.0; t < 6; t += 0.05) detail.at(x, y, t).distance].reduce(max);
            expect(far(detail.x + 0.04, detail.y - 0.02), greaterThan(0.002), reason: '$base $pose moves');
            expect(far(0.5, 0.94), lessThan(0.001), reason: 'and nothing far away does');
          }
        }
      }
      expect(Detail.of(Look(const {'base': 'somebody new'}), Pose.awake), isEmpty);
      // Someone in an avatar that this app doesn't know is drawn as the character below it, and moves like that one.
      expect(
        Detail.of(Look(const {'base': 'kit', 'avatar': 'later'}), Pose.awake),
        Detail.of(Look(const {'base': 'kit'}), Pose.awake),
      );
    });
  });

  group('the opening', () {
    testWidgets('plays to its end, with the name and a few words, and then gives way', (tester) async {
      final router = await open(tester, const MolyState(phase: Phase.signedOut), null, intro: true);
      expect(router.state.uri.path, '/splash');
      expect(tester.takeException(), isNull);
      double shown(String text) =>
          tester.widget<Opacity>(find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first).opacity;
      expect(shown('y'), lessThan(0.1), reason: 'the letters come one after the other');
      await tester.pump(const Duration(milliseconds: 1300));
      for (final text in ['M', 'o', 'l', 'y', 'Little moments of love.']) {
        expect(shown(text), 1, reason: text);
      }
      expect(router.state.uri.path, '/splash');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/welcome');
      await close(tester);
    });

    testWidgets('ends at a tap', (tester) async {
      final router = await open(tester, const MolyState(phase: Phase.signedOut), null, intro: true);
      await tester.tapAt(const Offset(200, 600));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/welcome');
      await close(tester);
    });

    testWidgets('is left out for someone who comes from the widget', (tester) async {
      EarlyLink.listen();
      const message = MethodCall('pushRouteInformation', {'location': 'moly://app/home/partner'});
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/navigation',
        const JSONMethodCodec().encodeMethodCall(message),
        null,
      );
      final router = await open(tester, paired(pair(theirs: statusJson('AWAKE'))), null, intro: true);
      expect(router.state.uri.path, '/home/partner');
      await close(tester);

      // The same while the opening is already playing.
      final playing = await open(tester, paired(pair(theirs: statusJson('AWAKE'))), null, intro: true);
      expect(playing.state.uri.path, '/splash');
      playing.go('/home/partner');
      await tester.pumpAndSettle();
      expect(playing.state.uri.path, '/home/partner');
      playing.pop();
      await tester.pumpAndSettle();
      expect(playing.state.uri.path, '/home');
      await close(tester);
    });

    testWidgets('fits with 200% text and on its side', (tester) async {
      for (final size in const [Size(320, 568), Size(740, 340)]) {
        await open(tester, const MolyState(phase: Phase.signedOut), null, intro: true, text: 2, size: size);
        await tester.pump(const Duration(milliseconds: 1500));
        expect(tester.takeException(), isNull);
        await close(tester);
      }
    });

    testWidgets('keeps beating while the phone waits, and says when there is no connection', (tester) async {
      await open(tester, const MolyState(), null, intro: true);
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      expect(find.text('Try again'), findsNothing);
      (_container.read(molyProvider.notifier) as _Fixed).show(const MolyState(offline: true));
      await tester.pumpAndSettle();
      expect(find.text('Try again'), findsOneWidget);
      await close(tester);
    });
  });

  testWidgets('a page that leaves stays as it was until it is gone', (tester) async {
    final looking = MolyState(
      phase: Phase.guest,
      profile: me,
      pair: pair(theirs: statusJson('AWAKE')),
    );
    final router = await open(tester, looking, null);
    unawaited(router.push('/settings'));
    await tester.pumpAndSettle();
    await tapper(tester)(find.byKey(const ValueKey('exit-preview')), settle: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final leaving = find.byType(SettingsScreen);
    expect(find.descendant(of: leaving, matching: find.text('Exit preview')), findsOneWidget);
    expect(find.descendant(of: leaving, matching: find.byTooltip('Back')), findsOneWidget);
    expect(find.text('Log out'), findsNothing);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/welcome');
    expect(leaving, findsNothing);
    await close(tester);
  });

  testWidgets('a new account needs the box ticked, which is never ticked in advance', (tester) async {
    final router = await open(tester, const MolyState(phase: Phase.signedOut), '/sign-in?new=1');
    await tester.pumpAndSettle();
    final moly = _container.read(molyProvider.notifier) as _Fixed;
    final tap = tapper(tester);
    final box = find.byKey(const ValueKey('agree'));
    bool ticked() => tester.widget<Checkbox>(box).value!;
    final send = find.widgetWithText(MolyButton, 'Send code');
    final reminder = find.text('Please tick the box to go on');
    bool locked() => find.descendant(of: send, matching: find.byIcon(Icons.lock_outline_rounded)).evaluate().isNotEmpty;
    expect(ticked(), isFalse);
    expect(locked(), isTrue);
    await tester.enterText(find.byKey(const ValueKey('email')), 'robin@example.com');
    expect(reminder, findsNothing);
    await tap(send);
    expect(reminder, findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(reminder, findsNothing, reason: 'it goes by itself');
    // The keyboard's own key is no way around it.
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();
    expect(reminder, findsOneWidget);
    await tap(reminder);
    expect(moly.codes, 0);

    // Both texts can be read first, and nothing that was typed is lost.
    for (final (link, path, words) in [
      ('Terms\u00A0of\u00A0Use', '/terms', 'Who can use Moly'),
      ('Privacy Policy', '/privacy', 'Your rights'),
    ]) {
      await tester.tapOnText(find.textRange.ofSubstring(link));
      await tester.pumpAndSettle();
      await reading(tester);
      expect(router.state.uri.path, path);
      expect(find.text(words), findsOneWidget);
      expect(find.text('Save or share a copy'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(ticked(), isFalse, reason: 'reading is not agreeing');
    }
    expect(find.text('robin@example.com'), findsOneWidget);

    // The words belong to the box.
    await tester.tapOnText(find.textRange.ofSubstring('years old'));
    await tester.pumpAndSettle();
    expect(ticked(), isTrue);
    expect(locked(), isFalse);
    await tap(send);
    expect(moly.codes, 1);
    await tester.enterText(find.byKey(const ValueKey('code')), '123456');
    await tester.pumpAndSettle();
    expect(moly.verifiedAgreed, isTrue);
    await close(tester);
  });

  testWidgets('the texts are in settings, and a draft says that it is one', (tester) async {
    final router = await open(tester, paired(pair()), '/settings');
    for (final document in LegalText.values) {
      await tapper(tester)(find.byKey(ValueKey(document)));
      await reading(tester);
      expect(router.state.uri.path, document.path);
      final gaps = find.textContaining('[[').evaluate().isNotEmpty;
      expect(find.textContaining('This is a draft'), gaps ? findsOneWidget : findsNothing);
      expect(find.textContaining('Version of December 30, 2026'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
    }
    await close(tester);
  });

  testWidgets('signing up leaves room for the keyboard', (tester) async {
    await open(tester, const MolyState(phase: Phase.signedOut), '/sign-in?new=1');
    await tester.pumpAndSettle();
    final send = find.widgetWithText(MolyButton, 'Send code');
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getBottomLeft(send).dy, lessThan(852 - 336), reason: 'still in sight while typing');
    await close(tester);
  });

  testWidgets('signing in asks too, because an unknown address becomes a new account', (tester) async {
    await open(tester, const MolyState(phase: Phase.signedOut), '/sign-in');
    final moly = _container.read(molyProvider.notifier) as _Fixed;
    final tap = tapper(tester);
    final send = find.widgetWithText(MolyButton, 'Send code');
    expect(find.text('Privacy Policy'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('email')), 'robin@example.com');
    await tap(send);
    expect(moly.codes, 0);
    await tap(find.byKey(const ValueKey('agree')));
    await tap(send);
    expect(moly.codes, 1);
    await tester.enterText(find.byKey(const ValueKey('code')), '123456');
    await tester.pumpAndSettle();
    expect(moly.verifiedAgreed, isTrue);
    await close(tester);
  });

  testWidgets('the email field can be emptied, and says what it is to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, const MolyState(phase: Phase.signedOut), '/sign-in');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Clear'), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('email')), 'robin@example.com');
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Email address')), findsOneWidget);
    await tapper(tester)(find.byTooltip('Clear'));
    expect(find.text('robin@example.com'), findsNothing);
    expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isTrue);
    semantics.dispose();
    await close(tester);
  });

  testWidgets('an unfinished account is asked about the terms before its name is saved', (tester) async {
    await open(tester, const MolyState(phase: Phase.needsCharacter), null);
    await tester.pumpAndSettle();
    final moly = _container.read(molyProvider.notifier) as _Fixed;
    final tap = tapper(tester);
    final create = find.widgetWithText(MolyButton, 'Create account');
    await tester.enterText(find.byKey(const ValueKey('name')), ' Robin ');
    await tap(create);
    expect(find.text('Please tick the box to go on'), findsOneWidget);
    expect(moly.done, isEmpty);
    expect(find.text('Delete my account'), findsOneWidget);
    await tap(find.byKey(const ValueKey('agree')));
    await tap(create);
    expect(moly.done, ['agree', 'save Robin']);
    await close(tester);
  });

  testWidgets('the last step asks for a name, and leads back to the beginning', (tester) async {
    await open(tester, const MolyState(phase: Phase.needsCharacter, agreed: true), null);
    await tester.pumpAndSettle();
    final moly = _container.read(molyProvider.notifier) as _Fixed;
    final tap = tapper(tester);
    expect(find.text('3 of 3'), findsOneWidget);
    expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isTrue);
    expect(find.byKey(const ValueKey('agree')), findsNothing);
    await tap(find.widgetWithText(MolyButton, 'Create account'));
    expect(find.text('What does your partner call you?'), findsOneWidget);
    expect(moly.done, isEmpty);
    await tester.enterText(find.byKey(const ValueKey('name')), 'Robin');
    await tap(find.widgetWithText(MolyButton, 'Create account'));
    expect(moly.done, ['save Robin']);
    await tap(find.byTooltip('Back'));
    expect(moly.done.last, 'log out');
    await close(tester);
  });

  testWidgets('a new account sees the page for its character once', (tester) async {
    final router = await open(tester, MolyState(phase: Phase.unpaired, profile: me, fresh: true), '/pair');
    expect(router.state.uri.path, '/character');
    expect(find.byTooltip('Back'), findsNothing);
    await tapper(tester)(find.text('That’s me'));
    expect(router.state.uri.path, '/pair');
    expect((_container.read(molyProvider.notifier) as _Fixed).done, ['save Robin']);
    await close(tester);
  });

  testWidgets('the heart goes from step to step, and the address can be changed', (tester) async {
    final router = await open(tester, const MolyState(phase: Phase.signedOut), null);
    final tap = tapper(tester);
    await tap(find.text('Create account'));
    final track = find.byType(ProgressTrack);
    double heart() {
      final way = tester.getRect(find.descendant(of: track, matching: find.byType(LayoutBuilder)));
      final icon = find.descendant(of: track, matching: find.byIcon(Icons.favorite_rounded));
      return (tester.getCenter(icon).dx - way.left) / way.width;
    }

    expect(find.text('1 of 3'), findsOneWidget);
    expect(heart(), closeTo(1 / 3, 0.01));
    await tester.enterText(find.byKey(const ValueKey('email')), 'robin@example.com');
    await tap(find.byKey(const ValueKey('agree')));
    await tap(find.text('Send code'));
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.text('robin@example.com'), findsOneWidget);
    expect(heart(), closeTo(2 / 3, 0.01));

    // The keyboard is there without another tap.
    bool typing() => tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;
    expect(typing(), isTrue);

    // Each digit has its own box. Nothing but digits, and no more than six.
    await tester.enterText(find.byKey(const ValueKey('code')), '24a18');
    await tester.pump(const Duration(milliseconds: 300));
    for (final digit in ['2', '4', '1', '8']) {
      expect(find.text(digit), findsOneWidget);
    }
    expect((_container.read(molyProvider.notifier) as _Fixed).verifiedAgreed, isNull);

    // The phone's own way back leads to the address too, not out of the page.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/sign-in');
    expect(find.text('Join Moly'), findsOneWidget);
    expect(find.text('robin@example.com'), findsOneWidget);
    expect(heart(), closeTo(1 / 3, 0.01));
    await tap(find.text('Send code'));
    await tap(find.text('Change email address'));
    expect(find.text('1 of 3'), findsOneWidget);
    await tap(find.byTooltip('Back'));
    expect(router.state.uri.path, '/welcome');

    // Whoever has an account needs no name.
    await tap(find.textContaining('Already have an account?'));
    expect(find.text('1 of 2'), findsOneWidget);
    await close(tester);
  });

  testWidgets('signing in from the preview leads on, whatever the account is like', (tester) async {
    final guest = MolyState(
      phase: Phase.guest,
      profile: me,
      pair: pair(theirs: statusJson('AWAKE')),
    );
    for (final (from, account, to) in [
      ('/home', paired(pair()), '/home'),
      ('/widgets', paired(pair()), '/home'),
      ('/home', paired(pair(), justPaired: true), '/together'),
      ('/home', MolyState(phase: Phase.unpaired, profile: me), '/pair'),
      ('/home', const MolyState(phase: Phase.needsCharacter), '/name'),
    ]) {
      final router = await open(tester, guest, from, guideDue: false);
      (_container.read(molyProvider.notifier) as _Fixed).account = account;
      unawaited(router.push('/sign-in?new=1&next=/')); // as the button on every tab does
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('email')), 'robin@example.com');
      await tapper(tester)(find.byKey(const ValueKey('agree')));
      await tapper(tester)(find.text('Send code'));
      await tester.enterText(find.byKey(const ValueKey('code')), '123456');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(_place(router), to, reason: 'from $from');
      expect(find.text('Check your email'), findsNothing);
      await close(tester);
    }
  });

  testWidgets('email and code are one page that fades from step to step', (tester) async {
    await open(tester, const MolyState(phase: Phase.signedOut), '/sign-in');
    await tester.enterText(find.byKey(const ValueKey('email')), 'robin@example.com');
    await tapper(tester)(find.byKey(const ValueKey('agree')));
    await tapper(tester)(find.text('Send code'), settle: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Check your email'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsNothing);
    expect(find.text('Check your email'), findsOneWidget);
    await close(tester);
  });

  testWidgets('exploring without a partner: everything can be tried, and real actions ask for one', (tester) async {
    final semantics = tester.ensureSemantics();
    final router = await open(tester, MolyState(phase: Phase.unpaired, profile: me), null);
    tester.view.physicalSize = const Size(393, 2400); // tall enough to see everything
    await tester.pumpAndSettle();
    final tap = tapper(tester);

    await tap(find.text('Look around first'));
    expect(router.state.uri.path, '/home');
    expect(find.text('Preview with Juno'), findsOneWidget);

    await tap(find.byKey(const ValueKey('share-MISSING_YOU')));
    expect(find.text('Preview only · Nothing sent'), findsOneWidget);
    await tap(find.text('Try another'));
    expect(find.text('Juno sent you a hug'), findsOneWidget);
    await tap(find.text('Send Juno some love'));
    expect(router.state.uri.path, '/home/partner');
    await tap(find.byKey(const ValueKey('send-KISS')));
    expect(find.text('Preview only · Nothing sent'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    Future<void> expectQuestionAfter(Finder finder) async {
      await tap(finder);
      expect(find.text('You need a partner first'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tap(find.text('Keep looking around'));
      expect(find.text('You need a partner first'), findsNothing);
    }

    await tap(find.text('Widgets').last);
    expect(router.state.uri.path, '/widgets');
    await expectQuestionAfter(find.byKey(const ValueKey('add-widget')));
    await expectQuestionAfter(find.byKey(const ValueKey('hide')));
    unawaited(router.push('/settings'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('disconnect')), findsNothing);
    await expectQuestionAfter(find.byKey(const ValueKey('pause')));
    router.pop();
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute(); // the phone's back button
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/home');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/pair');

    await tap(find.text('Look around first'));
    await tap(find.byKey(const ValueKey('connect')));
    expect(router.state.uri.path, '/pair');
    semantics.dispose();
    await close(tester);
  });

  testWidgets('changing tabs only fades, and each tab stays where it was left', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), null);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    final home = find.text('Send Juno some love', skipOffstage: false);
    final left = tester.getTopLeft(home);
    await tester.tap(find.text('Personalize').last);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      expect(tester.getTopLeft(find.text('Make it yours').last).dx, MolyTokens.spaceGutter);
    }
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(home), left);
    await close(tester);
  });

  testWidgets('words are in the phone’s own font, the name, the buttons and the widgets are not', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/widgets');
    String? font(Finder text) => tester
        .widget<RichText>(find.descendant(of: text.first, matching: find.byType(RichText)))
        .text
        .style!
        .fontFamily;
    final phone = debugDefaultTargetPlatformOverride == TargetPlatform.iOS ? startsWith('CupertinoSystem') : 'Roboto';
    expect(font(find.text('Color')), phone);
    expect(font(find.text('Show nickname')), phone);
    expect(font(find.text('Add widget')), MolyTokens.fontFamily);
    expect(font(find.descendant(of: find.byType(MolyWordmark), matching: find.text('Moly'))), MolyTokens.fontFamily);
    expect(
      font(find.descendant(of: find.byKey(const ValueKey('widget-preview')), matching: find.textContaining('wake'))),
      MolyTokens.fontFamily,
    );
    await close(tester);

    await open(tester, const MolyState(phase: Phase.signedOut), null);
    for (final button in ['Continue as guest', 'Create account']) {
      expect(font(find.text(button)), MolyTokens.fontFamily);
    }
    expect(font(find.textContaining('A little closer')), phone);
    await close(tester);
  }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));

  testWidgets('home offers two rows of moments, one on a server that knows few', (tester) async {
    Future<List<Offset>> tiles(List<String>? kinds) async {
      await open(tester, paired(pair(theirs: statusJson('AWAKE'), kinds: kinds)), null);
      final found = find.byType(MomentTile).evaluate().map((tile) => tester.getTopLeft(find.byWidget(tile.widget)));
      return found.toList();
    }

    final many = await tiles(all);
    expect(many, hasLength(8));
    expect(many.map((at) => at.dy).toSet(), hasLength(2), reason: 'four next to each other');
    expect(find.byKey(const ValueKey('share-SLEEPING')), findsOneWidget);
    await close(tester);
    expect(await tiles(null), hasLength(4));
    await close(tester);
  });

  testWidgets('the highlight slides to a chosen tab, and can be drawn there', (tester) async {
    final router = await open(tester, paired(pair(theirs: statusJson('AWAKE'))), null);
    final bar = find.byType(SlidingTabs);
    double at() => tester.getCenter(find.byKey(const ValueKey('highlight'))).dx;
    double middle(String tab) => tester.getCenter(find.descendant(of: bar, matching: find.text(tab))).dx;
    expect(at(), moreOrLessEquals(middle('Home'), epsilon: 1));

    await tester.tap(find.descendant(of: bar, matching: find.text('Personalize')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(at(), inExclusiveRange(middle('Home') + 5, middle('Personalize') - 5), reason: 'on its way');
    await tester.pumpAndSettle();
    expect(at(), moreOrLessEquals(middle('Personalize'), epsilon: 1));
    expect(router.state.uri.path, '/personalize');

    await tester.timedDragFrom(
      Offset(middle('Personalize'), tester.getCenter(bar).dy),
      Offset(middle('Widgets') - middle('Personalize') - 12, 0),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/widgets');
    expect(at(), moreOrLessEquals(middle('Widgets'), epsilon: 1));
    await close(tester);
  });

  testWidgets('pulling the home page down stretches the room and brings the two closer', (tester) async {
    await open(
      tester,
      paired(pair(theirs: statusJson('UNWELL'), mine: statusJson('IN_MEETING'), since: ago(1094), kinds: all)),
      null,
    );
    tester.view.padding = const FakeViewPadding(top: 59, bottom: 34); // a usual iPhone, where both have a bubble
    await tester.pumpAndSettle();
    Rect room() => tester.getRect(find.byType(CoupleScene));
    double apart() {
      final people = find.descendant(of: find.byType(CoupleScene), matching: find.byType(MolyCharacter));
      return tester.getCenter(people.last).dx - tester.getCenter(people.first).dx;
    }

    double said() => tester
        .getRect(find.descendant(of: find.byType(CoupleScene), matching: find.text('Not feeling well')).first)
        .height;
    final said0 = said();
    final (before, distance) = (room(), apart());
    final people = tester.elementList(find.byType(MolyCharacter)).toList();
    final finger = await tester.startGesture(tester.getCenter(find.byType(CustomScrollView)));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(room().top, 0, reason: 'no gap above the room');
    expect(room().height, greaterThan(before.height + 80));
    expect(apart(), lessThan(distance - 20));
    expect(said(), moreOrLessEquals(said0, epsilon: 0.01), reason: 'what they say stays readable');
    expect(tester.elementList(find.byType(MolyCharacter)), people, reason: 'a person built anew would flicker');
    await finger.up();
    await tester.pumpAndSettle();
    expect(room(), before);
    expect(apart(), distance);
    await close(tester);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));

  testWidgets('pulling the home page up past its end brings two hearts together', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), null);
    final page = find.byType(CustomScrollView);
    final position = tester
        .state<ScrollableState>(find.descendant(of: page, matching: find.byType(Scrollable)))
        .position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    final hearts = find.byKey(const ValueKey('end-heart'));
    expect(hearts, findsNothing);

    double apart() => tester.getCenter(hearts.last).dx - tester.getCenter(hearts.first).dx;
    final finger = await tester.startGesture(tester.getCenter(page));
    Future<void> pullUp(int steps) async {
      for (var i = 0; i < steps; i++) {
        await finger.moveBy(const Offset(0, -20));
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    await pullUp(4);
    final first = apart();
    expect(first, greaterThan(20));
    await pullUp(16);
    expect(apart(), lessThan(first / 2));
    expect(tester.getRect(page).contains(tester.getCenter(hearts.first)), isTrue, reason: 'in view, not below the bar');
    await finger.up();
    await tester.pumpAndSettle();
    expect(hearts, findsNothing);
    expect(position.pixels, position.maxScrollExtent);
    await close(tester);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));

  group('a swipe to the right', () {
    const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
    Future<void> swipe(WidgetTester tester, Offset from, double far, {bool letGo = true}) async {
      final finger = await tester.startGesture(from);
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(Offset(far / 10, 0));
        await tester.pump(const Duration(milliseconds: 40));
      }
      if (!letGo) return;
      await tester.pump(const Duration(milliseconds: 200)); // rests, so that only the way counts
      await finger.up();
      await tester.pumpAndSettle();
    }

    testWidgets('goes back from every page that has an arrow', (tester) async {
      final router = await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/home');
      for (final path in [
        '/settings',
        '/plans',
        '/character',
        '/moments',
        '/delete-account',
        '/terms',
        '/home/partner',
      ]) {
        unawaited(router.push(path));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        if (path == '/terms') await reading(tester);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, path);
        expect(find.byTooltip('Back'), findsOneWidget, reason: path);
        await swipe(tester, const Offset(60, 330), 200);
        expect(router.state.uri.path, '/home', reason: path);
        expect(find.byTooltip('Back'), findsNothing, reason: path);
      }
      expect(tester.state<NavigatorState>(find.byType(Navigator).first).userGestureInProgress, isFalse);
      await close(tester);
    }, variant: phones);

    testWidgets('takes the page along, and lets it return', (tester) async {
      final router = await open(tester, paired(pair()), '/home');
      unawaited(router.push('/settings'));
      await tester.pumpAndSettle();
      final title = find.text('Settings');
      final before = tester.getTopLeft(title).dx;
      final finger = await tester.startGesture(const Offset(80, 420));
      for (var i = 0; i < 8; i++) {
        await finger.moveBy(const Offset(12, 0));
        await tester.pump(const Duration(milliseconds: 40));
      }
      // The first two steps only showed that it is a swipe.
      expect(tester.getTopLeft(title).dx, moreOrLessEquals(before + 6 * 12, epsilon: 1), reason: 'with the finger');
      expect(find.text('Share your first moment'), findsOneWidget, reason: 'home can be seen below');
      await tester.pump(const Duration(milliseconds: 200));
      await finger.up();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/settings', reason: 'not far enough');
      expect(tester.getTopLeft(title).dx, before);
      // To the left, or up and down, it does nothing.
      await swipe(tester, const Offset(300, 420), -200);
      expect(router.state.uri.path, '/settings');
      // The arrow still doesn't slide.
      await tester.tap(find.byTooltip('Back'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.getTopLeft(title.first).dx, lessThan(before + 20));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/home');
      await close(tester);
    }, variant: phones);

    testWidgets('of Android itself takes the page along, from both sides', (tester) async {
      final router = await open(tester, paired(pair()), '/home');
      final wide = tester.view.physicalSize.width; // Android counts in pixels
      Future<void> send(String method, [double? x, double progress = 0, int edge = 0]) async {
        final call = MethodCall(
          method,
          x == null
              ? null
              : <String, Object?>{
                  'touchOffset': [x, 700.0],
                  'progress': progress,
                  'swipeEdge': edge,
                },
        );
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          SystemChannels.backGesture.name,
          SystemChannels.backGesture.codec.encodeMethodCall(call),
          (_) {},
        );
        await tester.pump();
      }

      for (final (edge, commit) in [(0, false), (1, false), (0, true), (1, true)]) {
        unawaited(router.push('/settings'));
        await tester.pumpAndSettle();
        final title = find.text('Settings');
        final before = tester.getTopLeft(title).dx;
        // It begins as a touch, which Android takes away from the app as soon as it is a gesture.
        final finger = await tester.startGesture(Offset(edge == 0 ? 4 : 389, 500));
        for (var i = 0; i < 4; i++) {
          await finger.moveBy(Offset(edge == 0 ? 9 : -9, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await send('startBackGesture', edge == 0 ? 0 : wide, 0, edge);
        await finger.cancel();
        await tester.pump();
        await send('updateBackGestureProgress', edge == 0 ? wide / 4 : wide * 3 / 4, 0.3, edge);
        final moved = tester.getTopLeft(title).dx - before;
        expect(moved, moreOrLessEquals(393 / 4 * (edge == 0 ? 1 : -1), epsilon: 1.5), reason: 'with the finger');
        await send(commit ? 'commitBackGesture' : 'cancelBackGesture');
        await tester.pumpAndSettle();
        expect(router.state.uri.path, commit ? '/home' : '/settings');
        if (commit) continue;
        expect(tester.getTopLeft(title).dx, before);
        router.pop();
        await tester.pumpAndSettle();
      }
      expect(tester.state<NavigatorState>(find.byType(Navigator).first).userGestureInProgress, isFalse);
      await close(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('scrolls a row of pictures, and goes back from the edge', (tester) async {
      final router = await open(tester, paired(pair()), '/home');
      unawaited(router.push('/plans?plan=pro'));
      await tester.pumpAndSettle();
      final row = tester.getCenter(find.byKey(const ValueKey('try-ocean')));
      await swipe(tester, row, -150);
      final moved = tester.getCenter(find.byKey(const ValueKey('try-ocean'))).dx;
      expect(moved, lessThan(row.dx - 50));
      await swipe(tester, row, 100);
      expect(router.state.uri.path, '/plans');
      expect(tester.getCenter(find.byKey(const ValueKey('try-ocean'))).dx, greaterThan(moved + 50));
      await swipe(tester, Offset(6, row.dy), 200);
      expect(router.state.uri.path, '/home');
      await close(tester);
    }, variant: phones);

    testWidgets('does what the arrow does while signing in', (tester) async {
      final router = await open(tester, const MolyState(phase: Phase.signedOut), '/welcome');
      unawaited(router.push('/sign-in'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'a@example.com');
      await tester.tap(find.byType(AgreeBox));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send code'));
      await tester.pumpAndSettle();
      expect(find.text('2 of 2'), findsOneWidget);
      await swipe(tester, const Offset(60, 330), 200);
      expect(find.text('1 of 2'), findsOneWidget, reason: 'one step back, not out');
      await swipe(tester, const Offset(60, 330), 200);
      expect(router.state.uri.path, '/welcome');
      await close(tester);
    }, variant: phones);
  });

  testWidgets('pages come closer without sliding, dialogs keep their place', (tester) async {
    final router = await open(tester, paired(pair(theirs: statusJson('AWAKE'))), null);
    unawaited(router.push('/settings'));
    await tester.pump();
    final page = find.byType(SettingsScreen);
    final middle = tester.view.physicalSize.center(Offset.zero);
    final sizes = <double>{};
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      expect(tester.getCenter(page), offsetMoreOrLessEquals(middle, epsilon: 0.01));
      sizes.add(tester.getRect(page).width);
    }
    expect(sizes.length, greaterThan(3), reason: 'it moves smoothly, not in one jump');
    await tester.pumpAndSettle();
    expect(tester.getRect(page).width, tester.view.physicalSize.width);
    final places = <Offset>{};
    router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.descendant(of: page, matching: find.byTooltip('Back')),
      findsOneWidget,
      reason: 'until it is gone',
    );
    await tester.pumpAndSettle();
    unawaited(router.push('/settings'));
    await tester.pumpAndSettle();
    await tapper(tester)(find.byKey(const ValueKey('disconnect')), settle: false);
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      places.add(tester.getTopLeft(find.text('Disconnect from Juno?')));
    }
    expect(places, hasLength(1));
    await close(tester);
  });

  testWidgets('opening the meeting editor shares nothing, sharing it sends the chosen time', (tester) async {
    final sent = <(Moment, Duration?)>[];
    final kinds = [for (final kind in StatusKind.values) kind.wire];
    final state = paired(Pair.fromJson(pairJson(mine: statusJson('AWAKE'), kinds: kinds)));
    final router = await open(tester, state, null, onShare: (kind, time) => sent.add((kind, time)));
    final tap = tapper(tester);
    unawaited(router.push('/moments?kind=IN_MEETING'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/moments');
    expect(sent, isEmpty);
    await tap(find.byKey(const ValueKey('minutes-45')));
    expect(find.textContaining('visible to Juno'), findsOneWidget);
    await tap(find.byKey(const ValueKey('minutes-custom')));
    await tester.enterText(find.byKey(const ValueKey('custom-minutes')), '4');
    await tester.pumpAndSettle();
    await tap(find.byKey(const ValueKey('share')));
    expect(sent, isEmpty, reason: 'four minutes is too short');
    await tester.enterText(find.byKey(const ValueKey('custom-minutes')), '50');
    await tester.pumpAndSettle();
    await tap(find.byKey(const ValueKey('share')));
    expect(find.text('Replace “Awake”?'), findsOneWidget);
    await tap(find.text('Replace'));
    expect(sent, [(StatusKind.inMeeting, const Duration(minutes: 50))]);
    expect(router.state.uri.path, '/home');
    await close(tester);
  });

  testWidgets('a look can be tried, cancelled, applied, and reset', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/personalize');
    tester.view.physicalSize = const Size(393, 3600);
    await tester.pumpAndSettle();
    final tap = tapper(tester);
    String theme() => Theme.of(tester.element(find.text('Make it yours').last)).extension<MolyStyle>()!.palette.id;
    await tap(find.byKey(const ValueKey('theme-sage')));
    expect(theme(), 'sage', reason: 'the app wears what is being tried');
    expect(_container.read(appearanceProvider).style, const Style(), reason: 'but keeps nothing before Apply');
    final tabs = find.byType(SlidingTabs);
    await tap(find.descendant(of: tabs, matching: find.text('Home')));
    expect(Theme.of(tester.element(tabs)).extension<MolyStyle>()!.palette.id, 'blush', reason: 'not on other pages');
    await tap(find.descendant(of: tabs, matching: find.text('Personalize')));
    expect(theme(), 'sage', reason: 'still being tried');
    await tap(find.byKey(const ValueKey('cancel')));
    expect(theme(), 'blush');
    expect(find.byKey(const ValueKey('apply')), findsNothing);
    await tap(find.byKey(const ValueKey('theme-midnight')));
    await tap(find.byKey(const ValueKey('apply')));
    expect(theme(), 'midnight', reason: 'choosing a dark theme shows it, whatever the phone is set to');
    await tap(find.byKey(const ValueKey('theme-winter')));
    expect(find.byKey(const ValueKey('apply')), findsNothing, reason: 'can be looked at, but belongs to a plan');
    expect(find.textContaining('something from Pro'), findsWidgets);
    await tap(find.byKey(const ValueKey('cancel')));
    await tap(find.byKey(const ValueKey('reset')));
    await tap(find.text('Reset').last);
    expect(theme(), 'blush');
    await close(tester);
  });

  testWidgets('shortcuts are drawn into another order by their six dots', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'), kinds: all)), '/personalize');
    tester.view.physicalSize = const Size(393, 3000);
    await tester.pumpAndSettle();
    List<String> order() {
      final rows = {
        for (final kind in Appearance.standardFavorites)
          kind.wire: tester.getTopLeft(find.byKey(ValueKey('shortcut-${kind.wire}'))).dy,
      };
      return rows.keys.toList()..sort((a, b) => rows[a]!.compareTo(rows[b]!));
    }

    expect(order(), ['MISSING_YOU', 'NEED_HUG', 'FREE_FOR_CALL', 'SLEEPING']);
    final row = tester.getSize(find.byKey(const ValueKey('shortcut-SLEEPING'))).height;
    final finger = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('drag-SLEEPING'))));
    await tester.pump(const Duration(milliseconds: 20));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(Offset(0, -row * 0.24));
      await tester.pump(const Duration(milliseconds: 30));
    }
    await finger.up();
    await tester.pumpAndSettle();
    expect(order(), ['MISSING_YOU', 'SLEEPING', 'NEED_HUG', 'FREE_FOR_CALL']);
    await tapper(tester)(find.byKey(const ValueKey('apply')));
    expect(_container.read(appearanceProvider).favorites[1], StatusKind.sleeping);
    await close(tester);
  });

  testWidgets('any moment can become a shortcut, and be taken away again', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'), kinds: all)), '/personalize');
    tester.view.physicalSize = const Size(393, 3000);
    await tester.pumpAndSettle();
    final tap = tapper(tester);
    Finder row(StatusKind kind) => find.byKey(ValueKey('shortcut-${kind.wire}'));
    Finder pick(StatusKind kind) => find.byKey(ValueKey('pick-${kind.wire}'));
    bool free(StatusKind kind) => tester.widget<MomentTile>(pick(kind)).onTap != null;

    expect(row(StatusKind.inMeeting), findsNothing);
    await tap(find.byKey(const ValueKey('add-shortcut')));
    expect(find.text('4 of 8 places on Home'), findsOneWidget);
    await tap(pick(StatusKind.inMeeting));
    await tap(pick(StatusKind.sleeping));
    expect(find.text('4 of 8 places on Home'), findsOneWidget);
    await tap(find.byKey(const ValueKey('picked')));
    expect(row(StatusKind.inMeeting), findsOneWidget);
    expect(row(StatusKind.sleeping), findsNothing);

    // Swiped away.
    await tester.drag(row(StatusKind.needHug), const Offset(-350, 0));
    await tester.pumpAndSettle();
    expect(row(StatusKind.needHug), findsNothing);
    await tap(find.byKey(const ValueKey('apply')));
    expect(_container.read(appearanceProvider).favorites, [
      StatusKind.missingYou,
      StatusKind.freeForCall,
      StatusKind.inMeeting,
    ]);

    // As many as there are places, and never none.
    await tap(find.byKey(const ValueKey('add-shortcut')));
    for (final kind in StatusKind.values) {
      if (free(kind) && !_container.read(appearanceProvider).favorites.contains(kind)) await tap(pick(kind));
    }
    expect(find.text('8 of 8 places on Home'), findsOneWidget);
    expect(StatusKind.values.where(free), hasLength(8));
    for (final kind in StatusKind.values.where(free).toList()) {
      if (free(kind)) await tap(pick(kind));
    }
    expect(find.text('1 of 8 places on Home'), findsOneWidget);
    await tap(find.byKey(const ValueKey('picked')));
    expect(find.byType(Dismissible), findsOneWidget);
    await tester.drag(find.byType(Dismissible), const Offset(-350, 0), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(Dismissible), findsOneWidget);
    await close(tester);
  });

  testWidgets('a moment of one’s own is made, shared, put on Home, changed and deleted', (tester) async {
    final sent = <(Moment, Duration?)>[];
    final state = paired(pair(theirs: statusJson('AWAKE'), kinds: all));
    final router = await open(tester, state, null, onShare: (kind, time) => sent.add((kind, time)));
    tester.view.physicalSize = const Size(393, 3000);
    final tap = tapper(tester);
    final (save, title) = (find.byKey(const ValueKey('own-save')), find.byKey(const ValueKey('own-title')));
    List<OwnMoment> own() => _container.read(appearanceProvider).own;

    unawaited(router.push('/moments'));
    await tester.pumpAndSettle();
    await tap(find.byKey(const ValueKey('own-new')));
    await tap(save);
    expect(own(), isEmpty, reason: 'it needs a name');
    expect(tester.widget<TextField>(title).focusNode!.hasFocus, isTrue);
    await tester.enterText(title, '  Cooking for the two of us ');
    await tap(find.byKey(const ValueKey('signs-emoji')));
    await tap(find.byKey(const ValueKey('sign-🍳')));
    await tester.enterText(find.byKey(const ValueKey('own-emoji')), 'x🍲y🥘z');
    await tester.pumpAndSettle();
    await tap(save);
    const stew = OwnMoment('Cooking for the', '🥘');
    expect(own(), [stew], reason: 'cut to what a widget has room for');

    // Chosen straight away, and it says how it gets to Home.
    expect(find.text('Pin it to Home or change the order.'), findsOneWidget);
    expect(
      tester.getRect(find.byKey(ValueKey('moment-${stew.id}'))).bottom,
      lessThan(tester.getRect(find.byType(FloatingBar)).top),
    );
    await tap(find.byKey(const ValueKey('minutes-30')));
    await tap(find.byKey(const ValueKey('share')));
    expect(sent.single, (stew, const Duration(minutes: 30)));
    expect(find.byKey(ValueKey('share-${stew.id}')), findsNothing, reason: 'not on Home by itself');

    unawaited(router.push('/moments'));
    await tester.pumpAndSettle();
    await tap(find.byKey(ValueKey('moment-${stew.id}')));
    await tap(find.byKey(ValueKey('moment-${stew.id}')));
    expect(router.state.uri.path, '/own-moment', reason: 'a second tap changes it');
    await tester.enterText(title, 'Dinner');
    await tap(find.byKey(const ValueKey('signs-pictures')));
    await tap(find.byKey(const ValueKey('sign-eating')));
    await tap(save);
    const dinner = OwnMoment('Dinner', 'eating');
    expect(own(), [dinner]);

    // From here it goes to the shortcuts, where it is put on Home.
    await tap(find.byKey(const ValueKey('own-new')));
    await tester.enterText(title, 'Nap');
    await tap(save);
    const nap = OwnMoment('Nap', 'love');
    await tap(find.byKey(const ValueKey('own-pin')));
    expect(router.state.uri.path, '/personalize');
    await tap(find.byKey(const ValueKey('add-shortcut')));
    await tap(find.byKey(ValueKey('pick-${dinner.id}')));
    // One can also be made here, and takes the next place.
    await tap(find.byKey(const ValueKey('own-new')).last);
    await tester.enterText(title, 'Walk');
    await tap(save);
    const walk = OwnMoment('Walk', 'love');
    expect(find.text('6 of 8 places on Home'), findsOneWidget);
    await tap(find.byKey(const ValueKey('picked')));
    await tap(find.byKey(const ValueKey('apply')));
    expect(_container.read(appearanceProvider).favorites, [...Appearance.standardFavorites, dinner, walk]);
    expect(own(), [dinner, nap, walk], reason: 'a draft from before brings nothing old back');
    router.go('/home');
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('share-${dinner.id}')), findsOneWidget);
    await tap(find.byKey(ValueKey('share-${dinner.id}')));
    await tap(find.byKey(const ValueKey('how-long-done')));
    expect(sent.last.$1, dinner);

    unawaited(router.push('/moments'));
    await tester.pumpAndSettle();
    await tap(find.byKey(ValueKey('moment-${dinner.id}')));
    await tap(find.byKey(ValueKey('moment-${dinner.id}')));
    await tap(find.byKey(const ValueKey('own-delete')));
    await tap(find.text('Delete').last);
    expect(own(), [nap, walk]);
    expect(find.byType(FloatingBar), findsNothing, reason: 'nothing is chosen any more');
    router.go('/home');
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('share-${dinner.id}')), findsNothing);
    await close(tester);
  });

  testWidgets('a server that doesn’t take own moments isn’t offered any', (tester) async {
    await open(tester, paired(pair(kinds: [for (final kind in StatusKind.values) kind.wire])), '/moments');
    expect(find.byKey(const ValueKey('own-new')), findsNothing);
    await _container.read(appearanceProvider.notifier).keepOwn(const OwnMoment('Tea', '🫖'));
    await tester.pumpAndSettle();
    expect(find.text('Tea'), findsNothing);
    await close(tester);
  });

  testWidgets('what the partner named themself is said by their character', (tester) async {
    const own = OwnMoment('Baking a cake', '🎂');
    await open(tester, paired(pair(theirs: sharedJson(own), kinds: all)), null);
    tester.view.padding = const FakeViewPadding(top: 59, bottom: 34); // a usual iPhone, where both have a bubble
    addTearDown(tester.view.resetPadding);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(CoupleScene), matching: find.text('Baking a cake')), findsOneWidget);
    expect(find.descendant(of: find.byType(CoupleScene), matching: find.text('🎂')), findsOneWidget);
    expect(
      statusSays(Strings.of(tester.element(find.byType(CoupleScene))), Status.fromJson(sharedJson(own))),
      own.title,
    );
    await close(tester);
  });

  testWidgets('chips can be read, chosen or not', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'), kinds: all)), '/moments');
    tester.view.physicalSize = const Size(393, 1600);
    await tester.pumpAndSettle();
    await tapper(tester)(find.text('In a meeting'));
    for (final (label, chosen) in [('15m', false), ('30m', true)]) {
      final chip = find.widgetWithText(ChoiceChip, label);
      final text = tester.widget<RichText>(find.descendant(of: chip, matching: find.byType(RichText)));
      final behind = tester.widget<ChoiceChip>(chip).color!.resolve({if (chosen) WidgetState.selected})!;
      expect(behind == tester.element(chip).moly.fill, chosen);
      expect(contrast(text.text.style!.color!, behind), greaterThan(4.5));
      expect(text.text.style!.fontFamily, phoneFont(MolyTokens.body).fontFamily);
    }
    await close(tester);
  });

  testWidgets('a new account can keep its character without scrolling, and always sees it', (tester) async {
    final fresh = MolyState(phase: Phase.unpaired, profile: me, fresh: true);
    await open(tester, fresh, null, size: const Size(402, 874));
    await tester.pumpAndSettle();
    final save = find.widgetWithText(MolyButton, 'That’s me');
    expect(save.hitTestable(), findsOneWidget);
    // Something is chosen in every row from the start.
    for (final row in ['Character', 'Skin', 'Hair', 'Outfit']) {
      expect(find.bySemanticsLabel(RegExp('^$row [0-9] of')), findsWidgets, reason: row);
    }
    // At the end of the page the character is still there, and the last row isn't hidden behind the button.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    final person = tester.getRect(find.descendant(of: find.byType(RoomHeader), matching: find.byType(MolyCharacter)));
    expect(person.top, greaterThan(0));
    expect(person.height, greaterThan(130), reason: 'large enough to see what changes');
    expect(save.hitTestable(), findsOneWidget);
    final outfits = tester.getRect(find.byKey(const ValueKey('outfit-picnic')));
    expect(outfits.top, greaterThan(person.bottom));
    expect(outfits.bottom, lessThan(tester.getRect(find.byType(FloatingBar)).top));
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect((_container.read(molyProvider.notifier) as _Fixed).done, ['save Robin']);
    await close(tester);
  });

  group('plans', () {
    const prices = {
      'plus_monthly': '€1.99',
      'plus_yearly': '€14.99',
      'pro_monthly': '€2.99',
      'pro_yearly': '€24.99',
      'lifetime': '€49.99',
    };
    String theme(WidgetTester tester) =>
        Theme.of(tester.element(find.byType(CustomScrollView))).extension<MolyStyle>()!.palette.id;

    testWidgets('can be looked through and tried on while nothing is on sale', (tester) async {
      final router = await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/home');
      unawaited(router.push('/plans'));
      await tester.pumpAndSettle();
      final tap = tapper(tester);
      // Nothing can be bought, so the prices are the planned ones, and the page says that they may change.
      expect(
        tester.getCenter(find.text('₹99 a month')).dy,
        closeTo(tester.getCenter(find.descendant(of: find.byType(CardList), matching: find.text('Plus')).first).dy, 6),
      );
      expect(find.text('Not on sale yet. Prices may change.'), findsOneWidget);
      expect(find.text('Save 20%'), findsOneWidget);
      expect(find.textContaining('₹1,188'), findsNothing, reason: 'a month has no discount');
      await tap(find.byKey(const ValueKey('period-year')));
      expect(find.text('₹1,188  ₹949 a year'), findsOneWidget);
      expect(find.text('Everything in Free'), findsOneWidget);
      expect(find.textContaining('Get '), findsNothing);
      expect(theme(tester), 'rose');
      await tap(find.byKey(const ValueKey('try-cafe')));
      expect(theme(tester), 'cafe');
      await tap(find.byKey(const ValueKey('plan-pro')));
      expect(find.text('Everything in Plus'), findsOneWidget);
      expect(theme(tester), 'cherry');
      await tap(find.byKey(const ValueKey('plan-free')));
      expect(find.text('Your plan'), findsOneWidget);
      expect(theme(tester), 'blush', reason: 'the free plan looks the way this phone does');
      expect(find.text('Keep using Free').hitTestable(), findsOneWidget);
      expect(tester.widget<PictureChoice>(find.byKey(const ValueKey('try-blush'))).selected, isTrue);
      await tap(find.byKey(const ValueKey('plan-lifetime')));
      expect(find.text('₹4,999 once'), findsOneWidget);
      await tester.tap(find.text('Try it in Personalize'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/personalize');
      expect(_container.read(appearanceProvider).style, const Style(), reason: 'trying keeps nothing');
      await close(tester);
    });

    for (final (phone, edge) in const [('an iPhone', 34.0), ('a phone with buttons', 48.0)]) {
      testWidgets('messages stay clear of the button, on $phone', (tester) async {
        tester.view.padding = tester.view.viewPadding = FakeViewPadding(top: 59, bottom: edge);
        addTearDown(tester.view.reset);
        await open(
          tester,
          paired(pair()),
          '/plans',
          access: const Access(billing: 'SANDBOX', prices: prices),
        );
        await tapper(tester)(find.text('Restore purchases'));
        final note = find
            .ancestor(of: find.text('No purchase found for this account'), matching: find.byType(Material))
            .first;
        final gap = tester.getRect(find.byType(FloatingBar)).top - tester.getRect(note).bottom;
        expect(gap, inInclusiveRange(10, 40));
        await close(tester);
      });
    }

    testWidgets('the discount hops until a year is chosen, and keeps still where nothing should move', (tester) async {
      Iterable<double> sizes() => tester
          .widgetList<Transform>(find.ancestor(of: find.text('Save 20%'), matching: find.byType(Transform)))
          .map((t) => t.transform.getMaxScaleOnAxis());
      Future<double> largest() async {
        var found = 1.0;
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          found = max(found, sizes().reduce(max));
        }
        return found;
      }

      await open(tester, paired(pair()), '/plans', lively: true);
      await tester.ensureVisible(find.text('Save 20%'));
      expect(await largest(), greaterThan(1.1));
      await tester.tap(find.byKey(const ValueKey('period-year')));
      expect(await largest(), greaterThan(1.1), reason: 'once more, for the one who chose it');
      expect(await largest(), 1);
      await close(tester);

      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await open(tester, paired(pair()), '/plans', lively: true);
      await tester.ensureVisible(find.text('Save 20%'));
      expect(await largest(), 1);
      await close(tester);
    });

    testWidgets('begin with the one that someone came for', (tester) async {
      await open(tester, paired(pair()), '/plans?plan=pro');
      await tester.pumpAndSettle();
      expect(find.text('Everything in Plus'), findsOneWidget);
      await close(tester);
    });

    testWidgets('show the price of what the button buys', (tester) async {
      const shop = Access(billing: 'SANDBOX', prices: prices);
      await open(tester, paired(pair()), '/plans', access: shop);
      await tester.pumpAndSettle();
      final tap = tapper(tester);
      expect(find.text('€1.99 a month'), findsOneWidget);
      expect(find.byKey(const ValueKey('buy-plus_monthly')).hitTestable(), findsOneWidget);
      await tap(find.byKey(const ValueKey('period-year')));
      expect(find.text('€23.88  €14.99 a year'), findsOneWidget);
      expect(find.text('Save 37%'), findsOneWidget, reason: 'worked out from what the shop asks for');
      expect(find.byKey(const ValueKey('buy-plus_yearly')).hitTestable(), findsOneWidget);
      await tap(find.byKey(const ValueKey('plan-pro')));
      expect(find.text('€35.88  €24.99 a year'), findsOneWidget, reason: 'the choice of a year stays');
      await tap(find.byKey(const ValueKey('plan-lifetime')));
      expect(find.text('€49.99 once'), findsOneWidget);
      expect(find.byKey(const ValueKey('period-year')), findsNothing);
      expect(find.byKey(const ValueKey('buy-lifetime')).hitTestable(), findsOneWidget);
      expect(find.textContaining('₹'), findsNothing, reason: 'a planned price never stands next to a real one');
      await close(tester);

      await open(tester, paired(pair()), '/plans', access: const Access(billing: 'SANDBOX'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('buy-plus_monthly')), findsOneWidget);
      expect(find.textContaining('₹'), findsNothing, reason: 'nor next to a button that buys');
      await close(tester);
    });

    test('say truthfully what a year saves', () {
      int? saved(String month, String year) => savedByYear({'plus_monthly': month, 'plus_yearly': year}, 'plus');
      expect(
        [
          for (final plan in ['plus', 'pro', 'lifetime']) savedByYear(plannedPrices, plan),
        ],
        [20, 20, null],
      );
      expect(saved('1,99 €', '14,99 €'), 37);
      expect(saved(r'US$1,099.99', r'US$10,559.90'), 20);
      expect(saved('¥300', '¥2,880'), 20);
      expect(saved('₹99', '₹1,188'), isNull, reason: 'nothing saved');
      expect(saved('₹99', '₹1,499'), isNull, reason: 'more than twelve months');
      expect(saved('', '₹949'), isNull);

      // The crossed-out price is twelve times the month, in the shop's own way of writing.
      String? before(String month, String year) => twelveMonths({'plus_monthly': month, 'plus_yearly': year}, 'plus');
      expect(
        [
          for (final plan in ['plus', 'pro', 'lifetime']) twelveMonths(plannedPrices, plan),
        ],
        ['₹1,188', '₹2,148', null],
      );
      expect(before('1,99 €', '14,99 €'), '23,88 €');
      expect(before('99,99 €', '959,90 €'), '1.199,88 €');
      expect(before(r'US$1,099.99', r'US$10,559.90'), r'US$13,199.88');
      expect(before('¥300', '¥2,880'), '¥3,600');
      expect(before(r'$0.08', r'$0.50'), r'$0.96');
      expect(before('₹99', '₹1,188'), isNull, reason: 'nothing to cross out');
    });

    testWidgets('never sell what someone already has', (tester) async {
      final running = Access(
        level: PlanLevel.pro,
        plan: 'pro',
        source: 'OWN',
        state: 'ACTIVE',
        until: DateTime(2030),
        billing: 'SANDBOX',
        prices: prices,
      );
      await open(tester, paired(pair()), '/plans', access: running);
      await tester.pumpAndSettle();
      final tap = tapper(tester);
      expect(find.text('Your plan'), findsOneWidget, reason: 'begins with it');
      expect(find.byType(FloatingBar), findsNothing);
      await tap(find.byKey(const ValueKey('plan-plus')));
      expect(find.byType(FloatingBar), findsNothing);
      await tap(find.byKey(const ValueKey('plan-lifetime')));
      expect(find.byKey(const ValueKey('buy-lifetime')), findsOneWidget, reason: 'the one that never ends');
      await close(tester);

      // Through a partner there is nothing to buy at all.
      const shared = Access(level: PlanLevel.pro, plan: 'pro', source: 'PARTNER', billing: 'SANDBOX');
      await open(tester, paired(pair()), '/plans', access: shared);
      await tester.pumpAndSettle();
      expect(find.text('Included through your partner'), findsOneWidget);
      await tap(find.byKey(const ValueKey('plan-lifetime')));
      expect(find.byType(FloatingBar), findsNothing);
      await close(tester);
    });

    testWidgets('are not sold to someone whose partner has just bought one', (tester) async {
      const shop = Access(billing: 'SANDBOX', prices: prices);
      await open(tester, paired(pair()), '/plans', access: shop);
      await tester.pumpAndSettle();
      final server = _container.read(accessProvider.notifier) as _NoShop;
      final buy = find.byKey(const ValueKey('buy-plus_monthly'));

      // Nobody can say whether there is a plan already, so nothing is sold.
      await tester.tap(buy);
      await tester.pumpAndSettle();
      expect(find.text('Test purchase'), findsNothing);
      expect(find.textContaining('offline'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();

      server.really = shop;
      await tester.tap(buy);
      await tester.pumpAndSettle();
      expect(find.text('Test purchase'), findsOneWidget);
      await tester.tap(find.text('Get Plus').last);
      await tester.pumpAndSettle();
      expect(server.bought, ['plus_monthly']);

      server.really = const Access(
        level: PlanLevel.plus,
        plan: 'plus',
        source: 'PARTNER',
        billing: 'SANDBOX',
        prices: prices,
      );
      await tester.tap(buy);
      await tester.pumpAndSettle();
      expect(find.text('Test purchase'), findsNothing);
      expect(find.text('Included through your partner'), findsWidgets);
      expect(buy, findsNothing);
      expect(server.bought, hasLength(1));
      await close(tester);
    });

    final robin = MolyState(
      phase: Phase.paired,
      profile: Profile.fromJson({...profileJson, 'id': 'robin'}),
      pair: pair(),
      syncedAt: DateTime.now(),
    );
    const real = Access(billing: 'REVENUECAT', prices: prices);

    testWidgets('are sold by the store of the phone', (tester) async {
      final store = FakeStore();
      await open(tester, robin, '/plans', access: real, store: store);
      await tester.pumpAndSettle();
      final server = _container.read(accessProvider.notifier) as _NoShop..really = real;
      final buy = find.byKey(const ValueKey('buy-plus_monthly'));
      expect(find.text('Test shop. No real money.'), findsNothing);
      expect(find.text('Manage subscription'), findsNothing);

      Future<void> ends(Sale sale, String? says) async {
        store.end = sale;
        await tester.tap(buy);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing, reason: 'the store asks itself');
        for (final note in [
          'Your purchase is waiting for the store.',
          'The store couldn’t finish this. Please try again later.',
          'Plus is yours, for both of you',
        ]) {
          expect(find.text(note), note == says ? findsOneWidget : findsNothing);
        }
        await tester.pump(const Duration(seconds: 8));
        await tester.pumpAndSettle();
      }

      await ends(Sale.closed, null);
      await ends(Sale.none, 'The store couldn’t finish this. Please try again later.');
      await ends(Sale.waiting, 'Your purchase is waiting for the store.');
      expect(server.bought, isEmpty);
      server.then = Access(
        level: PlanLevel.plus,
        plan: 'plus',
        source: 'OWN',
        state: 'ACTIVE',
        until: DateTime(2030),
        billing: 'REVENUECAT',
        prices: prices,
      );
      await ends(Sale.paid, 'Plus is yours, for both of you');
      expect(server.bought, ['plus_monthly']);
      expect(store.asked.where((a) => !a.startsWith('prices')), List.filled(4, 'plus_monthly for robin'));
      expect(buy, findsNothing);
      expect(find.text('Your plan'), findsOneWidget);
      await close(tester);
    });

    testWidgets('say so when something else would go on being paid', (tester) async {
      final running = Access(
        level: PlanLevel.pro,
        plan: 'pro',
        source: 'OWN',
        state: 'ACTIVE',
        until: DateTime(2030),
        billing: 'REVENUECAT',
        prices: prices,
      );
      final (store, phone) = (FakeStore(), FakeWidget());
      await open(tester, robin, '/plans', access: running, store: store, widgets: phone);
      await tester.pumpAndSettle();
      (_container.read(accessProvider.notifier) as _NoShop).really = running;
      final tap = tapper(tester);
      await tap(find.text('Manage subscription'));
      expect(phone.changes, contains(('page', 'https://store.example/subscriptions')));

      await tap(find.byKey(const ValueKey('plan-lifetime')));
      await tester.tap(find.byKey(const ValueKey('buy-lifetime')));
      await tester.pumpAndSettle();
      expect(find.textContaining('You have a running subscription.'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(store.asked.where((a) => a.startsWith('lifetime')), isEmpty);

      store.elsewhere = true;
      await tester.tap(find.byKey(const ValueKey('buy-lifetime')));
      await tester.pumpAndSettle();
      expect(find.textContaining('on another kind of phone'), findsOneWidget);
      await tester.tap(find.text('Get Lifetime').last);
      await tester.pumpAndSettle();
      expect(store.asked, contains('lifetime for robin'));
      await close(tester);

      await open(tester, robin, '/delete-account', access: running, store: store);
      expect(find.textContaining('doesn’t end with your account'), findsOneWidget);
      await close(tester);
      await open(tester, robin, '/delete-account', access: real, store: store);
      expect(find.textContaining('doesn’t end with your account'), findsNothing);
      await close(tester);
    });

    testWidgets('a test build says that nothing costs anything', (tester) async {
      await open(
        tester,
        robin,
        '/plans',
        access: real,
        store: FakeStore(key: 'test_fake'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Test shop. No real money.'), findsOneWidget);
      await close(tester);
    });

    testWidgets('are compared with the numbers that also draw the locks', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, paired(pair()), '/plans');
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Price a month. Free: Nothing to pay, Plus: ₹99, Pro: ₹179'), findsOneWidget);
      expect(find.bySemanticsLabel('Widget designs. Free: 5, Plus: 7, Pro: 10'), findsOneWidget);
      expect(find.bySemanticsLabel('Themes and rooms. Free: 4, Plus: 8, Pro: 12'), findsOneWidget);
      expect(find.bySemanticsLabel('Timetable. Free: no, Plus: no, Pro: yes'), findsOneWidget);
      semantics.dispose();
      await close(tester);
    });
  });

  testWidgets('the name can be seen while it is typed', (tester) async {
    for (final size in const [Size(393, 852), Size(375, 667)]) {
      await open(tester, paired(pair()), '/character', size: size);
      await tester.pumpAndSettle();
      final field = find.byKey(const ValueKey('nickname'));
      await tester.tap(field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      await tester.pumpAndSettle();
      final name = tester.getRect(field);
      expect(
        name.bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(FloatingBar)).top),
        reason: 'above the button, $size',
      );
      expect(find.text('That’s me').hitTestable(), findsOneWidget);
      expect(field.hitTestable(), findsOneWidget, reason: 'not behind the picture, $size');
      tester.view.resetViewInsets();
      await close(tester);
    }
  });

  testWidgets('a patterned outfit can be tried on, and saving it needs its plan', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/character');
    tester.view.physicalSize = const Size(393, 2600);
    await tester.pumpAndSettle();
    final tap = tapper(tester);
    expect(find.text('That’s me'), findsOneWidget);
    await tap(find.byKey(const ValueKey('outfit-picnic')));
    expect(find.text('That’s me'), findsNothing);
    expect(find.textContaining('uses something from Plus'), findsOneWidget);
    expect(find.text('See plans'), findsOneWidget);
    await tap(find.bySemanticsLabel(RegExp('Outfit 3 of 5')));
    expect(find.text('That’s me'), findsOneWidget);
    // One hair color has the name of an outfit, and was missing once.
    expect(find.bySemanticsLabel('Hair 5 of 5'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Character . of 2')), findsNWidgets(2));
    await close(tester);
  });

  testWidgets('looking around: a nickname is needed there too, and the partner is chosen, not guessed', (tester) async {
    final looking = MolyState(
      phase: Phase.guest,
      profile: Profile(nickname: '', look: me!.look),
      pair: pair(theirs: statusJson('AWAKE')),
    );
    final router = await open(tester, looking, null, size: const Size(402, 874));
    unawaited(router.push('/character'));
    await tester.pumpAndSettle();
    final moly = _container.read(molyProvider.notifier) as _Fixed;
    await tester.tap(find.text('That’s me'));
    await tester.pumpAndSettle();
    expect(moly.done, isEmpty);
    expect(find.text('What does your partner call you?'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('nickname')), 'Robin');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(RegExp('^Juno, your partner in this preview 2 of')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('That’s me'));
    await tester.pumpAndSettle();
    expect(moly.done, ['sample kit', 'save Robin']);
    expect(router.state.uri.path, '/home');
    await close(tester);

    // A real partner chooses for themselves.
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/character');
    expect(find.textContaining('your partner in this preview'), findsNothing);
    await close(tester);
  });

  testWidgets('saving without a nickname leads back to its field', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/character', size: const Size(393, 560));
    final name = find.byKey(const ValueKey('nickname'));
    await tester.enterText(name, '');
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    expect(name.hitTestable(), findsNothing);
    await tester.tap(find.text('That’s me'));
    await tester.pumpAndSettle();
    expect(name.hitTestable(), findsOneWidget);
    expect(find.text('What does your partner call you?').hitTestable(), findsOneWidget);
    await close(tester);
  });

  testWidgets('the language is chosen in the settings, holds at once and is kept', (tester) async {
    await open(tester, paired(pair()), '/settings');
    final tap = tapper(tester);
    await tap(find.byKey(const ValueKey('language')));
    await tap(find.text('हिन्दी'));
    expect(find.text('सेटिंग्स'), findsOneWidget);
    expect(await _container.read(vaultProvider).language, 'hi');
    await tap(find.byKey(const ValueKey('language')));
    await tap(find.text('English').last);
    expect(find.text('Settings'), findsOneWidget);
    await tap(find.byKey(const ValueKey('language')));
    await tap(find.text('Like my phone').last);
    expect(await _container.read(vaultProvider).language, isNull);
    await close(tester);
  });

  // Left out while there is still much to add: flutter test --exclude-tags languages
  group('in every language', () {
    for (final path in const [
      '/home',
      '/home/partner',
      '/widgets',
      '/personalize',
      '/settings',
      '/moments?kind=BUSY',
      '/guide',
      '/guide?part=steps&at=1',
      '/plans',
      '/character',
      '/delete-account',
    ]) {
      testWidgets('$path fits on the smallest phone', (tester) async {
        await open(
          tester,
          paired(pair(theirs: statusJson('AWAKE'), mine: statusJson('BUSY'), kinds: all)),
          path,
          size: const Size(320, 568),
        );
        for (final language in LanguageChoice.names.keys) {
          _container.read(languageProvider.notifier).choose(language);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 700));
          expect(tester.takeException(), isNull, reason: language);
        }
        await close(tester);
      }, tags: 'languages');
    }
    for (final path in const ['/welcome', '/sign-in?new=1']) {
      testWidgets('$path fits on the smallest phone', (tester) async {
        await open(tester, const MolyState(phase: Phase.signedOut), path, size: const Size(320, 568));
        for (final language in LanguageChoice.names.keys) {
          _container.read(languageProvider.notifier).choose(language);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 700));
          expect(tester.takeException(), isNull, reason: language);
        }
        await close(tester);
      }, tags: 'languages');
    }

    testWidgets('Arabic goes from right to left, but nobody changes places', (tester) async {
      final router = await open(tester, paired(pair(theirs: statusJson('AWAKE'), kinds: all)), null);
      _container.read(languageProvider.notifier).choose('ar');
      await tester.pumpAndSettle();
      final people = find.descendant(of: find.byType(CoupleScene), matching: find.byType(MolyCharacter));
      expect(tester.getCenter(find.text('Juno').first).dx, lessThan(200));
      expect(tester.getCenter(find.text('أنا')).dx, greaterThan(200));
      expect(tester.getCenter(people.first).dx, lessThan(200), reason: 'the partner sits on the left');
      // The tabs begin on the right, and the light goes with them.
      final light = find.byKey(const ValueKey('highlight'));
      final home = find.descendant(of: find.byType(SlidingTabs), matching: find.text('الرئيسية'));
      expect(tester.getRect(light).contains(tester.getCenter(home)), isTrue);
      final widgets = find.descendant(of: find.byType(SlidingTabs), matching: find.text('التزيين'));
      await tester.tap(widgets);
      await tester.pumpAndSettle();
      expect(_place(router), '/personalize');
      expect(tester.getRect(light).contains(tester.getCenter(widgets)), isTrue);
      // A finger that is drawn along the bar takes the light with it.
      final finger = await tester.startGesture(tester.getCenter(widgets));
      await finger.moveBy(const Offset(60, 0));
      await finger.moveTo(tester.getCenter(home));
      await finger.up();
      await tester.pumpAndSettle();
      expect(_place(router), '/home');
      router.go('/widgets');
      await tester.pumpAndSettle();
      final wide = find.byKey(const ValueKey('size-medium'));
      final mark = find.descendant(
        of: find.ancestor(of: wide, matching: find.byType(Stack)).first,
        matching: find.byType(AnimatedPositionedDirectional),
      );
      final marked = tester.getRect(find.descendant(of: mark, matching: find.byType(DecoratedBox)));
      expect(marked.contains(tester.getCenter(wide)), isTrue, reason: 'the pink lies behind the chosen word');
      await close(tester);
    }, tags: 'languages');

    test('there is a name to choose it by', () {
      expect({for (final locale in Strings.supportedLocales) locale.languageCode}, LanguageChoice.names.keys.toSet());
    }, tags: 'languages');

    test('every text is there, with the same places to fill in', () {
      Json words(String language) =>
          jsonDecode(File('lib/core/localization/app_$language.arb').readAsStringSync()) as Json;
      final english = words('en')..removeWhere((key, _) => key.startsWith('@'));
      Set<String> places(Object? text) => {
        for (final match in RegExp(r'\{([A-Za-z]+)[,}]').allMatches('$text')) match[1]!,
      };
      for (final language in LanguageChoice.names.keys) {
        final here = words(language);
        for (final MapEntry(:key, value: text) in english.entries) {
          expect(here, contains(key), reason: language);
          expect(places(here[key]), places(text), reason: '$language $key');
        }
      }
    }, tags: 'languages');

    test('what people say is short enough for a widget, where words are never cut off', () {
      // Letters of Chinese, Japanese and Korean are twice as wide. Marks above and below take no room.
      int wide(String text) => text.runes.fold(
        0,
        (sum, rune) =>
            sum +
            (RegExp(r'\p{Mn}|\p{Mc}', unicode: true).hasMatch(String.fromCharCode(rune))
                ? 0
                : rune > 0x2E7F
                ? 2
                : 1),
      );
      for (final language in LanguageChoice.names.keys) {
        final words = jsonDecode(File('lib/core/localization/app_$language.arb').readAsStringSync()) as Json;
        for (final MapEntry(:key, :value) in words.entries) {
          if (!RegExp('^(say|status|send(Hug|Hi)|hugSent|hiSent)').hasMatch(key)) continue;
          expect(wide(value as String), lessThanOrEqualTo(24), reason: '$language $key: $value');
          if (key.startsWith('say')) expect(wide(value), lessThanOrEqualTo(19), reason: '$language $key: $value');
        }
      }
    }, tags: 'languages');
  });

  test('the widgets have the same words. After a change: dart run tool/widget_words.dart', () {
    for (final MapEntry(key: path, value: text) in widgetFiles(Directory.current).entries) {
      expect(File(path).readAsStringSync(), text, reason: path);
    }
  });

  testWidgets('the settings end with the version of the app', (tester) async {
    final written = RegExp(
      r'^version: (.+)\+(\d+)$',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())!;
    expect(appVersion, written[1], reason: 'raise it with: dart run tool/raise_version.dart');
    expect(appVersion.split('.').last, written[2], reason: 'the last number is the build');
    for (final state in [paired(pair()), MolyState(phase: Phase.exploring, profile: me, pair: pair())]) {
      await open(tester, state, '/settings');
      final version = find.text('Version $appVersion');
      await tester.scrollUntilVisible(version, 300, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      expect(version.hitTestable(), findsOneWidget);
      expect(tester.getTopLeft(version).dy, greaterThan(tester.getBottomLeft(find.text('Licences')).dy));
      await close(tester);
    }
  });

  testWidgets('two widgets keep their own look, and only a real one counts as placed', (tester) async {
    final widgets = FakeWidget();
    PlacedWidget placed(int id, String design) =>
        PlacedWidget.fromJson({'id': id, 'size': 'medium', 'design': design, 'color': 'signature'});
    widgets.onHome = [placed(1, 'pink_heart'), placed(2, 'moonlight')];
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/widgets', widgets: widgets);
    tester.view.physicalSize = const Size(393, 2600);
    await tester.pumpAndSettle();
    final tap = tapper(tester);
    widgets.changes.clear();
    expect(find.bySemanticsLabel('Moonlight · Wide'), findsOneWidget);
    await tap(find.byKey(const ValueKey('placed-2')));
    expect(find.text('Small').hitTestable(), findsNothing, reason: 'its size is changed on the home screen');
    await tap(find.byKey(const ValueKey('color-sage')));
    await tap(find.text('Update widget'));
    expect(widgets.changes, [('look 2', const WidgetLook(design: 'moonlight', color: 'sage'))]);
    await tap(find.text('Cancel'));
    expect(find.text('Small').hitTestable(), findsOneWidget);
    await tap(find.byKey(const ValueKey('design-storybook')));
    expect(find.byKey(const ValueKey('add-widget')), findsNothing);
    expect(find.text('Included in Pro'), findsWidgets);
    await tap(find.byKey(const ValueKey('design-bloom')));
    widgets.canPlace = false;
    await tap(find.byKey(const ValueKey('add-widget')));
    expect(find.textContaining('Touch and hold'), findsOneWidget);
    expect(find.text('It’s on your home screen.'), findsNothing);
    await close(tester);
  });

  testWidgets('on Android adding and applying float above the tabs, wherever the page is', (tester) async {
    final widgets = FakeWidget()
      ..onHome = [
        PlacedWidget.fromJson(const {'id': 7, 'size': 'medium', 'design': 'pink_heart', 'color': 'signature'}),
      ];
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/widgets', widgets: widgets);
    await tester.pumpAndSettle();
    final bar = find.byType(DecideBar);
    final page = find.byKey(const PageStorageKey('widgets'));
    final add = find.text('Add widget');
    expect(add.hitTestable(), findsOneWidget, reason: 'without scrolling');
    expect(tester.getRect(bar).bottom, lessThan(tester.getRect(find.byType(SlidingTabs)).bottom - 68));
    await tester.drag(page, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(add.hitTestable(), findsOneWidget);

    // A message stands above the bar, not on it.
    await tester.tap(add);
    await tester.pump(const Duration(milliseconds: 400));
    final note = find.text('Your phone is asking whether to add it.');
    expect(tester.getRect(note).bottom, lessThan(tester.getRect(bar).top));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // The last words of the page are not hidden behind it.
    await tester.drag(page, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Add it yourself')).bottom, lessThan(tester.getRect(bar).top));

    // Changing a placed one: both ways out are there at once.
    await tester.drag(page, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('placed-7')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('placed-7')));
    await tester.pumpAndSettle();
    expect(find.text('Update widget').hitTestable(), findsOneWidget);
    expect(add, findsNothing);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(add.hitTestable(), findsOneWidget);

    // A phone that can't ask: the steps are far below, and come into view.
    widgets.canPlace = false;
    await tester.tap(add);
    await tester.pumpAndSettle();
    final steps = tester.getRect(find.textContaining('Drag a widget'));
    expect(steps.top, greaterThan(100));
    expect(steps.bottom, lessThan(tester.getRect(bar).top));
    await close(tester);
  });

  testWidgets('on an iPhone a design is saved as soon as it is chosen', (tester) async {
    final widgets = FakeWidget()
      ..onHome = null
      ..canPlace = false
      ..worn = const WidgetLook(design: 'simple', color: 'winter');
    final router = await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/widgets', widgets: widgets);
    tester.view.physicalSize = const Size(393, 2600);
    await tester.pumpAndSettle();
    final tap = tapper(tester);
    WidgetLook shown() => tester.widget<WidgetPicture>(find.byKey(const ValueKey('widget-preview'))).look;
    expect(shown().design, 'simple', reason: 'begins with what the widgets wear');
    expect(find.byKey(const ValueKey('design-simple')).hitTestable(), findsOneWidget, reason: 'and shows it');
    expect(shown().color, 'winter');
    expect(find.byType(DecideBar), findsNothing, reason: 'there is nothing to apply');
    await tap(find.byKey(const ValueKey('color-signature')));
    widgets.changes.clear();
    await tap(find.byKey(const ValueKey('design-bloom')));
    await tap(find.byKey(const ValueKey('color-sage')));
    expect(widgets.worn, const WidgetLook(design: 'bloom', color: 'sage'));
    await tap(find.byKey(const ValueKey('design-storybook')));
    expect(shown().design, 'storybook', reason: 'can be looked at');
    expect(widgets.worn!.design, 'bloom', reason: 'but belongs to a plan');
    await tap(find.byKey(const ValueKey('design-simple')));
    await tap(find.byKey(const ValueKey('add-widget')));
    // No app can place a widget on an iPhone. The guide shows how, and leads back here.
    expect(_place(router), '/guide?part=steps');
    expect(find.text('Touch and hold'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('skip')));
    await tester.pumpAndSettle();
    expect(_place(router), '/widgets');
    await tap(find.byKey(const ValueKey('step-4')));
    expect(_place(router), '/guide?part=steps&at=3');
    expect(find.text('Look for Moly'), findsOneWidget);
    await close(tester);

    // With a made-up partner there is no widget to change.
    final none = FakeWidget()..onHome = null;
    await open(
      tester,
      MolyState(phase: Phase.exploring, profile: paired(pair()).profile, pair: pair()),
      '/widgets',
      widgets: none,
    );
    tester.view.physicalSize = const Size(393, 2600);
    await tester.pumpAndSettle();
    none.changes.clear();
    await tapper(tester)(find.byKey(const ValueKey('design-bloom')));
    expect(none.changes, isEmpty);
    await close(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('the days together stand above the two heads, and a button asks for the day before', (tester) async {
    final heart = find.byKey(const ValueKey('together'));
    await open(tester, paired(pair()), null);
    expect(heart, findsNothing, reason: 'an older server');
    await close(tester);

    await open(tester, paired(pair(theirs: statusJson('AWAKE'), counts: true)), null);
    final moly = _container.read(molyProvider.notifier) as _Fixed;
    // In the middle, and clear of both people's names and of the top bar.
    void inTheMiddle() {
      final place = tester.getRect(heart);
      final name = find.text('Juno').first; // the widget further down has it too
      expect(place.center.dx, moreOrLessEquals(393 / 2, epsilon: 0.6));
      expect(place.top, greaterThan(tester.getRect(find.byTooltip('Settings')).bottom));
      expect(place.bottom, lessThanOrEqualTo(tester.getRect(name).top + 14), reason: 'what can be tapped');
    }

    inTheMiddle();
    expect(tester.widget(heart), isA<TextButton>());
    await tester.tap(find.text('Add anniversary'));
    await tester.pumpAndSettle();
    expect(find.text('When did you meet?'), findsOneWidget);
    expect(find.text('today'), findsOneWidget);
    expect(find.byTooltip('Remove'), findsNothing);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(moly.days, isEmpty);
    await close(tester);

    await open(tester, paired(pair(since: ago(268))), null);
    final counting = _container.read(molyProvider.notifier) as _Fixed;
    inTheMiddle();
    final counted = find.descendant(of: heart, matching: find.text('268d'));
    final feet = tester.getRect(
      find.descendant(of: find.byType(CoupleScene), matching: find.byType(MolyCharacter)).first,
    );
    expect(tester.getRect(counted).bottom, lessThan(feet.bottom - feet.height * 0.85), reason: 'above the heads');
    expect(find.textContaining('ogether'), findsNothing, reason: 'the heart says that');
    expect(find.text('Add anniversary'), findsNothing);
    expect(tester.getSize(counted).height, lessThan(20), reason: 'very small');
    await tester.tap(counted);
    await tester.pumpAndSettle();
    // One year back on the wheel, on whichever side the year stands.
    final wheels = find.descendant(
      of: find.byKey(const ValueKey('anniversary-wheel')),
      matching: find.byType(ListWheelScrollView),
    );
    await tester.drag(wheels.last, const Offset(0, 44), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^1y 26\dd$')), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final before = DateTime.parse('${ago(268)}T00:00:00Z');
    expect(counting.days.single!.year, before.year - 1);
    expect((counting.days.single!.month, counting.days.single!.day), (before.month, before.day));
    expect(find.text('Saved for you and Juno'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('together')));
    await tester.pumpAndSettle();
    final (bin, cancel, save) = (
      tester.getRect(find.byTooltip('Remove')),
      tester.getRect(find.text('Cancel')),
      tester.getRect(find.text('Save')),
    );
    expect(cancel.center.dy, moreOrLessEquals(bin.center.dy, epsilon: 1), reason: 'all in one row');
    expect(save.center.dy, moreOrLessEquals(bin.center.dy, epsilon: 1));
    expect(bin.right, lessThan(cancel.left));
    await tester.tap(find.byTooltip('Remove'));
    await tester.pumpAndSettle();
    expect(counting.days.last, isNull);
    await tester.pump(const Duration(seconds: 5));
    await close(tester);

    await open(tester, paired(pair(since: ago(1000))), null, text: 2);
    await tester.tap(find.byKey(const ValueKey('together')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'small phone, 200% text');
    await close(tester);
  });

  testWidgets('a wide widget is a chat: name, bubble and a hug to send back, tidy in every design', (tester) async {
    for (final kind in ['NEED_HUG', 'IN_MEETING', null]) {
      await open(
        tester,
        paired(pair(name: 'Shashank', theirs: kind == null ? null : statusJson(kind), since: ago(1094))),
        '/widgets',
      );
      tester.view.physicalSize = const Size(393, 2600);
      await tester.pumpAndSettle();
      final look = (_container.read(molyProvider).pair!).partner;
      for (final design in Catalog.widgets) {
        await tester.pumpWidget(
          MaterialApp(
            theme: molyTheme(molyPalettes['blush']!),
            localizationsDelegates: Strings.localizationsDelegates,
            home: UncontrolledProviderScope(
              container: _container,
              child: Center(
                child: WidgetPicture(
                  partner: look,
                  look: WidgetLook(design: design.id),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final all = tester.getRect(find.byType(WidgetPicture));
        final bubble = tester.getRect(find.byKey(const ValueKey('widget-says')));
        final hug = tester.getRect(find.byKey(const ValueKey('widget-hug')));
        final name = tester.getRect(find.text('Shashank'));
        final days = tester.getRect(find.textContaining(RegExp(r'^2y 36\dd$'))).inflate(6);
        final why = '${design.id}, $kind';
        for (final part in [bubble, hug, name, days]) {
          expect(all.deflate(4).expandToInclude(part), all.deflate(4), reason: '$why: inside');
        }
        for (final part in [bubble, hug, name]) {
          expect(days.overlaps(part), isFalse, reason: '$why: the days cover nothing');
        }
        expect(bubble.overlaps(hug), isFalse, reason: why);
        if (design.centered) {
          expect(hug.center.dy, moreOrLessEquals(bubble.center.dy, epsilon: 0.6), reason: why);
          expect(hug.height, moreOrLessEquals(bubble.height, epsilon: 0.6), reason: why);
        } else {
          if (design.id == 'moonlight') {
            // The days stand next to the name, and both a little further in than the bubble.
            expect(name.left - bubble.left, inInclusiveRange(4, 12), reason: why);
            expect(days.center.dy, moreOrLessEquals(name.center.dy, epsilon: 1), reason: why);
            expect(days.right, lessThanOrEqualTo(bubble.right + 1), reason: why);
          } else {
            expect(name.left, moreOrLessEquals(bubble.left, epsilon: 0.1), reason: why);
          }
          expect(hug.left, moreOrLessEquals(bubble.left, epsilon: 0.1), reason: why);
          expect(hug.width, moreOrLessEquals(bubble.width, epsilon: 0.1), reason: why);
          expect(name.bottom, lessThan(bubble.top), reason: why);
          expect(bubble.bottom, lessThan(hug.top), reason: why);
        }
        if (kind == 'IN_MEETING' && !design.centered) {
          final words = tester.getRect(find.text('In a meeting')).left;
          expect(tester.getRect(find.textContaining('Until')).left, moreOrLessEquals(words, epsilon: 0.1), reason: why);
          expect(tester.getRect(find.textContaining('ago')).left, moreOrLessEquals(words, epsilon: 0.1), reason: why);
        }
        expect(find.textContaining('♡'), findsNothing, reason: 'the font has none');
      }
      await close(tester);
    }
  });

  testWidgets('a hug from the partner is what the widget says, until a newer moment comes', (tester) async {
    Json at(String kind, Duration ago) => {
      ...statusJson(kind),
      'id': 'g1',
      'createdAt': DateTime.now().toUtc().subtract(ago).toIso8601String(),
    };
    for (final (shared, sent, says) in [
      (const Duration(minutes: 9), const Duration(minutes: 3), 'A hug for you!'),
      (const Duration(minutes: 2), const Duration(minutes: 3), 'I miss you'),
      (const Duration(hours: 2), const Duration(minutes: 70), 'I miss you'),
    ]) {
      final json = pairJson(theirs: at('MISSING_YOU', shared))..['reaction'] = at('HUG', sent);
      await open(tester, paired(Pair.fromJson(json)), '/widgets');
      final preview = find.byKey(const ValueKey('widget-preview'));
      expect(find.descendant(of: preview, matching: find.text(says)), findsOneWidget);
      await close(tester);
    }
    await open(tester, paired(pair()), '/widgets');
    final preview = find.byKey(const ValueKey('widget-preview'));
    expect(find.descendant(of: preview, matching: find.text('No moments yet')), findsOneWidget);
    expect(find.descendant(of: preview, matching: find.text('Say hi')), findsOneWidget);
    for (final other in ['Send a hug', 'Say hi first?']) {
      expect(find.descendant(of: preview, matching: find.text(other)), findsNothing);
    }
    await close(tester);

    // And what the other one gets when somebody taps it.
    final hi = Pair.fromJson(pairJson()..['reaction'] = at('HI', const Duration(minutes: 3)));
    await open(tester, paired(hi), '/widgets');
    expect(find.descendant(of: preview, matching: find.text('Hi!')), findsOneWidget);
    expect(
      find.descendant(of: preview, matching: find.text('Send a hug')),
      findsOneWidget,
      reason: 'the answer',
    );
    await close(tester);
    await open(tester, paired(hi), null);
    expect(find.text('Juno says hi'), findsOneWidget);
    await close(tester);
  });

  testWidgets('the small widget: a name above the head, one bubble, and no days', (tester) async {
    for (final kind in ['IN_MEETING', 'MISSING_YOU', null]) {
      final person = pair(theirs: kind == null ? null : statusJson(kind), since: ago(1094));
      await open(tester, paired(person), '/widgets');
      for (final (design, calm) in [for (final d in Catalog.widgets) (d, false), (Catalog.widgets.first, true)]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: molyTheme(molyPalettes['blush']!),
            localizationsDelegates: Strings.localizationsDelegates,
            home: UncontrolledProviderScope(
              container: _container,
              child: Center(
                child: SizedBox(
                  width: 164,
                  child: WidgetPicture(
                    partner: _container.read(molyProvider).pair!.partner,
                    look: WidgetLook(design: design.id, calm: calm),
                    size: WidgetSize.small,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final why = '${design.id}, $kind${calm ? ', calm' : ''}';
        expect(find.textContaining(RegExp(r'^2y')), findsNothing, reason: '$why: the days have no room here');
        expect(
          find.text(
            kind == null
                ? 'No moments yet'
                : kind == 'IN_MEETING'
                ? 'In a meeting'
                : 'I miss you',
          ),
          findsOneWidget,
          reason: why,
        );
        // One more line at the most: until when, or else how long ago.
        expect(find.textContaining('Until'), kind == 'IN_MEETING' ? findsOneWidget : findsNothing, reason: why);
        expect(find.textContaining('ago'), kind == 'MISSING_YOU' ? findsOneWidget : findsNothing, reason: why);
        if (design.centered) continue;
        final all = tester.getRect(find.byType(WidgetPicture));
        final name = tester.getRect(find.text('Juno'));
        final bubble = tester.getRect(find.byKey(const ValueKey('widget-says')));
        final person = tester.getRect(find.byType(MolyCharacter));
        for (final part in [name, bubble]) {
          expect(all.deflate(9).expandToInclude(part), all.deflate(9), reason: '$why: inside');
        }
        // In every character picture the hair begins a little below its top.
        if (design.id != 'heart_locket') {
          expect(name.bottom, lessThan(person.top + person.height * 0.07), reason: '$why: the head stays clear');
        }
        expect(person.top + person.height * 0.5, lessThan(bubble.top), reason: '$why: the face stays clear');
      }
      await close(tester);
    }
  });

  testWidgets('Busy asks for how long, says until when, and starts with an hour', (tester) async {
    final semantics = tester.ensureSemantics();
    final sent = <(Moment, int)>[];
    await open(tester, paired(pair(kinds: all)), null, onShare: (kind, time) => sent.add((kind, time!.inMinutes)));
    final tap = tapper(tester);
    final (busy, done) = (find.byKey(const ValueKey('share-BUSY')), find.byKey(const ValueKey('how-long-done')));
    String until(int minutes) =>
        'Until ${clockTime(tester.element(done), DateTime.now().add(Duration(minutes: minutes)))}';
    void says(int minutes) => expect(
      [until(minutes), until(minutes + 1)], // the clock may have moved on meanwhile
      contains(tester.widget<Text>(find.textContaining('Until ')).data),
    );
    bool chosen(int minutes) => tester.widget<ChoiceChip>(find.byKey(ValueKey('last-$minutes'))).selected;

    await tap(busy);
    expect(sent, isEmpty, reason: 'nothing is shared before it is confirmed');
    expect((find.text('For how long?').evaluate().length, chosen(60), chosen(30)), (1, true, false));
    says(60);
    Rect chip(int minutes) => tester.getRect(find.byKey(ValueKey('last-$minutes')));
    for (final (above, below) in [(15, 60), (30, 90), (45, 120)]) {
      expect(chip(above).left, moreOrLessEquals(chip(below).left, epsilon: 0.1), reason: '$above above $below');
      expect(chip(above).right, moreOrLessEquals(chip(below).right, epsilon: 0.1), reason: '$above above $below');
    }
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tap(find.byKey(const ValueKey('last-30')));
    expect((chosen(60), chosen(30)), (false, true));
    says(30);
    await tap(find.text('Cancel'));
    expect(sent, isEmpty);

    await tap(busy);
    await tap(find.byKey(const ValueKey('last-30')));
    await tap(done);
    expect(sent, [(StatusKind.busy, 30)]);

    // An exact time, for a meeting that ends at three.
    await tap(find.byKey(const ValueKey('share-IN_MEETING')));
    await tap(find.byKey(const ValueKey('until')));
    expect(find.text('Until when?'), findsOneWidget);
    final colors = Theme.of(tester.element(find.text('PM'))).colorScheme;
    final marked = [
      for (final half in ['AM', 'PM'])
        tester.renderObject<RenderParagraph>(find.text(half)).text.style!.color == colors.onPrimary,
    ];
    expect(marked.where((m) => m), hasLength(1), reason: 'AM or PM');
    await tap(find.text('OK'));
    expect(chosen(30), isFalse, reason: 'it is an exact time now');
    await tap(done);
    expect(sent.last.$1, StatusKind.inMeeting);
    expect(sent.last.$2, inInclusiveRange(29, 31));

    // What has no end is still shared with one tap.
    await tap(find.byKey(const ValueKey('share-MISSING_YOU')));
    expect(find.text('For how long?'), findsNothing);
    expect(sent.last.$1, StatusKind.missingYou);
    semantics.dispose();
    await close(tester);
  });

  testWidgets('for how long: fits small phones and large text', (tester) async {
    for (final (size, text) in const [
      (Size(320, 568), 1.0),
      (Size(320, 568), 2.0),
      (Size(360, 780), 1.0),
      (Size(393, 852), 1.3),
      (Size(852, 393), 1.0),
    ]) {
      await open(
        tester,
        paired(pair(kinds: all)),
        null,
        size: size,
        text: text,
      );
      await tapper(tester)(find.byKey(const ValueKey('share-BUSY')));
      expect(find.text('For how long?'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$size, $text');
      for (final word in ['Cancel', 'Share', '30m', '1h 30m']) {
        final label = find.descendant(
          of: find.descendant(of: find.byType(AlertDialog), matching: find.text(word)),
          matching: find.byType(RichText),
        );
        expect(tester.renderObject<RenderParagraph>(label).didExceedMaxLines, isFalse, reason: '$word, $size, $text');
      }
      await close(tester);
    }
  });

  testWidgets('tapping what already runs changes its end instead of starting anew', (tester) async {
    final sent = <Moment>[];
    await open(
      tester,
      paired(pair(mine: statusJson('BUSY'), kinds: all)),
      null,
      onShare: (kind, _) => sent.add(kind),
    );
    final tap = tapper(tester);
    await tap(find.byKey(const ValueKey('share-BUSY')));
    await tap(find.byKey(const ValueKey('last-45')));
    await tap(find.byKey(const ValueKey('how-long-done')));
    expect((_container.read(molyProvider.notifier) as _Fixed).done, ['change end 45']);
    expect(sent, isEmpty);
    await tester.pump(const Duration(seconds: 10));
    await close(tester);
  });

  testWidgets('love is sent from below the moments, with one tap, and never looks like a chat', (tester) async {
    final router = await open(tester, paired(pair(theirs: statusJson('SLEEPING'), kinds: all)), null);
    final button = find.byKey(const ValueKey('send-love'));
    await tester.scrollUntilVisible(button, 200, scrollable: find.byType(Scrollable).first);
    expect(tester.getTopLeft(button).dy, greaterThan(tester.getBottomLeft(find.byType(MomentTile).last).dy));
    expect(find.textContaining('Reply'), findsNothing);
    expect(find.descendant(of: button, matching: find.text('Send Juno some love')), findsOneWidget);
    await tester.pumpAndSettle();
    await tapper(tester)(button);
    expect(router.state.uri.path, '/home/partner');

    final page = find.byType(PartnerScreen);
    Finder on(Finder what) => find.descendant(of: page, matching: what);
    expect(on(find.text('Sleeping')), findsOneWidget);
    expect(on(find.text('From Juno')), findsOneWidget);
    expect(on(find.textContaining('♡')), findsNothing);
    final tiles = on(find.byType(PictureTile));
    expect(tiles, findsNWidgets(4));
    expect({for (final tile in tiles.evaluate()) tester.getTopLeft(find.byWidget(tile.widget)).dy}, hasLength(1));
    expect(tester.getRect(tiles.last).bottom, lessThan(852), reason: 'without scrolling');
    final moly = _container.read(molyProvider.notifier) as _Fixed;
    await tapper(tester)(find.byKey(const ValueKey('send-HUG')));
    expect(moly.done, ['send HUG']);
    expect(on(find.text('Hi')), findsOneWidget, reason: 'being busy is no love');
    expect(on(find.text('Busy now')), findsNothing);
    final note = find.text('Sent to Juno');
    expect(note, findsOneWidget);
    expect(
      tester.getTopLeft(note).dy,
      greaterThan(tester.getBottomLeft(tiles.last).dy),
      reason: 'it covers none of them',
    );
    router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(note, findsNothing, reason: 'it would lie on the tabs of the page before');
    await tester.pumpAndSettle();
    await close(tester);

    // Nobody shares anything: the page says so, and love can be sent all the same. An older server doesn't know "Hi".
    await open(tester, paired(pair()), '/home/partner');
    expect(on(find.text('No moments yet')), findsOneWidget);
    expect(tiles, findsNWidgets(4));
    expect(on(find.text('Hi')), findsNothing);
    await close(tester);

    // Someone who is free for a call can still be told that it doesn't fit.
    await open(tester, paired(pair(theirs: statusJson('FREE_FOR_CALL'), kinds: all)), '/home/partner');
    expect(on(find.text('Busy now')), findsOneWidget);
    await close(tester);
  });

  testWidgets('an ended moment closes softly, and what is below glides up', (tester) async {
    await open(tester, paired(pair(mine: statusJson('BUSY'), kinds: all)), null);
    final moly = _container.read(molyProvider.notifier) as _Fixed;
    final below = find.text('See all');
    final (card, before) = (find.text('I’m busy').last, tester.getTopLeft(below).dy);
    moly.show(paired(pair(kinds: all)));
    await tester.pump();
    expect(tester.getTopLeft(below).dy, moreOrLessEquals(before, epsilon: 1), reason: 'no jump');
    final steps = [before];
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      steps.add(tester.getTopLeft(below).dy);
      if (i == 3) expect(card, findsOneWidget, reason: 'it can still be seen while it closes');
    }
    expect(before - steps.last, greaterThan(60), reason: 'the room is closed in the end');
    for (var i = 1; i < steps.length; i++) {
      expect(steps[i - 1] - steps[i], inInclusiveRange(-0.01, 20), reason: 'step $i of $steps');
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('end-now')), findsNothing);

    // A new one opens the same way, and one that is there from the start just stands there.
    final closed = tester.getTopLeft(below).dy;
    moly.show(paired(pair(mine: statusJson('EATING'), kinds: all)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getTopLeft(below).dy - closed, inExclusiveRange(0.5, 60));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(below).dy, moreOrLessEquals(before, epsilon: 1));
    await close(tester);
  });

  testWidgets('what floats keeps clear of the phone’s own buttons, and comes closer to a thin line', (tester) async {
    Rect tabs() => tester.getRect(
      find.descendant(of: find.byType(SlidingTabs), matching: find.byWidgetPredicate((w) => w is Container)).first,
    );
    for (final (edge, least, most) in const [
      (0.0, 12.0, 12.0),
      (24.0, 12.0, 18.0),
      (34.0, 26.0, 30.0),
      (48.0, 58.0, 62.0),
    ]) {
      final router = await open(tester, paired(pair(mine: statusJson('BUSY'), kinds: all)), '/personalize');
      tester.view
        ..padding = FakeViewPadding(top: 40, bottom: edge)
        ..viewPadding = FakeViewPadding(top: 40, bottom: edge);
      await tester.pumpAndSettle();
      expect(852 - tabs().bottom, inInclusiveRange(least, most), reason: 'tabs, $edge');
      // Apply stands above the tabs, with the usual gap and not a larger one.
      await tapper(tester)(find.byKey(const ValueKey('theme-sage')));
      final gap = tabs().top - tester.getRect(find.byType(FloatingBar)).bottom;
      expect(gap, inInclusiveRange(4, 12), reason: 'above the tabs, $edge');
      // Without tabs the button itself is the lowest.
      unawaited(router.push('/moments?kind=BUSY'));
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byType(FloatingBar).last);
      expect(852 - bar.bottom, greaterThanOrEqualTo(edge >= 40 ? edge + 10 : edge), reason: 'share, $edge');
      tester.view
        ..resetPadding()
        ..resetViewPadding();
      await close(tester);
    }
  });

  testWidgets('ending a moment asks first', (tester) async {
    await open(tester, paired(pair(mine: statusJson('BUSY'), kinds: all)), null);
    final moly = _container.read(molyProvider.notifier) as _Fixed;
    await tester.tap(find.byKey(const ValueKey('end-now')));
    await tester.pumpAndSettle();
    expect(find.text('End “I’m busy”?'), findsOneWidget);
    expect(find.text('Juno won’t see it any more.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(moly.done, isEmpty);
    await tester.tap(find.byKey(const ValueKey('end-now')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('End now'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(moly.done, ['end']);
    await close(tester);
  });

  testWidgets('a hug can be put away, and what is below glides up', (tester) async {
    final widgets = FakeWidget();
    await open(
      tester,
      paired(pair(reaction: hug, kinds: all)),
      null,
      widgets: widgets,
    );
    final below = tester.getTopLeft(find.text('Share your first moment')).dy;
    await tester.tap(find.byKey(const ValueKey('put-away')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Juno sent you a hug'), findsOneWidget, reason: 'it fades');
    await tester.pumpAndSettle();
    expect(find.text('Juno sent you a hug'), findsNothing);
    expect(below - tester.getTopLeft(find.text('Share your first moment')).dy, greaterThan(50));
    expect(widgets.changes, contains(('put away', 'g1')));
    await close(tester);
  });

  testWidgets('a free look never asks for a plan, whatever was tried before', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/personalize');
    tester.view.physicalSize = const Size(393, 3600);
    await tester.pumpAndSettle();
    final tap = tapper(tester);
    final plans = find.text('See plans').hitTestable();
    final bar = find.byKey(const ValueKey('cancel'));
    for (final (paid, free) in [('winter', 'blush'), ('cherry', 'blush'), ('cherry', 'midnight'), ('winter', 'sage')]) {
      await tap(find.byKey(ValueKey('theme-$paid')));
      expect(
        find.descendant(of: find.byType(DecideBar), matching: plans),
        findsOneWidget,
        reason: paid,
      );
      await tap(find.byKey(ValueKey('theme-$free')));
      expect(
        find.descendant(of: find.byType(DecideBar), matching: plans),
        findsNothing,
        reason: '$free after $paid',
      );
      expect(bar, free == 'blush' ? findsNothing : findsOneWidget, reason: 'back to what was there, or to be applied');
    }
    // A background of a plan goes on asking until it is changed too.
    await tap(find.byKey(const ValueKey('room-ocean')));
    await tap(find.byKey(const ValueKey('theme-blush')));
    expect(find.descendant(of: find.byType(DecideBar), matching: plans), findsOneWidget);
    await tap(find.byKey(const ValueKey('room-theme')));
    expect(bar, findsNothing);
    await close(tester);
  });

  testWidgets('a look goes to one of the widgets on the home screen, or to all of them', (tester) async {
    PlacedWidget placed(int id, String size) => PlacedWidget.fromJson({'id': id, 'size': size, 'design': 'pink_heart'});
    final widgets = FakeWidget()..onHome = [placed(1, 'small'), placed(2, 'medium')];
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/widgets', widgets: widgets);
    tester.view.physicalSize = const Size(393, 2600);
    await tester.pumpAndSettle();
    final tap = tapper(tester);
    Set<String> changed() => {
      for (final (what, _) in widgets.changes)
        if (what.startsWith('look')) what,
    };
    await tap(find.byKey(const ValueKey('design-moonlight')));
    expect(find.text('Add widget').hitTestable(), findsOneWidget, reason: 'both next to each other');
    await tap(find.byKey(const ValueKey('other')));
    await tap(
      find.descendant(
        of: find.byType(SimpleDialog),
        matching: find.textContaining(RegExp('wide', caseSensitive: false)),
      ),
    );
    expect(changed(), {'look 2'});
    expect(widgets.changes.whereType<(String, WidgetLook)>().last.$2.design, 'moonlight');
    await tap(find.byKey(const ValueKey('other')));
    await tap(find.text('All of them'));
    expect(changed(), {'look 1', 'look 2'});
    // Only one: nothing to ask.
    widgets
      ..onHome = [placed(5, 'medium')]
      ..changes.clear();
    _container.invalidate(placedWidgetsProvider);
    await tester.pumpAndSettle();
    await tap(find.byKey(const ValueKey('other')));
    expect(changed(), {'look 5'});
    await close(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('the widgets page offers to add the anniversary while there is none', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'), counts: true)), '/widgets');
    tester.view.physicalSize = const Size(393, 2600);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('show-days')), findsNothing);
    await tapper(tester)(find.byKey(const ValueKey('add-anniversary')));
    expect(find.byType(Dialog), findsWidgets);
    await close(tester);
    await open(tester, paired(pair(theirs: statusJson('AWAKE'), since: ago(300))), '/widgets');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add-anniversary')), findsNothing);
    expect(find.byKey(const ValueKey('show-days')), findsOneWidget);
    await close(tester);
    // A server from before can't keep the day.
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/widgets');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add-anniversary')), findsNothing);
    await close(tester);
  });

  testWidgets('a message is a small card with a sign, and goes by itself', (tester) async {
    await open(tester, paired(pair(mine: statusJson('BUSY'), kinds: all)), null);
    await tester.tap(find.byKey(const ValueKey('end-now')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('End now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final text = find.text('Moment ended');
    expect(text, findsOneWidget);
    final style = tester.widget<Text>(text).style!;
    final card = tester.widget<Material>(find.ancestor(of: text, matching: find.byType(Material)).first);
    expect(contrast(style.color!, card.color!), greaterThan(4.5));
    expect(find.byIcon(Icons.check_rounded), findsOneWidget, reason: 'it worked');
    expect(tester.getRect(find.byWidget(card)).bottom, lessThan(tester.getRect(find.byType(SlidingTabs)).top - 6));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(text, findsNothing);
    await close(tester);
  });

  testWidgets('the days on a widget can be left out', (tester) async {
    final widgets = FakeWidget();
    final days = find.descendant(
      of: find.byKey(const ValueKey('widget-preview')),
      matching: find.textContaining(RegExp(r'^2y 36\dd$')),
    );
    final choice = find.byKey(const ValueKey('show-days'));
    await open(
      tester,
      paired(pair(theirs: statusJson('BUSY'), since: ago(1094))),
      '/widgets',
      widgets: widgets,
    );
    tester.view.physicalSize = const Size(393, 2600);
    await tester.pumpAndSettle();
    expect(days, findsOneWidget);
    await tapper(tester)(choice);
    expect(days, findsNothing);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      expect(widgets.worn?.showDays, isFalse, reason: 'and the widget on the Home Screen is told');
      expect(WidgetLook.fromJson(widgets.worn!.toJson()), widgets.worn);
    }
    await tapper(tester)(choice);
    expect(days, findsOneWidget);
    await close(tester);

    // Nothing to choose before the day is known.
    await open(tester, paired(pair(theirs: statusJson('BUSY'))), '/widgets');
    expect(choice, findsNothing);
    await close(tester);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));

  testWidgets('what I share is one low line, with everything one can do about it', (tester) async {
    final (card, extend, end) = (
      find.descendant(of: find.byType(MyMoment), matching: find.byType(MolyPanel)),
      find.byKey(const ValueKey('extend')),
      find.byKey(const ValueKey('end-now')),
    );
    for (final kind in StatusKind.values.where((k) => k.hasEnd)) {
      final mine = statusJson(kind.wire, left: const Duration(hours: 1, minutes: 58, seconds: 30));
      await open(tester, paired(pair(mine: mine, kinds: all)), null);
      expect(tester.getSize(card).height, lessThan(80), reason: kind.wire);
      for (final part in [extend, end]) {
        expect(tester.getCenter(part).dy, moreOrLessEquals(tester.getCenter(card).dy, epsilon: 1), reason: kind.wire);
      }
      expect(find.descendant(of: card, matching: find.text('1h 58m left')), findsOneWidget);
      if (kind == StatusKind.values.firstWhere((k) => k.hasEnd)) {
        final moly = _container.read(molyProvider.notifier) as _Fixed;
        await tester.tap(extend);
        await tester.pump();
        await tester.tap(end);
        await tester.pumpAndSettle();
        await tester.tap(find.text('End now'));
        await tester.pump();
        expect(moly.done, ['extend 15', 'end']);
        await tester.pump(const Duration(seconds: 10)); // the note has gone
        await tester.tap(find.text('1h 58m left'));
        await tester.pumpAndSettle();
        expect(find.text('For how long?'), findsOneWidget, reason: 'the time asks for a length');
        final save = find.byKey(const ValueKey('how-long-done'));
        expect(tester.widget<FilledButton>(save).onPressed, isNull, reason: 'nothing was changed yet');
        await tester.tap(find.byKey(const ValueKey('last-30')));
        await tester.pumpAndSettle();
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(moly.done.last, 'change end 30');
        await tester.pump(const Duration(seconds: 10));
      }
      await close(tester);
    }

    // A moment without an end can only be ended.
    await open(tester, paired(pair(mine: statusJson('MISSING_YOU'), kinds: all)), null);
    expect(tester.getSize(card).height, lessThan(80));
    expect((extend.evaluate().length, end.evaluate().length), (0, 1));
    await close(tester);

    // The smallest phone puts the buttons below rather than cutting off a word.
    await open(
      tester,
      paired(pair(mine: statusJson('IN_MEETING'), kinds: all)),
      null,
      size: const Size(320, 568),
    );
    expect(
      tester.getTopLeft(end).dy,
      greaterThan(tester.getBottomLeft(find.descendant(of: card, matching: find.textContaining('left'))).dy - 1),
    );
    await close(tester);
  });

  testWidgets('the days together never touch what the two say', (tester) async {
    final touching = <String>[];
    for (final kind in StatusKind.values) {
      final status = statusJson(kind.wire);
      await open(tester, paired(pair(theirs: status, mine: status, since: ago(1094))), null);
      tester.view.padding = const FakeViewPadding(top: 59, bottom: 34); // a usual iPhone, where both have a bubble
      await tester.pumpAndSettle();
      final scene = find.byType(CoupleScene);
      final days = tester.getRect(find.byKey(const ValueKey('together')));
      final said = find.descendant(of: scene, matching: find.text(kind.label(Strings.of(tester.element(scene)))));
      expect(said, findsNWidgets(2));
      for (final i in [0, 1]) {
        final bubble = tester.getRect(find.ancestor(of: said.at(i), matching: find.byType(DecoratedBox)).first);
        if (bubble.inflate(3).overlaps(days)) touching.add('${kind.wire} $i $bubble $days');
      }
      tester.view.resetPadding();
      await close(tester);
    }
    expect(touching, isEmpty);
  });

  testWidgets('every moment has words, a picture and a pose, and a row of its group', (tester) async {
    for (final kind in StatusKind.values) {
      await rootBundle.load('assets/images/moment_${kind.icon}.webp');
      final pose = Pose.of(Status.fromJson(statusJson(kind.wire)));
      expect(pose, isNot(Pose.neutral), reason: kind.wire);
      await rootBundle.load('assets/characters/bun/${pose.asset}.webp');
      expect(Catalog.momentPalettes, contains(kind.wire));
    }
    expect(StatusKind.values.map((k) => k.icon).toSet(), hasLength(StatusKind.values.length), reason: 'no two alike');
    await open(tester, paired(pair(kinds: all)), '/moments');
    final rows = {
      for (final kind in StatusKind.values) tester.getTopLeft(find.byKey(ValueKey('moment-${kind.wire}'))).dy.round(),
    };
    expect(rows, hasLength(4), reason: 'together, focus, and two rows for every day');
    for (final kind in StatusKind.values) {
      final words = find.descendant(of: find.byKey(ValueKey('moment-${kind.wire}')), matching: find.byType(RichText));
      // A word that is too wide for its tile would be broken in the middle.
      final longest = tester.renderObject<RenderParagraph>(words).getMinIntrinsicWidth(double.infinity);
      expect(longest, lessThanOrEqualTo(tester.getSize(words).width + 0.5), reason: kind.wire);
      expect(tester.getSize(words).height, lessThan(40), reason: '${kind.wire}: two lines at the most');
    }
    await close(tester);
  });

  testWidgets('until when stays together, also where it needs a line of its own', (tester) async {
    for (final wide in [393.0, 360.0, 320.0]) {
      await open(
        tester,
        paired(pair(theirs: statusJson('TAKING_BREAK'), kinds: all)),
        null,
        size: Size(wide, 900),
      );
      final line = find.descendant(of: find.byType(LiveLabel), matching: find.textContaining('· Until'));
      final words = tester.renderObject<RenderParagraph>(
        find.descendant(of: line.first, matching: find.byType(RichText)),
      );
      final text = words.text.toPlainText();
      final from = text.indexOf('Until');
      final tops = words
          .getBoxesForSelection(TextSelection(baseOffset: from, extentOffset: text.length))
          .map((box) => box.top.round())
          .toSet();
      expect(tops, hasLength(1), reason: '$wide: "$text"');
      await close(tester);
    }
  });

  testWidgets('the names of moments keep clear of each other, on narrow phones too', (tester) async {
    for (final wide in [430.0, 393.0, 360.0, 320.0]) {
      await open(tester, paired(pair(kinds: all)), '/moments', size: Size(wide, 1200));
      // Where the letters are. A name of two lines is as wide as its tile, whatever stands in it.
      Rect letters(StatusKind kind) {
        final words = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.byKey(ValueKey('moment-${kind.wire}')), matching: find.byType(RichText)),
        );
        return words
            .getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: words.text.toPlainText().length))
            .map((box) => box.toRect().shift(words.localToGlobal(Offset.zero)))
            .reduce((a, b) => a.expandToInclude(b));
      }

      for (final (i, kind) in StatusKind.values.indexed) {
        for (final other in StatusKind.values.skip(i + 1)) {
          final (a, b) = (letters(kind), letters(other));
          if (a.bottom <= b.top || b.bottom <= a.top) continue;
          final gap = a.left < b.left ? b.left - a.right : a.left - b.right;
          expect(gap, greaterThanOrEqualTo(7), reason: '$wide: ${kind.name} and ${other.name}');
        }
      }
      await close(tester);
    }
  });

  testWidgets('sharing a moment: the times and the button float together, and nothing has to be scrolled', (
    tester,
  ) async {
    final kinds = [for (final kind in StatusKind.values) kind.wire];
    for (final mine in [null, statusJson('MISSING_YOU'), statusJson('IN_MEETING')]) {
      final router = await open(tester, paired(Pair.fromJson(pairJson(kinds: kinds, mine: mine))), null);
      tester.view.padding = const FakeViewPadding(top: 59, bottom: 34); // a usual iPhone, 393 x 852
      unawaited(router.push('/moments'));
      await tester.pumpAndSettle();
      expect(find.byType(FloatingBar), findsNothing, reason: 'nothing to share yet');
      // In the lowest row.
      final last = find.byKey(const ValueKey('moment-WATCHING'));
      expect(tester.getRect(last).bottom, lessThanOrEqualTo(852 - 34), reason: 'all of them are in sight');
      await tester.tap(last);
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byType(FloatingBar));
      expect(tester.getRect(last).bottom, lessThanOrEqualTo(bar.top), reason: 'the chosen one is above the bar');
      for (final part in ['minutes-15', 'minutes-custom', 'share']) {
        expect(find.byKey(ValueKey(part)).hitTestable(), findsOneWidget, reason: part);
      }
      final times = [
        for (final chip in find.byType(ChoiceChip).evaluate())
          tester.getRect(find.descendant(of: find.byWidget(chip.widget), matching: find.byType(Material)).first),
      ];
      for (var i = 1; i < times.length; i++) {
        expect(times[i].left - times[i - 1].right, moreOrLessEquals(5, epsilon: 0.6), reason: 'even gaps');
      }
      expect(times.last.right, lessThanOrEqualTo(bar.right - 8), reason: 'all of them in one row');
      expect(tester.takeException(), isNull);
      tester.view.resetPadding();
      await close(tester);
    }
  });

  testWidgets('sharing a moment on a small phone with large text: what was chosen moves out from under the bar', (
    tester,
  ) async {
    final kinds = [for (final kind in StatusKind.values) kind.wire];
    final router = await open(tester, paired(Pair.fromJson(pairJson(kinds: kinds))), null, text: 2);
    unawaited(router.push('/moments'));
    await tester.pumpAndSettle();
    final last = find.byKey(const ValueKey('moment-WATCHING'));
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    await tester.tap(last);
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byType(FloatingBar));
    expect(tester.getRect(last).bottom, lessThanOrEqualTo(bar.top));
    expect(find.byKey(const ValueKey('share')).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('a late answer still leads to the boxes for the code, being offline does not', (tester) async {
    for (final (failure, says, boxes) in [
      (ApiFailure.slow, 'This is taking longer than usual, check your email', findsOneWidget),
      (ApiFailure.offline, 'You seem to be offline. Try again in a moment.', findsNothing),
    ]) {
      await open(tester, const MolyState(phase: Phase.signedOut), '/sign-in');
      final moly = (_container.read(molyProvider.notifier) as _Fixed)..codeFails = ApiFailure(failure);
      await tester.enterText(find.byKey(const ValueKey('email')), 'robin@example.com');
      await tapper(tester)(find.byKey(const ValueKey('agree')));
      await tester.tap(find.widgetWithText(MolyButton, 'Send code'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(says), findsOneWidget);
      expect(find.byKey(const ValueKey('code')), boxes, reason: failure);
      expect(moly.codes, 1, reason: 'a second email would make the code of the first one useless');
      await tester.pump(const Duration(seconds: 6));
      await close(tester);
    }
  });

  testWidgets('a pasted code fills all six boxes, also in place of a wrong one, and is tried at once', (tester) async {
    for (final (typed, pasted) in [
      ('', '246802'),
      ('13', '246 802'),
      ('999999', 'Your Moly code is 246802. It expires in 10 minutes.'),
      ('999999', '246-802\n'),
    ]) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => switch (call.method) {
          'Clipboard.getData' => {'text': pasted},
          'Clipboard.hasStrings' => {'value': true},
          _ => null,
        },
      );
      await open(tester, const MolyState(phase: Phase.signedOut), '/sign-in');
      final moly = _container.read(molyProvider.notifier) as _Fixed;
      await tester.enterText(find.byKey(const ValueKey('email')), 'robin@example.com');
      await tapper(tester)(find.byKey(const ValueKey('agree')));
      await tapper(tester)(find.widgetWithText(MolyButton, 'Send code'));
      final boxes = find.byKey(const ValueKey('code'));
      await tester.enterText(boxes, typed);
      expect(
        find.descendant(of: boxes, matching: find.byType(InputDecorator)),
        findsNothing,
        reason: 'the field behind the boxes has no frame of its own',
      );
      expect(tester.widget<EditableText>(find.byType(EditableText)).style.color!.a, 0, reason: 'and no digits');
      await tester.pumpAndSettle();
      moly.tried.clear();
      await tester.tap(find.descendant(of: boxes, matching: find.byType(TextField)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();
      expect(moly.tried, ['246802'], reason: '$typed, then $pasted');
      for (final digit in ['4', '6', '8', '0']) {
        expect(find.descendant(of: boxes, matching: find.text(digit)), findsOneWidget);
      }
      await close(tester);
    }
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));

  testWidgets('no text on a widget is cut off, in any design, moment or size', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'), since: ago(1094))), '/widgets');
    tester.view.physicalSize = const Size(393, 2600);
    await tester.pumpAndSettle();
    final look = me!.look;
    final cut = <String>{};
    for (final kind in [...StatusKind.values, const OwnMoment('Mommy’s warm meal', '🥞'), null]) {
      // It ends on another day, which takes the most room.
      final end = DateTime.now().toUtc().add(const Duration(hours: 24)).toIso8601String();
      final status = kind == null ? null : Status.fromJson({...sharedJson(kind), 'expiresAt': end});
      for (final design in Catalog.widgets) {
        for (final calm in [false, true]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: molyTheme(molyPalettes['blush']!),
              localizationsDelegates: Strings.localizationsDelegates,
              home: UncontrolledProviderScope(
                container: _container,
                child: Column(
                  children: [
                    for (final size in WidgetSize.values)
                      WidgetPicture(
                        key: ValueKey(size),
                        partner: Person(nickname: 'Shashank', look: look, status: status),
                        look: WidgetLook(design: design.id, calm: calm),
                        size: size,
                      ),
                  ],
                ),
              ),
            ),
          );
          await tester.pump();
          for (final size in WidgetSize.values) {
            final all = tester.getRect(find.byKey(ValueKey(size)));
            for (final words in tester.renderObjectList<RenderParagraph>(
              find.descendant(of: find.byKey(ValueKey(size)), matching: find.byType(RichText)),
            )) {
              if (words.didExceedMaxLines ||
                  words.size.width + 0.5 < words.getMaxIntrinsicWidth(double.infinity) && words.maxLines == 1) {
                cut.add('${design.id}${calm ? ', calm' : ''}, ${size.name}: ${words.text.toPlainText()}');
              }
              final place = MatrixUtils.transformRect(words.getTransformTo(null), Offset.zero & words.size);
              final decoration = !words.text.toPlainText().contains(RegExp('[a-z]')); // a heart in the scene
              if (!decoration && (place.bottom > all.bottom - 4 || place.right > all.right - 4)) {
                cut.add('${design.id}${calm ? ', calm' : ''}, ${size.name}, at the edge: ${words.text.toPlainText()}');
              }
            }
          }
        }
      }
    }
    // A long name leaves the heart in this scene alone.
    await open(tester, paired(pair(name: 'Maximiliana', theirs: statusJson('AWAKE'), since: ago(1094))), '/widgets');
    final preview = find.byKey(const ValueKey('widget-preview'));
    if (find.byKey(const ValueKey('widget-hug')).evaluate().isNotEmpty) {
      final all = tester.getRect(preview);
      final heart = find.descendant(of: preview, matching: find.byIcon(Icons.favorite_rounded)).first;
      expect((tester.getRect(heart).right - all.left) / all.width, lessThan(800 / 1600));
    }
    await close(tester);
    expect(cut, isEmpty);
  });

  testWidgets('neither the check nor a lock covers anything of a design', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('FREE_FOR_CALL'), since: ago(1094))), '/widgets');
    tester.view.physicalSize = const Size(3600, 2600); // all of them next to each other
    await tester.pumpAndSettle();
    var signs = 0;
    for (final design in Catalog.widgets) {
      final tile = find.byKey(ValueKey('design-${design.id}'));
      final sign = find.descendant(of: tile, matching: find.byType(CircleAvatar));
      if (sign.evaluate().isEmpty) continue;
      signs++;
      final picture = tester.getRect(find.descendant(of: tile, matching: find.byType(WidgetPicture)));
      expect(tester.getRect(sign).top, greaterThanOrEqualTo(picture.bottom), reason: design.id);
    }
    expect(signs, greaterThan(3), reason: 'the chosen one, and those of a plan');
    await close(tester);
  });

  testWidgets('a full widget fits every design, moment and long name, and always says until when or how old', (
    tester,
  ) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'), since: ago(1000))), '/widgets');
    tester.view.physicalSize = const Size(393, 2600);
    await tester.pumpAndSettle();
    final look = me!.look;
    for (final kind in [...StatusKind.values, const OwnMoment('Mommy’s warm meal', '🥞'), null]) {
      final status = kind == null ? null : Status.fromJson(sharedJson(kind));
      for (final design in Catalog.widgets) {
        await tester.pumpWidget(
          MaterialApp(
            theme: molyTheme(molyPalettes['blush']!),
            localizationsDelegates: Strings.localizationsDelegates,
            home: UncontrolledProviderScope(
              container: _container,
              child: Column(
                children: [
                  for (final size in WidgetSize.values)
                    WidgetPicture(
                      key: ValueKey(size),
                      partner: Person(nickname: 'Maximiliana Constantina', look: look, status: status),
                      look: WidgetLook(design: design.id),
                      size: size,
                    ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '${design.id}, ${kind?.wire}');
        Finder on(WidgetSize size, String words) =>
            find.descendant(of: find.byKey(ValueKey(size)), matching: find.textContaining(RegExp(words)));
        expect(on(WidgetSize.medium, r'\dy \d+d'), findsOneWidget, reason: design.id);
        expect(on(WidgetSize.small, r'\dy \d+d'), findsNothing, reason: design.id);
        for (final size in WidgetSize.values) {
          final ends = kind?.hasEnd ?? false;
          // There is only room for one of the two on a small one.
          final aged = kind != null && !(ends && size == WidgetSize.small);
          final why = '${design.id}, $kind, $size';
          expect(on(size, r'ago$|^now$'), aged ? findsOneWidget : findsNothing, reason: why);
          expect(on(size, 'Until'), ends ? findsOneWidget : findsNothing, reason: why);
        }
      }
    }
    await close(tester);
  });

  group('notifications', () {
    final there = paired(pair());
    final question = find.byKey(const ValueKey('notices-yes'));
    FakeWidget iPhone({String allowed = 'ask', bool on = false, bool detail = false}) =>
        FakeWidget()..noticed = {'allowed': allowed, 'on': on, 'detail': detail};
    Future<void> wait(WidgetTester tester) async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    testWidgets('Moly asks once, and the phone only after a yes', (tester) async {
      final widgets = iPhone();
      await open(tester, there, null, widgets: widgets, greets: true);
      expect(question, findsNothing, reason: 'Home comes first');
      await wait(tester);
      expect(question, findsOneWidget);
      expect(find.text('Know when Juno thinks of you?'), findsOneWidget);
      expect(widgets.phoneAsked, 0);
      await tester.tap(question);
      await tester.pumpAndSettle();
      expect(question, findsNothing);
      expect(widgets.phoneAsked, 1);
      expect(_container.read(noticesProvider)!.active, isTrue);
      expect(await _container.read(vaultProvider).askedForNotices, isTrue);
      await close(tester);
    });

    testWidgets('a no is a no, also after the next start', (tester) async {
      final widgets = iPhone();
      await open(tester, there, null, widgets: widgets, greets: true);
      await wait(tester);
      await tester.tap(find.byKey(const ValueKey('notices-no')));
      await tester.pumpAndSettle();
      expect(widgets.phoneAsked, 0);
      await close(tester);
      await open(tester, there, null, widgets: widgets, greets: true, stored: {'asked-notices': 'yes'});
      await wait(tester);
      expect(question, findsNothing);
      await close(tester);
    });

    testWidgets('nobody is asked who has answered, has nobody yet, only looks around, or has an Android phone', (
      tester,
    ) async {
      for (final (state, widgets) in [
        (there, iPhone(allowed: 'yes', on: true)),
        (there, iPhone(allowed: 'no')),
        (there, FakeWidget()),
        (
          MolyState(
            phase: Phase.guest,
            profile: me,
            pair: pair(theirs: statusJson('AWAKE')),
          ),
          iPhone(),
        ),
        (alone, iPhone()),
      ]) {
        await open(tester, state, null, widgets: widgets, greets: true);
        await wait(tester);
        expect(question, findsNothing);
        await close(tester);
      }
    });

    testWidgets('the question waits until Home is free', (tester) async {
      final router = await open(tester, there, '/settings', widgets: iPhone(), greets: true);
      await wait(tester);
      expect(question, findsNothing);
      router.go('/home');
      await wait(tester);
      expect(question, findsOneWidget);
      await close(tester);
    });

    testWidgets('can be switched in the settings, with a picture of what comes', (tester) async {
      final widgets = iPhone();
      await open(tester, there, '/settings', widgets: widgets);
      final tap = tapper(tester);
      final on = find.byKey(const ValueKey('notices')), detail = find.byKey(const ValueKey('notice-detail'));
      bool value(Finder finder) => tester.widget<SwitchListTile>(finder).value;
      expect(find.text('Something new for you 💗'), findsOneWidget);
      expect(tester.widget<SwitchListTile>(detail).onChanged, isNull, reason: 'nothing to choose yet');
      await tap(on);
      await tester.pumpAndSettle();
      expect((value(on), widgets.phoneAsked), (true, 1));
      await tap(detail);
      await tester.pumpAndSettle();
      expect(value(detail), isTrue);
      expect(find.text('I miss you'), findsOneWidget);
      expect(find.text('Something new for you 💗'), findsNothing);
      await tap(on);
      await tester.pumpAndSettle();
      expect((value(on), value(detail)), (false, false));
      expect(widgets.changes.where((c) => c.$1 == 'notices').map((c) => c.$2), [
        (true, false),
        (true, true),
        (false, true),
      ]);
      await close(tester);
    });

    testWidgets('a phone that asks once more needs no visit to its settings', (tester) async {
      final widgets = iPhone(allowed: 'no')..asksAgain = true;
      await open(tester, there, '/settings', widgets: widgets);
      final on = find.byKey(const ValueKey('notices'));
      await tapper(tester)(on);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(on).value, isTrue);
      expect(widgets.changes.any((c) => c.$1 == 'phone settings'), isFalse);
      await close(tester);
    });

    testWidgets('a no to the phone can only be taken back in its settings', (tester) async {
      final widgets = iPhone()..answers = 'no';
      await open(tester, there, '/settings', widgets: widgets);
      final tap = tapper(tester);
      final on = find.byKey(const ValueKey('notices'));
      await tap(on);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(on).value, isFalse);
      expect(find.text('Off in your phone’s settings. Tap to change it.'), findsOneWidget);
      expect(widgets.changes.any((c) => c.$1 == 'phone settings'), isFalse, reason: 'somebody has just said no');
      await tap(on);
      await tester.pumpAndSettle();
      expect(widgets.changes.last.$1, 'phone settings');
      // Somebody allows them there, and comes back.
      widgets.noticed = {...widgets.noticed!, 'allowed': 'yes'};
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(on).value, isTrue);
      await close(tester);
    });

    testWidgets('no switch where there are none', (tester) async {
      await open(tester, there, '/settings');
      expect(find.text('Notifications'), findsNothing);
      await close(tester);
    });

    testWidgets('readable, tappable, labelled, and fit everywhere', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final (size, text) in const [
        (Size(393, 852), 1.0),
        (Size(740, 340), 1.0),
        (Size(320, 568), 1.0),
        (Size(320, 568), 2.0),
      ]) {
        for (final asks in [true, false]) {
          await open(
            tester,
            paired(pair(name: 'Maximiliana-Alexandrine')),
            asks ? null : '/settings',
            widgets: asks ? iPhone() : iPhone(allowed: 'yes', on: true, detail: true),
            size: size,
            text: text,
            greets: asks,
          );
          if (asks) {
            await wait(tester);
            expect(find.byKey(const ValueKey('notices-no')), findsOneWidget);
          }
          expect(tester.takeException(), isNull, reason: '$size, $text');
          if (size.width == 393) {
            await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
            await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          }
          await close(tester);
        }
      }
      semantics.dispose();
    });
  });
}
