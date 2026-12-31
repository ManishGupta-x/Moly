import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/vault.dart';

/// The language somebody chose for Moly on this phone, like `hi`. Null follows the phone.
class LanguageChoice extends Notifier<String?> {
  LanguageChoice([this.stored]);

  /// What each one calls itself, so that it can be found whatever language Moly is in.
  static const names = {'en': 'English', 'hi': 'हिन्दी'};

  /// Read once before the first frame.
  final String? stored;

  @override
  String? build() => names.containsKey(stored) ? stored : null;

  void choose(String? language) {
    state = language;
    unawaited(ref.read(vaultProvider).saveLanguage(language));
  }
}

final languageProvider = NotifierProvider<LanguageChoice, String?>(LanguageChoice.new);
