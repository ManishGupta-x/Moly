import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/sections.dart';

/// The way in, built like the first screen: the name, the couple, a few words, and what to do right below them.
class EntryPage extends StatelessWidget {
  const EntryPage({required this.title, required this.body, required this.fields, required this.actions, super.key});

  final String title;
  final String body;

  /// Stand together on one card.
  final List<Widget> fields;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    // The picture makes room for the keyboard, and on phones that are low anyway.
    final roomy = MediaQuery.viewInsetsOf(context).bottom == 0 && MediaQuery.sizeOf(context).height > 640;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const MolyTopBar(named: true),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: AnimatedOpacity(
                                opacity: roomy ? 1 : 0,
                                duration: context.feedback,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(minHeight: roomy ? 120 : 0),
                                  child: const FractionallySizedBox(widthFactor: 0.62, child: _Couple()),
                                ),
                              ),
                            ),
                            const SizedBox(height: MolyTokens.spaceMd),
                            Inset(
                              child: Semantics(
                                header: true,
                                child: Text(title, style: context.text.headlineMedium, textAlign: TextAlign.center),
                              ),
                            ),
                            const SizedBox(height: MolyTokens.spaceXs),
                            Inset(
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(maxWidth: MediaQuery.textScalerOf(context).scale(300)),
                                  child: Text(body, textAlign: TextAlign.center),
                                ),
                              ),
                            ),
                            const SizedBox(height: MolyTokens.spaceLg),
                            CardList(children: fields),
                            const SizedBox(height: MolyTokens.spaceMd),
                            Inset(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: MolyTokens.spaceSm,
                                children: actions,
                              ),
                            ),
                            const SizedBox(height: MolyTokens.spaceLg),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// As a background it has no size of its own, so the page alone decides the height.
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
