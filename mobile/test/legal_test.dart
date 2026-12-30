import 'package:flutter_test/flutter_test.dart';
import 'package:moly/core/legal.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('both texts are there, name the same age, and say when they are not finished', () async {
    for (final document in LegalText.values) {
      final text = await document.load();
      expect(text, contains('${Legal.age}'), reason: document.name);
      expect('[['.allMatches(text).length, ']]'.allMatches(text).length, reason: document.name);
      expect(LegalText.isDraft(text), text.contains('[['));
    }
    expect(DateTime.tryParse(Legal.version), isNotNull);
  });

  test('the privacy policy has every part that Article 13 of the GDPR asks for', () async {
    final text = await LegalText.privacy.load();
    for (final part in [
      'Who is responsible',
      'representative in the European Union',
      'Article 6(1)(b)',
      'Article 6(1)(f)',
      'Our interest is',
      'Who sees it',
      'outside the European Union',
      'for how long',
      'get a copy',
      'corrected',
      'erased',
      'without using it',
      'Object',
      'another service can read',
      'data protection authority',
      'We need your email address',
      'automated decisions',
    ]) {
      expect(text, contains(part));
    }
  });

  test('the terms have the part that Apple asks for', () async {
    final text = await LegalText.terms.load();
    final apple = text.split('# If you got Moly from the App Store').last;
    for (final part in [
      'not Apple',
      'can’t pass this right on',
      'maintenance and support',
      'refunds',
      'consumer protection',
      'someone’s rights',
      'embargo',
      'mobile network',
      'may enforce',
    ]) {
      expect(apple, contains(part));
    }
  });
}
