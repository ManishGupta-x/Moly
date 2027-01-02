// GENERATED from theme.json by design-system/scripts/generate.mjs. Do not edit.
// dart format off
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'vivid.dart';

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
  'blush': MolyPalette(id: 'blush', dark: false, surface: Color(0xFFFFEBED), onSurface: Color(0xFF4F102D), primary: Color(0xFFAF003C), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFFFCBD7), onSecondary: Color(0xFF4F102D), postcard: Color(0xFFFFF9E9), onPostcard: Color(0xFF201C11), error: Color(0xFFAF003C), widget: Vivid(0xFFFFBACE), onWidget: Color(0xFF4F102D)),
  'lavender': MolyPalette(id: 'lavender', dark: false, surface: Color(0xFFF7ECFF), onSurface: Color(0xFF2D1642), primary: Color(0xFF5C1F81), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFE8CFFF), onSecondary: Color(0xFF2D1642), postcard: Color(0xFFFFF9E9), onPostcard: Color(0xFF201C11), error: Color(0xFFA60021), widget: Vivid(0xFFE8C0FF), onWidget: Color(0xFF2D1642)),
  'sage': MolyPalette(id: 'sage', dark: false, surface: Color(0xFFE9F7E9), onSurface: Color(0xFF042F1E), primary: Color(0xFF004E32), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFC4E8C9), onSecondary: Color(0xFF042F1E), postcard: Color(0xFFFFF9E9), onPostcard: Color(0xFF201C11), error: Color(0xFFA60021), widget: Vivid(0xFFAEE6BA), onWidget: Color(0xFF042F1E)),
  'midnight': MolyPalette(id: 'midnight', dark: true, surface: Color(0xFF1A1528), onSurface: Color(0xFFF6E5FF), primary: Color(0xFFFFC0DD), onPrimary: Color(0xFF331023), secondary: Color(0xFF28203D), onSecondary: Color(0xFFF6E5FF), postcard: Color(0xFFFFF9E9), onPostcard: Color(0xFF201C11), error: Color(0xFFFF96A7), widget: Vivid(0xFF1F1730), onWidget: Color(0xFFF6E5FF)),
  'picnic': MolyPalette(id: 'picnic', dark: false, surface: Color(0xFFFFEEE0), onSurface: Color(0xFF481407), primary: Color(0xFF891F0C), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFFFD0B2), onSecondary: Color(0xFF481407), postcard: Color(0xFFFFF9E9), onPostcard: Color(0xFF201C11), error: Color(0xFFA60021), widget: Vivid(0xFFFFC29E), onWidget: Color(0xFF481407)),
  'cafe': MolyPalette(id: 'cafe', dark: false, surface: Color(0xFFE6F1FA), onSurface: Color(0xFF0A2737), primary: Color(0xFF0E3E60), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFC1E0F1), onSecondary: Color(0xFF0A2737), postcard: Color(0xFFFFF9E9), onPostcard: Color(0xFF201C11), error: Color(0xFFA60021), widget: Vivid(0xFFACDAF0), onWidget: Color(0xFF0A2737)),
  'rose': MolyPalette(id: 'rose', dark: false, surface: Color(0xFFFFEAF3), onSurface: Color(0xFF4B0325), primary: Color(0xFF8A003D), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFFFC2DD), onSecondary: Color(0xFF4B0325), postcard: Color(0xFFFFF9E9), onPostcard: Color(0xFF201C11), error: Color(0xFFA60021), widget: Vivid(0xFFFFAED6), onWidget: Color(0xFF4B0325)),
  'starglow': MolyPalette(id: 'starglow', dark: true, surface: Color(0xFF10152A), onSurface: Color(0xFFF2ECDE), primary: Color(0xFFFFD681), onPrimary: Color(0xFF2A1B02), secondary: Color(0xFF1D284B), onSecondary: Color(0xFFF2ECDE), postcard: Color(0xFFFFF9E9), onPostcard: Color(0xFF201C11), error: Color(0xFFFF96A7), widget: Vivid(0xFF141D3D), onWidget: Color(0xFFF2ECDE)),
  'cherry': MolyPalette(id: 'cherry', dark: false, surface: Color(0xFFFFEFF4), onSurface: Color(0xFF450F28), primary: Color(0xFF940044), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFFFCFDE), onSecondary: Color(0xFF450F28), postcard: Color(0xFFFFF9E9), onPostcard: Color(0xFF201C11), error: Color(0xFFA60021), widget: Vivid(0xFFFFBFD7), onWidget: Color(0xFF450F28)),
  'ocean': MolyPalette(id: 'ocean', dark: false, surface: Color(0xFFE3F8F6), onSurface: Color(0xFF002B31), primary: Color(0xFF004650), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFB4E5E7), onSecondary: Color(0xFF002B31), postcard: Color(0xFFFFF9E9), onPostcard: Color(0xFF201C11), error: Color(0xFFA60021), widget: Vivid(0xFF98E2E2), onWidget: Color(0xFF002B31)),
  'autumn': MolyPalette(id: 'autumn', dark: false, surface: Color(0xFFFFF3E1), onSurface: Color(0xFF3D1706), primary: Color(0xFF7E2400), onPrimary: Color(0xFFFFFFFF), secondary: Color(0xFFFFD2A5), onSecondary: Color(0xFF3D1706), postcard: Color(0xFFFFF9E9), onPostcard: Color(0xFF201C11), error: Color(0xFFA60021), widget: Vivid(0xFFFFC58D), onWidget: Color(0xFF3D1706)),
  'winter': MolyPalette(id: 'winter', dark: true, surface: Color(0xFF111B2B), onSurface: Color(0xFFE0F0FF), primary: Color(0xFFB5E1FF), onPrimary: Color(0xFF091A2F), secondary: Color(0xFF1C304A), onSecondary: Color(0xFFE0F0FF), postcard: Color(0xFFFFF9E9), onPostcard: Color(0xFF201C11), error: Color(0xFFFF96A7), widget: Vivid(0xFF12243B), onWidget: Color(0xFFE0F0FF)),
};
