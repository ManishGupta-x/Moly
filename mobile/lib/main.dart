import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/routing/router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  EarlyLink.listen();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Baloo 2'], await rootBundle.loadString('assets/fonts/Baloo2-OFL.txt'));
  });
  runApp(const ProviderScope(child: MolyApp()));
}
