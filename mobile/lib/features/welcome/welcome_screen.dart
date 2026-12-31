import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';

/// The first screen, after the owner's design. It keeps its own colours, whatever theme was used last on
/// this phone.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  static const _pink = Color(0xFFFFA1CE);
  static const _ink = Color(0xFF2E2324);
  static const _quiet = Color(0xFF6B6062);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final theme = molyTheme(molyPalettes['blush']!);
    TextStyle font(double size, double height, FontWeight weight, Color color, {double spacing = 0}) =>
        phoneFont(TextStyle(fontSize: size, height: height / size, fontWeight: weight, color: color))
            .copyWith(letterSpacing: spacing);
    ButtonStyle tall(ButtonStyle style) =>
        style.copyWith(minimumSize: const WidgetStatePropertyAll(Size(MolyTokens.minTapSize, 54)));

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.62],
              colors: [_pink, Colors.white],
            ),
          ),
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        children: [
                          const SizedBox(height: 15),
                          const MolyWordmark(size: 27, color: _ink, heart: Color(0xFFFF1967)),
                          // Takes the room the words leave, and never less than enough to see both faces.
                          Expanded(
                            flex: 289,
                            child: FractionallySizedBox(
                              widthFactor: 0.683,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(minHeight: 200),
                                child: const _Couple(),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceLg),
                            child: Semantics(
                              header: true,
                              child: Text(
                                s.welcomeTitle,
                                style: font(36, 41, FontWeight.w700, _ink),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          const SizedBox(height: 19),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceLg),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: MediaQuery.textScalerOf(context).scale(290)),
                              child: Text(
                                s.welcomeBody,
                                style: font(17, 23, FontWeight.w400, _quiet, spacing: -0.54),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          const SizedBox(height: MolyTokens.spaceLg),
                          const Spacer(flex: 35),
                          Theme(
                            data: theme.copyWith(
                              filledButtonTheme: FilledButtonThemeData(style: tall(theme.filledButtonTheme.style!)),
                              elevatedButtonTheme: ElevatedButtonThemeData(
                                style: tall(theme.elevatedButtonTheme.style!)
                                    .copyWith(backgroundColor: const WidgetStatePropertyAll(Color(0xFFFFD9EB))),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceLg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: 12,
                                children: [
                                  MolyButton(
                                    s.welcomeGuest,
                                    onPressed: ref.read(molyProvider.notifier).enterPreview,
                                    onward: true,
                                  ),
                                  MolyButton.soft(
                                    s.welcomeStart,
                                    onPressed: () async => context.push('/sign-in?new=1'),
                                  ),
                                  // The whole line can be tapped, not only its last two words.
                                  TextButton(
                                    onPressed: () => context.push('/sign-in'),
                                    child: Text.rich(
                                      TextSpan(
                                        text: '${s.welcomeHaveAccount} ',
                                        style: font(15, 22, FontWeight.w400, _quiet, spacing: -0.3),
                                        children: [
                                          TextSpan(
                                            text: s.welcomeSignIn,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: theme.colorScheme.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// As a background it has no size of its own, so the column alone decides the height.
class _Couple extends StatelessWidget {
  const _Couple();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      image: DecorationImage(image: AssetImage('assets/images/couple.webp'), fit: BoxFit.contain),
    ),
    child: SizedBox.expand(),
  );
}
