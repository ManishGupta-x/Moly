import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/sign_in_screen.dart';
import '../../features/character/character_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/pairing/invite_screen.dart';
import '../../features/pairing/pair_screen.dart';
import '../../features/pairing/together_screen.dart';
import '../../features/partner/partner_screen.dart';
import '../../features/settings/delete_account_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/welcome/splash_screen.dart';
import '../../features/welcome/welcome_screen.dart';
import '../../features/widget_guide/widget_screen.dart';
import '../state/moly_controller.dart';

/// Where each stage starts, and what else it may open. The stage decides, never the screen.
const _allowed = {
  Phase.loading: ['/splash'],
  Phase.signedOut: ['/welcome', '/sign-in'],
  Phase.needsCharacter: ['/character'],
  Phase.unpaired: ['/pair', '/invite', '/character', '/settings', '/delete-account'],
  Phase.exploring: ['/home', '/home/partner', '/widget', '/character', '/settings', '/delete-account'],
  Phase.paired: ['/home', '/home/partner', '/widget', '/character', '/settings', '/delete-account'],
};

/// Keeps an address that arrives before the first screen exists. Android does that when someone taps the widget and
/// it brings back an app whose process it had stopped earlier. Flutter alone would drop the address and open home.
class EarlyLink with WidgetsBindingObserver {
  static EarlyLink? _listening;
  String? _path;

  /// Call first thing in `main`.
  static void listen() => WidgetsBinding.instance.addObserver(_listening = EarlyLink());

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
  final stage = ValueNotifier<(Phase, bool)>((Phase.loading, false));
  ref.listen(
    molyProvider.select((s) => (s.phase, s.justPaired)),
    (_, next) => stage.value = next,
    fireImmediately: true,
  );

  var wanted = EarlyLink.take(); // opened from the widget before the app had finished loading
  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: stage,
    redirect: (context, state) {
      final (phase, justPaired) = stage.value;
      final here = state.uri.path;
      if (phase == Phase.loading) {
        if (here != '/splash') wanted = here;
        return here == '/splash' ? null : '/splash';
      }
      if (justPaired) return here == '/together' ? null : '/together';
      final allowed = _allowed[phase]!;
      if (allowed.contains(here)) return null;
      final next = allowed.contains(wanted) ? wanted! : allowed.first;
      wanted = null;
      return next;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(
        path: '/sign-in',
        builder: (_, state) => SignInScreen(isNew: state.uri.queryParameters['new'] == '1'),
      ),
      GoRoute(path: '/character', builder: (_, _) => const CharacterScreen()),
      GoRoute(path: '/pair', builder: (_, _) => const PairScreen()),
      GoRoute(
        path: '/invite',
        builder: (_, state) => InviteScreen(code: state.uri.queryParameters['code']),
      ),
      GoRoute(path: '/together', builder: (_, _) => const TogetherScreen()),
      GoRoute(
        path: '/home',
        builder: (_, _) => const HomeScreen(),
        // Nested, so a tap on the widget opens it with home underneath.
        routes: [GoRoute(path: 'partner', builder: (_, _) => const PartnerScreen())],
      ),
      GoRoute(path: '/widget', builder: (_, _) => const WidgetScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/delete-account', builder: (_, _) => const DeleteAccountScreen()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    stage.dispose();
  });
  return router;
});
