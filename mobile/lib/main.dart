import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/platform/widget_bridge.dart';
import 'core/routing/router.dart';
import 'core/state/appearance.dart';
import 'core/state/guide.dart';
import 'core/state/intro.dart';
import 'core/state/language.dart';
import 'core/storage/vault.dart';
import 'features/hearts/daily_greeting.dart';
import 'shared/components/liveliness.dart';

Future<void> main() async {
  final phone = WidgetsFlutterBinding.ensureInitialized().platformDispatcher.accessibilityFeatures;
  final moves = !phone.disableAnimations && !phone.reduceMotion;
  EarlyLink.listen();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Baloo 2'], await rootBundle.loadString('assets/fonts/Baloo2-OFL.txt'));
  });
  const vault = Vault();
  final (looks, guideDue, language, noticed) = await (
    vault.appearances,
    vault.guideDue,
    vault.language,
    const WidgetBridge().openedByNotice,
  ).wait;
  if (noticed != null) EarlyLink.expect(noticed);
  runApp(
    ProviderScope(
      overrides: [
        savedAppearancesProvider.overrideWithValue(looks ?? {}),
        guideProvider.overrideWith(() => Guide(guideDue)),
        languageProvider.overrideWith(() => LanguageChoice(language)),
        introProvider.overrideWith(() => Intro(plays: moves)),
        livelyProvider.overrideWithValue(moves),
        greetsProvider.overrideWithValue(true),
      ],
      child: const MolyApp(),
    ),
  );
}
