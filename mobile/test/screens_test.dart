import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moly/app.dart';
import 'package:moly/core/character_art.dart';
import 'package:moly/core/model/models.dart';
import 'package:moly/core/platform/widget_bridge.dart';
import 'package:moly/core/routing/router.dart';
import 'package:moly/core/state/moly_controller.dart';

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
}

void main() {
  late CharacterManifest manifest;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    manifest = await CharacterManifest.instance;
    // Real letter widths. The default test font would hide or invent overflows.
    await (FontLoader('Baloo 2')..addFont(rootBundle.load('assets/fonts/Baloo2.ttf'))).load();
  });

  final me = Profile.fromJson(profileJson);
  Pair pair({Json? theirs, Json? mine, Json? reaction, bool paused = false, String name = 'Juno'}) =>
      Pair.fromJson(pairJson(theirs: theirs, mine: mine, reaction: reaction, paused: paused, name: name));
  MolyState paired(Pair pair, {bool offline = false, bool justPaired = false}) => MolyState(
    phase: Phase.paired,
    profile: me,
    pair: pair,
    offline: offline,
    justPaired: justPaired,
    syncedAt: DateTime.now(),
  );
  final hug = {...statusJson('HUG'), 'id': 'g1'};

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
    'widget guide': (paired(pair(theirs: statusJson('AWAKE'))), '/widget'),
    'settings': (paired(pair()), '/settings'),
    'delete account': (paired(pair()), '/delete-account'),
  };

  Future<GoRouter> open(WidgetTester tester, MolyState state, String? path, {double text = 1}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = text == 1 ? const Size(393, 852) : const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final container = ProviderContainer(
      overrides: [
        molyProvider.overrideWith(() => _Fixed(state)),
        manifestProvider.overrideWith((ref) => manifest),
        widgetBridgeProvider.overrideWithValue(FakeWidget()),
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
      await tester.pumpWidget(const SizedBox());
    });
    testWidgets('$name: small phone with 200% text does not overflow', (tester) async {
      await open(tester, state, path, text: 2);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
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
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a widget tap opens the partner with home underneath', (tester) async {
    final router = await open(tester, paired(pair(theirs: statusJson('AWAKE'))), '/home/partner');
    expect(router.canPop(), isTrue);
    router.pop();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/home');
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
  });

  testWidgets('the stage decides which screens open', (tester) async {
    final router = await open(tester, const MolyState(phase: Phase.signedOut), '/home');
    expect(router.state.uri.path, '/welcome');
  });

  testWidgets('exploring without a partner: every real action asks for one, and nothing is sent', (tester) async {
    final semantics = tester.ensureSemantics();
    // Tall enough to see everything. Pages are pushed on the real router with the real controller methods.
    final router = await open(tester, MolyState(phase: Phase.unpaired, profile: me), null);
    tester.view.physicalSize = const Size(393, 1400);
    await tester.pumpAndSettle();

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> expectSheetAfter(Finder finder) async {
      await tap(finder);
      expect(find.text('You need a partner first'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tap(find.text('Keep exploring'));
      expect(find.text('You need a partner first'), findsNothing);
    }

    await tap(find.text('Explore Moly first'));
    expect(router.state.uri.path, '/home');
    expect(find.textContaining('Juno is a sample partner'), findsOneWidget);

    await expectSheetAfter(find.byKey(const ValueKey('share-SLEEPING')));
    expect(find.text('Sleeping'), findsNWidgets(2), reason: 'the tile, and the bubble that previews it');
    await tap(find.text('Next moment'));
    expect(find.text('Juno sent you a hug'), findsOneWidget);

    await tap(find.text('Reply to Juno'));
    expect(router.state.uri.path, '/home/partner');
    await expectSheetAfter(find.text('Send a hug'));

    router.go('/widget');
    await tester.pumpAndSettle();
    await expectSheetAfter(find.text('Add small widget'));
    router.go('/settings');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('disconnect')), findsNothing);
    await expectSheetAfter(find.byKey(const ValueKey('pause')));

    router.go('/home');
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute(); // the phone's back button
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/pair');

    await tap(find.text('Explore Moly first'));
    await tap(find.byKey(const ValueKey('share-BUSY')));
    await tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Invite your person')));
    expect(router.state.uri.path, '/pair');
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });
}
