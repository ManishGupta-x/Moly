import 'package:flutter/services.dart';

/// What people agree to when they create an account. Raise [version] when the terms change in an important way.
abstract final class Legal {
  static const version = '2026-12-30';

  /// Old enough everywhere in the EU to decide alone (Article 8 of the GDPR). Also written in both texts.
  static const age = 16;
}

enum LegalText {
  terms,
  privacy;

  String get path => '/$name';

  Future<String> load() => rootBundle.loadString('assets/legal/${name}_en.txt');

  /// Whether the owner still has to fill something in. Such a text must not reach the public.
  static bool isDraft(String text) => text.contains('[[');
}
