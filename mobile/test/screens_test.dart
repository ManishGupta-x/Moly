import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moly/app.dart';
import 'package:moly/core/character_art.dart';
import 'package:moly/core/model/models.dart';
import 'package:moly/core/platform/widget_bridge.dart';
import 'package:moly/core/routing/router.dart';
import 'package:moly/core/state/access.dart';
import 'package:moly/core/state/appearance.dart';
import 'package:moly/core/state/moly_controller.dart';
import 'package:moly/core/theme/app_theme.dart';
import 'package:moly/core/theme/tokens.g.dart';
import 'package:moly/features/settings/settings_screen.dart';
import 'package:moly/features/shell/tab_shell.dart';
import 'package:moly/shared/components/couple_scene.dart';
import 'package:moly/shared/components/moly_character.dart';
import 'package:moly/shared/components/moly_page.dart';
import 'package:moly/shared/components/moments.dart';

import 'fakes.dart';

/// The app with a fixed state: no network, no storage.
class _Fixed extends MolyController {
  _Fixed(this.fixed);

  final MolyState fixed;

  @override
  MolyState build() => fixed;

  @override
  Future<Invite?> currentInvite() async => null;

  @override
  Future<void> requestDeletionCode() async {}

  @override
  Future<void> requestCode(String email) async {}

  bool enteredPreview = false;

  @override
  Future<void> enterPreview() async => enteredPreview = true;

  void Function(StatusKind kind, Duration? duration)? onShare;

  @override
  Future<void> share(StatusKind kind, {Duration? duration}) async {
    if (state.previewing) return super.share(kind, duration: duration);
    onShare!(kind, duration);
  }
}

/// The free plan, without asking a server.
class _NoShop extends AccessController {
  @override
  Access build() => const Access();
}

late ProviderContainer _container;

/// Also ends the timers behind the app, which the test would otherwise find running.
Future<void> close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  _container.dispose();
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
  }) =>
      Pair.fromJson(pairJson(theirs: theirs, mine: mine, reaction: reaction, paused: paused, name: name, kinds: kinds));
  MolyState paired(Pair pair, {bool offline = false, bool justPaired = false}) => MolyState(
    phase: Phase.paired,
    profile: me,
    pair: pair,
    offline: offline,
    justPaired: justPaired,
    syncedAt: DateTime.now(),
  );
  final hug = {...statusJson('HUG'), 'id': 'g1'};

  final all = [for (final kind in StatusKind.values) kind.wire];

  final cases = <String, (MolyState, String?)>{
    'splash offline': (const MolyState(offline: true), null),
    'welcome': (const MolyState(phase: Phase.signedOut), null),
    'sign in': (const MolyState(phase: Phase.signedOut), '/sign-in'),
    'create character': (const MolyState(phase: Phase.needsCharacter), null),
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
    'widgets': (paired(pair(theirs: statusJson('AWAKE'))), '/widgets'),
    'personalize': (paired(pair(theirs: statusJson('AWAKE'))), '/personalize'),
    'plans': (paired(pair()), '/plans'),
    'settings': (paired(pair()), '/settings'),
    'delete account': (paired(pair()), '/delete-account'),
  };

  Future<GoRouter> open(
    WidgetTester tester,
    MolyState state,
    String? path, {
    double text = 1,
    Size? size,
    FakeWidget? widgets,
    void Function(StatusKind kind, Duration? duration)? onShare,
  }) async {
    FlutterSecureStorage.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size ?? (text == 1 ? const Size(393, 852) : const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final container = _container = ProviderContainer(
      overrides: [
        molyProvider.overrideWith(() => _Fixed(state)..onShare = onShare),
        accessProvider.overrideWith(_NoShop.new),
        manifestProvider.overrideWith((ref) => manifest),
        widgetBridgeProvider.overrideWithValue(widgets ?? FakeWidget()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const MolyApp()));
    await tester.pump(const Duration(milliseconds: 600));
    final router = container.read(routerProvider);
    if (path != null) {
      router.go(path);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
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

  testWidgets('email and code are one page that fades from step to step', (tester) async {
    await open(tester, const MolyState(phase: Phase.signedOut), '/sign-in');
    await tester.enterText(find.byKey(const ValueKey('email')), 'robin@example.com');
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
    await tap(find.text('Reply to Juno'));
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
    final home = find.text('Reply to Juno', skipOffstage: false);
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

  testWidgets('words are in the phone’s own font, the name and the widgets are not', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/widgets');
    String? font(Finder text) => tester
        .widget<RichText>(find.descendant(of: text.first, matching: find.byType(RichText)))
        .text
        .style!
        .fontFamily;
    final phone = debugDefaultTargetPlatformOverride == TargetPlatform.iOS ? startsWith('CupertinoSystem') : 'Roboto';
    expect(font(find.text('Color')), phone);
    expect(font(find.text('Add widget')), phone);
    expect(font(find.descendant(of: find.byType(MolyWordmark), matching: find.text('Moly'))), MolyTokens.fontFamily);
    expect(
      font(find.descendant(of: find.byKey(const ValueKey('widget-preview')), matching: find.text('Awake'))),
      MolyTokens.fontFamily,
    );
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
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), null);
    Rect room() => tester.getRect(find.byType(CoupleScene));
    double apart() {
      final people = find.descendant(of: find.byType(CoupleScene), matching: find.byType(MolyCharacter));
      return tester.getCenter(people.last).dx - tester.getCenter(people.first).dx;
    }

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
    expect(tester.elementList(find.byType(MolyCharacter)), people, reason: 'a person built anew would flicker');
    await finger.up();
    await tester.pumpAndSettle();
    expect(room(), before);
    expect(apart(), distance);
    await close(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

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
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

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
    final sent = <(StatusKind, Duration?)>[];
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
    expect(find.textContaining('Devoted'), findsWidgets);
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

  testWidgets('chips can be read, chosen or not', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'), kinds: all)), '/moments');
    tester.view.physicalSize = const Size(393, 1600);
    await tester.pumpAndSettle();
    await tapper(tester)(find.text('In a meeting'));
    for (final (label, chosen) in [('15 min', false), ('30 min', true)]) {
      final chip = find.widgetWithText(ChoiceChip, label);
      final text = tester.widget<RichText>(find.descendant(of: chip, matching: find.byType(RichText)));
      final colors = Theme.of(tester.element(chip)).colorScheme;
      expect(contrast(text.text.style!.color!, chosen ? colors.primary : colors.secondary), greaterThan(4.5));
      expect(text.text.style!.fontFamily, phoneFont(MolyTokens.body).fontFamily);
    }
    await close(tester);
  });

  testWidgets('a patterned outfit can be tried on, and saving it needs its plan', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/character');
    tester.view.physicalSize = const Size(393, 2600);
    await tester.pumpAndSettle();
    final tap = tapper(tester);
    expect(find.text('That’s me'), findsOneWidget);
    await tap(find.byKey(const ValueKey('outfit-picnic')));
    expect(find.text('That’s me'), findsNothing);
    expect(find.textContaining('uses something from Smitten'), findsOneWidget);
    expect(find.text('See plans'), findsOneWidget);
    await tap(find.bySemanticsLabel(RegExp('Outfit 3 of 5')));
    expect(find.text('That’s me'), findsOneWidget);
    await close(tester);
  });

  testWidgets('saving without a nickname leads back to its field', (tester) async {
    await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/character', size: const Size(393, 560));
    final name = find.byKey(const ValueKey('nickname'));
    await tester.enterText(name, '');
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('That’s me'));
    await tester.pumpAndSettle();
    expect(name.hitTestable(), findsNothing);
    await tapper(tester)(find.text('That’s me'));
    expect(name.hitTestable(), findsOneWidget);
    expect(find.text('What does your partner call you?').hitTestable(), findsOneWidget);
    await close(tester);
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
    await tap(find.text('Moonlight · Wide'));
    await tap(find.byKey(const ValueKey('color-sage')));
    await tap(find.text('Apply'));
    expect(widgets.changes, [('look 2', const WidgetLook(design: 'moonlight', color: 'sage'))]);
    await tap(find.text('Cancel'));
    await tap(find.byKey(const ValueKey('design-storybook')));
    expect(find.byKey(const ValueKey('add-widget')), findsNothing);
    expect(find.text('Included in Devoted'), findsWidgets);
    await tap(find.byKey(const ValueKey('design-bloom')));
    widgets.canPlace = false;
    await tap(find.byKey(const ValueKey('add-widget')));
    expect(find.textContaining('Touch and hold'), findsOneWidget);
    expect(find.text('It’s on your home screen.'), findsNothing);
    await close(tester);
  });
}
