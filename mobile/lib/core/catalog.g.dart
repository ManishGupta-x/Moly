// GENERATED from contracts/catalog.json by design-system/scripts/generate.mjs. Do not edit.
// dart format off
import 'dart:ui';

/// What a plan unlocks. A higher level includes everything below it.
enum PlanLevel { free, plus, pro }

class Offer {
  const Offer(this.id, this.plan, this.level, this.period);

  final String id;
  final String plan;
  final PlanLevel level;

  /// month, year or lifetime.
  final String period;
}

/// Where things go on a widget, in pixels of a 1600 x 800 picture. Android and iPhone draw from the same numbers.
class WidgetDesign {
  const WidgetDesign(this.id, this.level, {required this.figure, required this.text, required this.smallX, this.ink, this.clip = 800, this.resting = 'neutral', this.centered = false, this.flat = false, this.front = false, this.fallback});

  final String id;
  final PlanLevel level;

  /// The free design a home screen shows instead once the plan has ended.
  final String? fallback;

  /// Centre x, feet y and size of the character.
  final (double, double, double) figure;
  final Rect text;
  final double smallX;

  /// Null when the text uses the colours of the chosen palette.
  final Color? ink;
  final double clip;

  /// The pose while nothing particular is shared.
  final String resting;
  final bool centered;
  final bool flat;
  final bool front;
}

abstract final class Catalog {
  static const themes = {'blush': PlanLevel.free, 'lavender': PlanLevel.free, 'sage': PlanLevel.free, 'midnight': PlanLevel.free, 'picnic': PlanLevel.plus, 'cafe': PlanLevel.plus, 'rose': PlanLevel.plus, 'starglow': PlanLevel.plus, 'cherry': PlanLevel.pro, 'ocean': PlanLevel.pro, 'autumn': PlanLevel.pro, 'winter': PlanLevel.pro};
  static const rooms = {'blush': PlanLevel.free, 'lavender': PlanLevel.free, 'sage': PlanLevel.free, 'midnight': PlanLevel.free, 'picnic': PlanLevel.plus, 'cafe': PlanLevel.plus, 'rose': PlanLevel.plus, 'starglow': PlanLevel.plus, 'cherry': PlanLevel.pro, 'ocean': PlanLevel.pro, 'autumn': PlanLevel.pro, 'winter': PlanLevel.pro};
  static const frames = {'paper': PlanLevel.free, 'heart': PlanLevel.free, 'picnic': PlanLevel.plus, 'cafe': PlanLevel.plus, 'rose': PlanLevel.plus, 'starglow': PlanLevel.plus, 'cherry': PlanLevel.pro, 'ocean': PlanLevel.pro, 'autumn': PlanLevel.pro, 'winter': PlanLevel.pro, 'pearl': PlanLevel.pro, 'ribbon': PlanLevel.pro};
  static const outfits = {'picnic': PlanLevel.plus, 'cafe': PlanLevel.plus, 'rose': PlanLevel.plus, 'starglow': PlanLevel.plus, 'cherry': PlanLevel.pro, 'ocean': PlanLevel.pro, 'autumn': PlanLevel.pro, 'winter': PlanLevel.pro};
  static const presets = {PlanLevel.free: 1, PlanLevel.plus: 5, PlanLevel.pro: 20};
  static const customAccent = PlanLevel.pro;
  static const schedule = PlanLevel.pro;
  static const scheduledLooks = 4;
  static const momentPalettes = {'AWAKE': 'blush', 'MISSING_YOU': 'blush', 'NEED_HUG': 'blush', 'SLEEPING': 'midnight', 'FOCUSING': 'midnight', 'BUSY': 'lavender', 'IN_MEETING': 'lavender', 'STUDYING': 'lavender', 'FREE_FOR_CALL': 'sage', 'ON_MY_WAY': 'sage', 'TRAVELLING': 'sage', 'TAKING_BREAK': 'sage', 'THINKING_OF_YOU': 'blush', 'LOVE_YOU': 'blush', 'EATING': 'sage', 'WORKING_OUT': 'sage', 'WATCHING': 'lavender', 'UNWELL': 'lavender', 'GAMING': 'lavender', 'OWN': 'blush'};
  static const offers = [
    Offer('plus_monthly', 'plus', PlanLevel.plus, 'month'),
    Offer('plus_yearly', 'plus', PlanLevel.plus, 'year'),
    Offer('pro_monthly', 'pro', PlanLevel.pro, 'month'),
    Offer('pro_yearly', 'pro', PlanLevel.pro, 'year'),
    Offer('lifetime', 'lifetime', PlanLevel.pro, 'lifetime'),
  ];
  static const widgets = [
    WidgetDesign('pink_heart', PlanLevel.free, figure: (1180, 745, 770), text: Rect.fromLTWH(100, 80, 660, 640), smallX: 780, ink: Color(0xFF4A2036), resting: 'heart_hug'),
    WidgetDesign('moonlight', PlanLevel.free, figure: (465, 715, 716), text: Rect.fromLTWH(900, 80, 600, 640), smallX: 70, ink: Color(0xFFFFFFFF), resting: 'phone', front: true),
    WidgetDesign('bloom', PlanLevel.free, figure: (800, 625, 500), text: Rect.fromLTWH(250, 620, 1100, 170), smallX: 400, ink: Color(0xFF4A2036), clip: 560, centered: true, front: true),
    WidgetDesign('postcard', PlanLevel.free, figure: (420, 650, 580), text: Rect.fromLTWH(800, 100, 690, 600), smallX: 60, ink: Color(0xFF292519)),
    WidgetDesign('simple', PlanLevel.free, figure: (1210, 742, 730), text: Rect.fromLTWH(90, 70, 780, 660), smallX: 800, flat: true),
    WidgetDesign('window_seat', PlanLevel.plus, figure: (1180, 740, 740), text: Rect.fromLTWH(150, 170, 610, 470), smallX: 780, ink: Color(0xFF292519), front: true, fallback: 'pink_heart'),
    WidgetDesign('love_letter', PlanLevel.plus, figure: (1180, 740, 680), text: Rect.fromLTWH(150, 150, 610, 500), smallX: 780, ink: Color(0xFF292519), front: true, fallback: 'postcard'),
    WidgetDesign('storybook', PlanLevel.pro, figure: (450, 690, 600), text: Rect.fromLTWH(870, 140, 570, 500), smallX: 60, ink: Color(0xFF292519), fallback: 'postcard'),
    WidgetDesign('heart_locket', PlanLevel.pro, figure: (450, 720, 680), text: Rect.fromLTWH(850, 90, 640, 620), smallX: 60, ink: Color(0xFFFFFFFF), front: true, fallback: 'moonlight'),
    WidgetDesign('night_garden', PlanLevel.pro, figure: (800, 620, 600), text: Rect.fromLTWH(250, 620, 1100, 170), smallX: 400, ink: Color(0xFFFFFFFF), centered: true, fallback: 'moonlight'),
  ];
}
