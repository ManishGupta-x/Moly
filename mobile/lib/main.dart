import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/routing/router.dart';
import 'core/state/appearance.dart';
import 'core/state/guide.dart';
import 'core/state/intro.dart';
import 'core/storage/vault.dart';

Future<void> main() async {
  final phone = WidgetsFlutterBinding.ensureInitialized().platformDispatcher.accessibilityFeatures;
  EarlyLink.listen();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Baloo 2'], await rootBundle.loadString('assets/fonts/Baloo2-OFL.txt'));
  });
  const vault = Vault();
  final (looks, guideDue) = await (vault.appearances, vault.guideDue).wait;
  runApp(
    ProviderScope(
      overrides: [
        savedAppearancesProvider.overrideWithValue(looks ?? {}),
        guideProvider.overrideWith(() => Guide(guideDue)),
        introProvider.overrideWith(() => Intro(plays: !phone.disableAnimations && !phone.reduceMotion)),
      ],
      child: const MolyApp(),
    ),
  );
}
