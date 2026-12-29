import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/localization/strings.dart';
import 'core/routing/router.dart';
import 'core/theme/app_theme.dart';

class MolyApp extends ConsumerWidget {
  const MolyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    onGenerateTitle: (context) => Strings.of(context).appName,
    theme: molyTheme(),
    routerConfig: ref.watch(routerProvider),
    localizationsDelegates: Strings.localizationsDelegates,
    supportedLocales: Strings.supportedLocales,
    debugShowCheckedModeBanner: false,
  );
}
