// GENERATED from theme.json by design-system/scripts/generate.mjs. Do not edit.
// dart format off
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

abstract final class MolyTokens {
  static const fontFamily = 'Baloo 2';
  static const heading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w400,
  );
  static const button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w600,
  );
  static const metadata = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
  );
  static const signature = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
  );

  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceGutter = 20;
  static const double spaceLg = 24;
  static const double spaceXl = 32;

  static const double radiusButton = 21;
  static const double radiusPanel = 24;
  static const double minTapSize = 48;

  static const double postcardTiltDegrees = -3;
  static const postcardShadow = BoxShadow(
    offset: Offset(0, 4),
    blurRadius: 12,
    color: Color(0x22000000),
  );

  static const feedback = Duration(milliseconds: 180);
}

/// Every colour a screen may use. Screens read the active one from the context, never from here.
@immutable
class MolyPalette {
  const MolyPalette({
    required this.id,
    required this.dark,
    required this.surface,
    required this.onSurface,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.postcard,
    required this.onPostcard,
    required this.error,
    required this.widget,
    required this.onWidget,
  });

  final String id;
  final bool dark;
  final Color surface;
  final Color onSurface;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color postcard;
  final Color onPostcard;
  final Color error;
  final Color widget;
  final Color onWidget;
}

const molyPalettes = {
  'blush': MolyPalette(id: 'blush', dark: false, surface: Color(0xFFFFF1F1), onSurface: Color(0xFF542339), primary: Color(0xFFA32E50), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFF8D9DF), onSecondary: Color(0xFF542339), postcard: Color(0xFFFFFAF0), onPostcard: Color(0xFF292519), error: Color(0xFFA32E50), widget: Color(0xFFFFCBD7), onWidget: Color(0xFF542339)),
  'lavender': MolyPalette(id: 'lavender', dark: false, surface: Color(0xFFF6F1FF), onSurface: Color(0xFF35234F), primary: Color(0xFF62398A), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFE7DBFA), onSecondary: Color(0xFF35234F), postcard: Color(0xFFFFFAF0), onPostcard: Color(0xFF292519), error: Color(0xFF9B2335), widget: Color(0xFFE8CFFF), onWidget: Color(0xFF35234F)),
  'sage': MolyPalette(id: 'sage', dark: false, surface: Color(0xFFF1F8EF), onSurface: Color(0xFF1F3A2B), primary: Color(0xFF305D45), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFD8EAD6), onSecondary: Color(0xFF1F3A2B), postcard: Color(0xFFFFFAF0), onPostcard: Color(0xFF292519), error: Color(0xFF9B2335), widget: Color(0xFFC3E8C8), onWidget: Color(0xFF1F3A2B)),
  'midnight': MolyPalette(id: 'midnight', dark: true, surface: Color(0xFF201D32), onSurface: Color(0xFFF4ECFF), primary: Color(0xFFFFD2E2), onPrimary: Color(0xFF3A1B2C), secondary: Color(0xFF332D4A), onSecondary: Color(0xFFF4ECFF), postcard: Color(0xFFFFFAF0), onPostcard: Color(0xFF292519), error: Color(0xFFFFB3B8), widget: Color(0xFF29203D), onWidget: Color(0xFFF4ECFF)),
  'picnic': MolyPalette(id: 'picnic', dark: false, surface: Color(0xFFFFF3E9), onSurface: Color(0xFF4E2412), primary: Color(0xFF873E26), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFFFDCC6), onSecondary: Color(0xFF4E2412), postcard: Color(0xFFFFFAF0), onPostcard: Color(0xFF292519), error: Color(0xFF9B2335), widget: Color(0xFFFFCFB2), onWidget: Color(0xFF4E2412)),
  'cafe': MolyPalette(id: 'cafe', dark: false, surface: Color(0xFFEEF4FA), onSurface: Color(0xFF1D3244), primary: Color(0xFF304E6E), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFD5E5F1), onSecondary: Color(0xFF1D3244), postcard: Color(0xFFFFFAF0), onPostcard: Color(0xFF292519), error: Color(0xFF9B2335), widget: Color(0xFFC1E0F1), onWidget: Color(0xFF1D3244)),
  'rose': MolyPalette(id: 'rose', dark: false, surface: Color(0xFFFFF0F5), onSurface: Color(0xFF4F1830), primary: Color(0xFF86264D), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFFFD4E2), onSecondary: Color(0xFF4F1830), postcard: Color(0xFFFFFAF0), onPostcard: Color(0xFF292519), error: Color(0xFF9B2335), widget: Color(0xFFFFC3DC), onWidget: Color(0xFF4F1830)),
  'starglow': MolyPalette(id: 'starglow', dark: true, surface: Color(0xFF161C34), onSurface: Color(0xFFF3F0E6), primary: Color(0xFFFFE0A6), onPrimary: Color(0xFF33260A), secondary: Color(0xFF2C3659), onSecondary: Color(0xFFF3F0E6), postcard: Color(0xFFFFFAF0), onPostcard: Color(0xFF292519), error: Color(0xFFFFB3B8), widget: Color(0xFF1D284C), onWidget: Color(0xFFF3F0E6)),
  'cherry': MolyPalette(id: 'cherry', dark: false, surface: Color(0xFFFFF4F6), onSurface: Color(0xFF4B1F33), primary: Color(0xFF8E2F55), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFFBDCE4), onSecondary: Color(0xFF4B1F33), postcard: Color(0xFFFFFAF0), onPostcard: Color(0xFF292519), error: Color(0xFF9B2335), widget: Color(0xFFFFCEDE), onWidget: Color(0xFF4B1F33)),
  'ocean': MolyPalette(id: 'ocean', dark: false, surface: Color(0xFFEEF8F8), onSurface: Color(0xFF12363E), primary: Color(0xFF1F5560), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFCFE8EA), onSecondary: Color(0xFF12363E), postcard: Color(0xFFFFFAF0), onPostcard: Color(0xFF292519), error: Color(0xFF9B2335), widget: Color(0xFFB4E6E6), onWidget: Color(0xFF12363E)),
  'autumn': MolyPalette(id: 'autumn', dark: false, surface: Color(0xFFFFF6EA), onSurface: Color(0xFF44240F), primary: Color(0xFF7F3F16), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFF6DDBD), onSecondary: Color(0xFF44240F), postcard: Color(0xFFFFFAF0), onPostcard: Color(0xFF292519), error: Color(0xFF9B2335), widget: Color(0xFFFFD2A5), onWidget: Color(0xFF44240F)),
  'winter': MolyPalette(id: 'winter', dark: true, surface: Color(0xFF1B2436), onSurface: Color(0xFFEAF2FF), primary: Color(0xFFCFE6FF), onPrimary: Color(0xFF14233A), secondary: Color(0xFF2F3E58), onSecondary: Color(0xFFEAF2FF), postcard: Color(0xFFFFFAF0), onPostcard: Color(0xFF292519), error: Color(0xFFFFB3B8), widget: Color(0xFF1C304A), onWidget: Color(0xFFEAF2FF)),
};
