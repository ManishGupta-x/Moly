import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';

/// The first screen, after the owner's design. It keeps its own colours and the phone's own font, whatever theme was
/// used last on this phone.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  static const _pink = Color(0xFFFFBCD5);
  static const _ink = Color(0xFF2E2324);
  static const _quiet = Color(0xFF6B6062);
  static const _berry = Color(0xFFAD3F52);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final theme = Theme.of(context);
    final iPhone = theme.platform == TargetPlatform.iOS;
    // Apple draws its font differently from 20 points on.
    TextStyle font(double size, double height, FontWeight weight, Color color, {double spacing = 0}) => TextStyle(
      fontFamily: iPhone ? (size < 20 ? 'CupertinoSystemText' : 'CupertinoSystemDisplay') : 'Roboto',
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      color: color,
      letterSpacing: spacing,
    );
    ButtonStyle pill(ButtonStyle style, Color back, Color front) => style.copyWith(
      minimumSize: const WidgetStatePropertyAll(Size(MolyTokens.minTapSize, 54)),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      textStyle: WidgetStatePropertyAll(font(17, 22, FontWeight.w600, front, spacing: -0.6)),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) ? back.withValues(alpha: 0.45) : back,
      ),
      foregroundColor: WidgetStatePropertyAll(front),
    );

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
                          const _Wordmark(),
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
                              filledButtonTheme: FilledButtonThemeData(
                                style: pill(theme.filledButtonTheme.style!, _berry, const Color(0xFFFFFCFA)),
                              ),
                              elevatedButtonTheme: ElevatedButtonThemeData(
                                style: pill(
                                  theme.elevatedButtonTheme.style!,
                                  const Color(0xFFF7EAE7),
                                  const Color(0xFF8F3346),
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceLg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: 12,
                                children: [
                                  MolyButton(s.welcomeGuest, onPressed: ref.read(molyProvider.notifier).enterPreview),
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
                                            style: const TextStyle(fontWeight: FontWeight.w600, color: _berry),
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

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        Strings.of(context).appName,
        style: MolyTokens.heading.copyWith(
          fontSize: 27,
          height: 38 / 27,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.5,
          color: WelcomeScreen._ink,
        ),
      ),
      const SizedBox(width: 4),
      Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Transform.rotate(
          angle: 0.17,
          child: const Icon(Icons.favorite_rounded, size: 19, color: Color(0xFFD36069)),
        ),
      ),
    ],
  );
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
