// Writes the words of the home-screen widgets for Android and iPhone, in every language of the app. There is one source:
// lib/core/localization/app_*.arb. Run it in mobile/ after changing words there: dart run tool/widget_words.dart
// A test fails when it was forgotten.
import 'dart:convert';
import 'dart:io';

/// Kinds and gestures in the order of the native lists.
const _kinds = [
  'awake', 'sleeping', 'busy', 'missing_you', 'free_for_call', 'in_meeting', 'studying', 'focusing', 'on_my_way', //
  'travelling',
  'taking_break',
  'need_hug',
  'thinking_of_you',
  'love_you',
  'eating',
  'working_out',
  'watching',
  'gaming',
  'unwell',
];

/// What the native side calls a text, and what it is called in the app.
const _named = {
  'widget_description': 'widgetDescription',
  'widget_open': 'widgetOpen',
  'notice_news': 'noticeNews',
  'notices': 'notices',
  'send_hug': 'sendHug',
  'hug_sent': 'hugSent',
  'send_hi': 'sendHi',
  'hi_sent': 'hiSent',
  'send_failed': 'retry',
  'say_hug': 'sayHug',
  'say_hi': 'sayHi',
  'say_kiss': 'sayKiss',
  'say_miss_you_too': 'sayMissYouToo',
  'say_free_now': 'sayFreeNow',
  'say_busy_now': 'sayBusy',
  'ago': 'agoAfter',
  'shared_at': 'sharedAt',
  'until': 'until',
  'together_today': 'togetherSinceToday',
  'together_days': 'togetherDays',
  'together_years': 'togetherYears',
  'together_years_days': 'togetherYearsDays',
  'days': 'daysShort',
  'years': 'yearsShort',
  'years_days': 'yearsDaysShort',
};

/// "Edit Widget" on an iPhone looks its words up by the English ones.
const _edit = [
  'widgetLook', 'widgetLookBody', 'widgetDesign', 'widgetColor', 'widgetName', 'widgetDays', 'widgetCalm', //
  'widgetAsChosen', 'designPinkHeart', 'designMoonlight', 'designBloom', 'designPostcard', 'designSimple',
  'designWindowSeat', 'designLoveLetter', 'designStorybook', 'designHeartLocket', 'designNightGarden',
  'widgetSignature', 'widgetMatchApp', 'widgetMatchMoment', 'themeBlush', 'themeLavender', 'themeSage',
  'themeMidnight', 'themePicnic', 'themeCafe', 'themeRose', 'themeStarglow', 'themeCherry', 'themeOcean',
  'themeAutumn', 'themeWinter', 'sendHug',
];

String _camel(String prefix, String snake) =>
    prefix + snake.split('_').map((word) => word[0].toUpperCase() + word.substring(1)).join();

/// Every file that belongs to the widgets' words, by its path in `mobile/`.
Map<String, String> widgetFiles(Directory mobile) {
  Map<String, dynamic> read(String language) =>
      jsonDecode(File('${mobile.path}/lib/core/localization/app_$language.arb').readAsStringSync())
          as Map<String, dynamic>;
  final languages = [
    for (final file in Directory('${mobile.path}/lib/core/localization').listSync())
      if (RegExp(r'app_(\w+)\.arb$').firstMatch(file.path) case final match?) match[1]!,
  ]..sort();
  final english = read('en');
  final files = <String, String>{};
  for (final language in languages) {
    final words = read(language);
    // English until somebody translates it, like in the app.
    String word(String key) => (words[key] ?? english[key]) as String;
    // Someone speaks as they would themselves where there is such a sentence, and otherwise the way the app names it.
    final texts = {
      for (final kind in [..._kinds, 'unknown', 'none']) 'status_$kind': word(_camel('status', kind)),
      for (final kind in [..._kinds, 'unknown', 'none'])
        'say_$kind': words[_camel('say', kind)] as String? ?? word(_camel('status', kind)),
      for (final MapEntry(key: name, value: key) in _named.entries) name: word(key),
    };

    final android = StringBuffer('<?xml version="1.0" encoding="utf-8"?>\n')
      ..writeln('<!-- WRITTEN by tool/widget_words.dart from lib/core/localization/app_$language.arb. Do not edit. -->')
      ..writeln('<resources>');
    if (language == 'en') android.writeln('    <string name="app_name" translatable="false">Moly</string>');
    for (final MapEntry(key: name, value: text) in {
      'widget_small': 'Moly, ${word('widgetSmall').toLowerCase()}',
      'widget_medium': 'Moly, ${word('widgetWide').toLowerCase()}',
      ...texts,
    }.entries) {
      var value = text
          .replaceAll(r'\', r'\\')
          .replaceAll('&', '&amp;')
          .replaceAll('<', '&lt;')
          .replaceAll("'", r"\'")
          .replaceAll('"', r'\"')
          .replaceAll('{time}', r'%1$s')
          .replaceAll('{years}', r'%1$d')
          .replaceAll('{days}', text.contains('{years}') ? r'%2$d' : r'%1$d');
      if (value.trim() != value) value = '"$value"'; // or the space at its edge is lost
      android.writeln('    <string name="$name">$value</string>');
    }
    android.writeln('</resources>');
    // Android still knows Indonesian by its old name.
    final folder = switch (language) {
      'en' => 'values',
      'id' => 'values-in',
      _ => 'values-$language',
    };
    files['android/app/src/main/res/$folder/strings.xml'] = '$android';

    String quoted(String text) => '"${text.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';
    final iPhone = StringBuffer(
      '/* WRITTEN by tool/widget_words.dart from lib/core/localization/app_$language.arb. Do not edit. */\n',
    );
    for (final MapEntry(key: name, value: text) in texts.entries) {
      final both = text.contains('{years}') && text.contains('{days}');
      final key = switch (name) {
        'shared_at' || 'until' => '$name %@',
        _ when both => '$name %lld %lld',
        _ when text.contains('{') => '$name %lld',
        _ => name,
      };
      final value = text
          .replaceAll('{time}', '%@')
          .replaceAll('{years}', both ? r'%1$lld' : '%lld')
          .replaceAll('{days}', both ? r'%2$lld' : '%lld');
      iPhone.writeln('${quoted(key)} = ${quoted(value)};');
    }
    for (final key in _edit) {
      iPhone.writeln('${quoted(english[key] as String)} = ${quoted(word(key))};');
    }
    files['ios/MolyWidget/${language == 'zh' ? 'zh-Hans' : language}.lproj/Localizable.strings'] = '$iPhone';
  }
  files['android/app/src/main/res/xml/locales_config.xml'] = [
    '<?xml version="1.0" encoding="utf-8"?>',
    '<!-- WRITTEN by tool/widget_words.dart. The languages Android offers for Moly in its own settings. -->',
    '<locale-config xmlns:android="http://schemas.android.com/apk/res/android">',
    for (final language in languages) '    <locale android:name="$language"/>',
    '</locale-config>\n',
  ].join('\n');
  return files;
}

void main() {
  for (final MapEntry(key: path, value: text) in widgetFiles(Directory.current).entries) {
    File(path)
      ..createSync(recursive: true)
      ..writeAsStringSync(text);
  }
}
