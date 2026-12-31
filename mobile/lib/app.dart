import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/localization/strings.dart';
import 'core/routing/router.dart';
import 'core/state/appearance.dart';
import 'core/state/language.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/tokens.g.dart';

class MolyApp extends ConsumerWidget {
  const MolyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(widgetDisplayProvider);
    final Style style = ref.watch(triedStyleProvider) ?? ref.watch(styleProvider);
    final still = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    return MaterialApp.router(
      onGenerateTitle: (context) => Strings.of(context).appName,
      theme: molyTheme(molyPalettes[style.light]!, accent: style.accent),
      darkTheme: molyTheme(molyPalettes[style.dark]!, accent: style.accent),
      themeMode: ThemeMode.values.byName(style.mode.name),
      scrollBehavior: const MolyScrolling(),
      themeAnimationStyle: AnimationStyle(duration: still ? Duration.zero : MolyTokens.feedback),
      builder: (context, child) => AnnotatedRegion(
        value: (context.moly.palette.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
        ),
        child: child!,
      ),
      routerConfig: ref.watch(routerProvider),
      locale: switch (ref.watch(languageProvider)) {
        null => null,
        final language => Locale(language),
      },
      localizationsDelegates: Strings.localizationsDelegates,
      supportedLocales: Strings.supportedLocales,
      debugShowCheckedModeBanner: false,
    );
  }
}
