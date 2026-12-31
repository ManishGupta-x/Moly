import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/routing/router.dart';
import 'core/state/appearance.dart';
import 'core/state/intro.dart';
import 'core/storage/vault.dart';

Future<void> main() async {
  final phone = WidgetsFlutterBinding.ensureInitialized().platformDispatcher.accessibilityFeatures;
  EarlyLink.listen();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Baloo 2'], await rootBundle.loadString('assets/fonts/Baloo2-OFL.txt'));
  });
  final looks = await const Vault().appearances ?? {};
  runApp(
    ProviderScope(
      overrides: [
        savedAppearancesProvider.overrideWithValue(looks),
        introProvider.overrideWith(() => Intro(plays: !phone.disableAnimations && !phone.reduceMotion)),
      ],
      child: const MolyApp(),
    ),
  );
}
