import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/name_screen.dart';
import '../../features/auth/sign_in_screen.dart';
import '../../features/character/character_screen.dart';
import '../../features/guide/guide_screen.dart';
import '../../features/hearts/achievements_screen.dart';
import '../../features/hearts/collection_screen.dart';
import '../../features/hearts/hearts_screen.dart';
import '../../features/hearts/history_screen.dart';
import '../../features/hearts/item_screen.dart';
import '../../features/hearts/shop_screen.dart';
import '../../features/hearts/streak_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/legal/legal_screen.dart';
import '../../features/moments/moments_screen.dart';
import '../../features/moments/own_moment_screen.dart';
import '../../features/pairing/invite_screen.dart';
import '../../features/pairing/pair_screen.dart';
import '../../features/pairing/together_screen.dart';
import '../../features/partner/partner_screen.dart';
import '../../features/personalize/personalize_screen.dart';
import '../../features/plans/plans_screen.dart';
import '../../features/settings/delete_account_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/shell/tab_shell.dart';
import '../../features/welcome/splash_screen.dart';
import '../../features/welcome/welcome_screen.dart';
import '../../features/widgets/widgets_screen.dart';
import '../legal.dart';
import '../model/models.dart';
import '../state/guide.dart';
import '../state/hearts.dart';
import '../state/intro.dart';
import '../state/moly_controller.dart';

/// Where each stage starts, and what else it may open. The stage decides, never the screen.
const _tabs = ['/home', '/home/partner', '/widgets', '/personalize'];
const _moments = ['/moments', '/own-moment'];
const _legal = ['/terms', '/privacy'];
const _allowed = {
  Phase.loading: ['/splash'],
  Phase.signedOut: ['/welcome', '/sign-in', ..._legal],
  Phase.guest: [..._tabs, '/guide', ..._moments, '/plans', '/character', '/settings', '/sign-in', ..._legal],
  Phase.needsCharacter: ['/name', '/delete-account', ..._legal],
  Phase.unpaired: ['/pair', '/invite', '/plans', '/character', '/settings', '/delete-account', ..._legal],
  Phase.exploring: [..._tabs, '/guide', ..._moments, '/plans', '/character', '/settings', '/delete-account', ..._legal],
  Phase.paired: [..._tabs, '/guide', ..._moments, '/plans', '/character', '/settings', '/delete-account', ..._legal],
};

/// What Hearts add to it. A guest may look at everything, but has no wallet.
const _shop = ['/shop', '/shop-item', '/hearts'];
const _wallet = ['/streak', '/achievements', '/heart-history', '/collection'];
const _withHearts = {
  Phase.guest: _shop,
  Phase.exploring: [..._shop, ..._wallet],
  Phase.paired: [..._shop, ..._wallet],
};

/// Keeps an address that arrives before the first screen exists. Android does that when someone taps the widget and
/// it brings back an app whose process it had stopped earlier. Flutter alone would drop the address and open home.
class EarlyLink with WidgetsBindingObserver {
  static EarlyLink? _listening;
  String? _path;

  /// Call first thing in `main`.
  static void listen() => WidgetsBinding.instance.addObserver(_listening = EarlyLink());

  /// For what starts Moly without an address of its own.
  static void expect(String path) => _listening?._path = path;

  /// The router listens for itself from here on.
  static String? take() {
    final link = _listening;
    if (link == null) return null;
    WidgetsBinding.instance.removeObserver(link);
    _listening = null;
    return link._path;
  }

  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) async {
    _path = routeInformation.uri.path;
    return true;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final stage = ValueNotifier<(Phase, bool, bool, bool, bool)>((Phase.loading, false, false, false, false));
  void update() {
    final moly = ref.read(molyProvider);
    stage.value = (moly.phase, moly.justPaired, moly.fresh, ref.read(introProvider), ref.read(guideProvider));
  }

  ref.listen(molyProvider.select((s) => (s.phase, s.justPaired, s.fresh)), (_, _) => update());
  ref.listen(introProvider, (_, _) => update());
  ref.listen(guideProvider, (_, _) => update());
  update();

  var wanted = EarlyLink.take(); // opened from the widget before the app had finished loading
  // Someone who tapped the widget wants to see their partner, not the opening.
  var direct = wanted != null;
  final root = GlobalKey<NavigatorState>();
  final hearts = ref.read(heartsOnProvider);
  late final GoRouter router;
  router = GoRouter(
    navigatorKey: root,
    initialLocation: '/splash',
    refreshListenable: stage,
    redirect: (context, state) {
      final (phase, justPaired, fresh, opening, guideDue) = stage.value;
      final here = state.uri.path;
      if (phase == Phase.loading || opening && !direct) {
        if (here != '/splash' && here != '/') {
          wanted = here;
          direct = true;
        }
        return here == '/splash' ? null : '/splash';
      }
      // Signing in happens on top of a preview. It stays open until the server has answered, and knows what to do next.
      final top = router.routerDelegate.currentConfiguration.matches.lastOrNull;
      if (top is ImperativeRouteMatch && top.matches.uri.path == '/sign-in') {
        if (phase == Phase.signedOut) return null;
        wanted = top.matches.uri.queryParameters['next'];
      }
      if (justPaired) return here == '/together' ? null : '/together';
      if (fresh) return const ['/character', '/plans'].contains(here) ? null : '/character';
      final allowed = [..._allowed[phase]!, if (hearts) ...?_withHearts[phase]];
      if (guideDue && here == '/home' && allowed.contains('/guide')) return '/guide'; // once, for someone new
      if (allowed.contains(here)) return null;
      final next = allowed.contains(wanted) ? wanted! : allowed.first;
      if (phase != Phase.needsCharacter) wanted = null;
      return next;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/splash'), // the stage decides
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(
        path: '/sign-in',
        builder: (_, state) => SignInScreen(isNew: state.uri.queryParameters['new'] == '1'),
      ),
      GoRoute(path: '/name', builder: (_, _) => const NameScreen()),
      GoRoute(path: '/character', builder: (_, _) => const CharacterScreen()),
      GoRoute(path: '/pair', builder: (_, _) => const PairScreen()),
      GoRoute(
        path: '/invite',
        builder: (_, state) => InviteScreen(code: state.uri.queryParameters['code']),
      ),
      GoRoute(path: '/together', builder: (_, _) => const TogetherScreen()),
      GoRoute(
        path: '/guide',
        builder: (_, state) => GuideScreen(
          part: GuidePart.byName(state.uri.queryParameters['part']),
          at: int.tryParse(state.uri.queryParameters['at'] ?? '') ?? 0,
        ),
      ),
      StatefulShellRoute(
        builder: (_, _, tabs) => TabShell(tabs),
        navigatorContainerBuilder: (_, tabs, children) => FadingTabs(index: tabs.currentIndex, children: children),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const HomeScreen(),
                // Nested, so a tap on the widget opens it with home underneath.
                routes: [GoRoute(path: 'partner', parentNavigatorKey: root, builder: (_, _) => const PartnerScreen())],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/widgets', builder: (_, _) => const WidgetsScreen())],
          ),
          if (hearts)
            StatefulShellBranch(
              routes: [GoRoute(path: '/shop', builder: (_, _) => const ShopScreen())],
            ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/personalize',
                builder: (_, state) => PersonalizeScreen(shortcuts: state.uri.queryParameters['shortcuts']),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/moments',
        builder: (_, state) => MomentsScreen(kind: StatusKind.byWire(state.uri.queryParameters['kind'])),
      ),
      GoRoute(
        path: '/own-moment',
        builder: (_, state) => OwnMomentScreen(before: OwnMoment.byId(state.uri.queryParameters['of'])),
      ),
      GoRoute(
        path: '/plans',
        builder: (_, state) => PlansScreen(plan: state.uri.queryParameters['plan']),
      ),
      if (hearts) ...[
        GoRoute(
          path: '/shop-item',
          builder: (_, state) =>
              ItemScreen(ShopItem.values.asNameMap()[state.uri.queryParameters['id']] ?? ShopItem.values.first),
        ),
        GoRoute(path: '/hearts', builder: (_, _) => const HeartsScreen()),
        GoRoute(path: '/heart-history', builder: (_, _) => const HistoryScreen()),
        GoRoute(path: '/streak', builder: (_, _) => const StreakScreen()),
        GoRoute(path: '/achievements', builder: (_, _) => const AchievementsScreen()),
        GoRoute(path: '/collection', builder: (_, _) => const CollectionScreen()),
      ],
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/delete-account', builder: (_, _) => const DeleteAccountScreen()),
      for (final text in LegalText.values) GoRoute(path: text.path, builder: (_, _) => LegalScreen(text)),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    stage.dispose();
  });
  return router;
});
