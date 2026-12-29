import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              children: [
                // Takes the room the words leave, and never less than enough to see both faces.
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 260),
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (box) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.86, 1],
                        colors: [Colors.black, Colors.transparent],
                      ).createShader(box),
                      child: const _Picture(),
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      MolyTokens.spaceGutter,
                      0,
                      MolyTokens.spaceGutter,
                      MolyTokens.spaceMd,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: MolyTokens.spaceSm,
                      children: [
                        Text('${s.appName} ♡', style: context.text.titleMedium, textAlign: TextAlign.center),
                        Semantics(
                          header: true,
                          child: Text(s.welcomeTitle, style: context.text.headlineMedium, textAlign: TextAlign.center),
                        ),
                        Text(s.welcomeBody, textAlign: TextAlign.center),
                        Text(s.welcomePromise, style: context.text.bodySmall, textAlign: TextAlign.center),
                        const SizedBox(height: MolyTokens.spaceSm),
                        MolyButton(s.welcomeGuest, onPressed: ref.read(molyProvider.notifier).enterPreview),
                        MolyButton.soft(s.welcomeStart, onPressed: () async => context.push('/sign-in?new=1')),
                        TextButton(onPressed: () => context.push('/sign-in'), child: Text(s.welcomeSignIn)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// As a background it has no size of its own, so the column alone decides the height.
class _Picture extends StatelessWidget {
  const _Picture();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      image: DecorationImage(
        image: AssetImage('assets/images/welcome.webp'),
        fit: BoxFit.cover,
        alignment: Alignment(0, 0.6),
      ),
    ),
    child: SizedBox.expand(),
  );
}
