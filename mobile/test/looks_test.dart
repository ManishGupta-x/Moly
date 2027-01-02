import 'dart:math';
import 'dart:ui' show ColorSpace;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:moly/core/catalog.g.dart';
import 'package:moly/core/localization/strings.dart';
import 'package:moly/core/model/models.dart';
import 'package:moly/core/network/api_client.dart';
import 'package:moly/core/state/access.dart';
import 'package:moly/core/state/appearance.dart';
import 'package:moly/core/state/moly_controller.dart';
import 'package:moly/core/theme/app_theme.dart';
import 'package:moly/core/theme/tokens.g.dart';
import 'package:moly/core/theme/vivid.dart';
import 'package:moly/shared/components/live_time.dart';
import 'package:moly/shared/components/together.dart';

import 'fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeDateFormatting);
  final s = lookupStrings(const Locale('en'));
  final shared = DateTime.utc(2026, 12, 29, 16);
  String ago(int seconds) => agoText(s, shared, shared.add(Duration(seconds: seconds)));

  test('how long ago something was shared is rounded down, in words people use', () {
    expect([-3, 0, 4, 5, 10, 59, 60, 119, 120, 3599, 3600, 7199, 10800, 86399].map(ago), [
      'Just now', 'Just now', 'Just now', '5s ago', '10s ago', '59s ago', '1 min ago', '1 min ago', '2 mins ago', //
      '59 mins ago', '1 hr ago', '1 hr ago', '3 hrs ago', '23 hrs ago',
    ]);
    expect(agoText(s, shared, shared.add(const Duration(minutes: 2)), spoken: true), '2 minutes ago');
    final noon = DateTime(2026, 12, 29, 12);
    expect(agoText(s, noon, DateTime(2026, 12, 30, 13)), 'Yesterday');
    expect(agoText(s, noon, DateTime(2027, 1, 2, 13)), 'Dec 29');
  });

  test('time together is counted in full years and days, like on the iPhone widget', () {
    Together time(String since, String today) => Together(DateTime.parse(since), DateTime.parse('$today 12:00'));
    // The same list as in RunnerTests.swift.
    for (final (since, today, years, days, short) in [
      ('2026-12-30', '2026-12-30', 0, 0, null),
      ('2026-12-31', '2026-12-30', 0, 0, null),
      ('2026-04-06', '2026-12-30', 0, 268, '268d'),
      ('2025-12-31', '2026-12-30', 0, 364, '364d'),
      ('2025-12-30', '2026-12-30', 1, 0, '1y'),
      ('2024-12-28', '2026-12-30', 2, 2, '2y 2d'),
      ('2024-02-29', '2025-02-28', 0, 365, '365d'),
      ('2024-02-29', '2025-03-01', 1, 0, '1y'),
      ('2024-02-29', '2028-02-29', 4, 0, '4y'),
    ]) {
      final together = time(since, today);
      expect((together.years, together.days), (years, days), reason: '$since to $today');
      expect(togetherShort(s, together), short);
    }
    // Every day adds exactly one, also where clocks change and across leap days.
    for (
      var day = DateTime(2024, 2, 29), before = -1;
      day.year < 2030;
      day = DateTime(day.year, day.month, day.day + 1)
    ) {
      final now = Together(DateTime(2024, 2, 29), day);
      expect(now.days, now.days == 0 ? 0 : before + 1, reason: '$day');
      before = now.days;
    }
    // The screen only shows a heart and the short form. Whoever listens hears whole words.
    expect(togetherSpoken(s, time('2026-12-30', '2026-12-30')), 'Together since today');
    expect(togetherSpoken(s, time('2026-12-29', '2026-12-30')), 'Together for 1 day');
    expect(togetherSpoken(s, time('2024-12-28', '2026-12-30')), 'Together for 2 years, 2 days');
    expect(togetherSpoken(s, time('2024-12-30', '2026-12-30')), 'Happy anniversary. Together for 2 years');
  });

  test('a label wakes up exactly when its words change', () {
    for (final seconds in [0, 3, 5, 17, 59, 60, 95, 3599, 3600, 5000]) {
      final now = shared.add(Duration(seconds: seconds));
      final next = now.add(agoLasts(shared, now));
      expect(agoText(s, shared, next.subtract(const Duration(milliseconds: 1))), agoText(s, shared, now));
      expect(agoText(s, shared, next), isNot(agoText(s, shared, now)));
    }
  });

  test('time left never goes below zero and does not restart', () {
    final end = shared.add(const Duration(minutes: 30));
    String left(int minutes, int seconds) => leftText(s, end, shared.add(Duration(minutes: minutes, seconds: seconds)));
    expect(
      [left(0, 0), left(2, 0), left(5, 42), left(29, 59), left(30, 0), left(45, 0)],
      ['30:00', '28:00', '24:18', '0:01', '0:00', '0:00'],
    );
    expect(leftText(s, shared.add(const Duration(hours: 2, minutes: 5)), shared), '2 hours 5 min');
  });

  test('looks survive being stored, and anything unknown falls back to what everyone has', () {
    const appearance = Appearance(
      style: Style(light: 'sage', dark: 'starglow', mode: BrightnessMode.system, room: 'midnight', frame: 'heart'),
      favorites: [StatusKind.inMeeting, StatusKind.needHug, StatusKind.busy, StatusKind.awake],
      minutes: {StatusKind.inMeeting: 45},
      reply: GestureKind.kiss,
      presets: [Preset('Cozy', Style(dark: 'midnight', mode: BrightnessMode.dark))],
      schedule: {1200: 'Cozy'},
    );
    expect('${Appearance.fromJson(appearance.toJson()).toJson()}', '${appearance.toJson()}');
    final odd = Appearance.fromJson({
      'style': {'light': 'neon', 'frame': 'gold', 'room': 'moon'},
      'favorites': ['DANCING', 'AWAKE'],
    });
    expect(odd.style, const Style());
    expect(odd.favorites, Appearance.standardFavorites);
    // From when there were three.
    List<Moment> older(List<String> three) => Appearance.fromJson({'favorites': three}).favorites;
    expect(older(['MISSING_YOU', 'AWAKE', 'IN_MEETING']), Appearance.standardFavorites, reason: 'never changed');
    expect(older(['BUSY', 'AWAKE', 'MISSING_YOU']), [
      StatusKind.busy,
      StatusKind.awake,
      StatusKind.missingYou,
      StatusKind.needHug,
    ]);
  });

  test('any number of shortcuts is kept, as long as Home has places for them', () {
    List<Moment> kept(List<Moment> kinds) => Appearance.fromJson(Appearance(favorites: kinds).toJson()).favorites;
    for (final kinds in [
      [StatusKind.inMeeting],
      [StatusKind.busy, StatusKind.awake, StatusKind.missingYou],
      StatusKind.values.take(Appearance.mostFavorites).toList(),
    ]) {
      expect(kept(kinds), kinds);
    }
    expect(kept(StatusKind.values), hasLength(Appearance.mostFavorites));
    expect(kept([]), Appearance.standardFavorites);
    expect(kept([StatusKind.busy, StatusKind.busy]), [StatusKind.busy]);
  });

  test('a moment of one’s own is remembered by its name and sign, and nothing else gets through', () {
    const own = OwnMoment('Tea  with Ma', '🫖');
    expect(Moment.byId(own.id), own, reason: 'also with two spaces');
    expect(Moment.byId('AWAKE'), StatusKind.awake);
    for (final sign in ['eating', '🍳', '❤️', '🇮🇳', '👩‍❤️‍👨', '👩🏽‍🍳', '✨']) {
      expect(OwnMoment.from('Cooking', sign)?.sign, sign);
    }
    for (final sign in [null, '', 'A', '../eating', 'a word', '7', '#', '🍳 hi', 5]) {
      expect(OwnMoment.from('Cooking', sign), isNull, reason: '$sign');
    }
    for (final title in [null, '', '  ', 5]) {
      expect(OwnMoment.from(title, '🍳'), isNull, reason: '$title');
    }
    for (final id in [null, '', 'OWN', 'OWN 🍳', 'OWN 🍳 ', 'DANCING']) {
      expect(Moment.byId(id), isNull, reason: '$id');
    }
    // It sits like the one whose drawing it borrows. Nobody can tell that from an emoji.
    Status shared(OwnMoment own) => Status.fromJson(sharedJson(own));
    expect(shared(own).kind, own);
    expect(Pose.of(shared(const OwnMoment('Dinner', 'eating'))), Pose.eating);
    expect(Pose.of(shared(own)), Pose.neutral);
    expect(Pose.of(shared(const OwnMoment('Later', 'newdrawing'))), Pose.neutral);
  });

  test('choosing a theme always shows it', () {
    const style = Style();
    expect(style.withTheme('midnight', Brightness.light).theme(Brightness.light), 'midnight');
    const auto = Style(mode: BrightnessMode.system);
    expect(auto.withTheme('sage', Brightness.light).mode, BrightnessMode.system);
    expect(auto.withTheme('sage', Brightness.dark).theme(Brightness.dark), 'sage');
  });

  test('a theme that was only tried on the way doesn’t count any more', () {
    const day = Brightness.light;
    Style tap(Style style, String theme) => style.withTheme(theme, day).settled(const Style(), PlanLevel.fond, day);
    final winter = tap(const Style(), 'winter');
    expect((winter.theme(day), winter.needs()), ('winter', PlanLevel.devoted), reason: 'it can be looked at');
    // From a dark one of a plan to the light one that was there before, and the other way round.
    expect(tap(winter, 'blush'), const Style());
    final cherry = tap(const Style(), 'cherry');
    expect(cherry.needs(), PlanLevel.devoted);
    expect(tap(cherry, 'midnight').needs(), PlanLevel.fond);
    // Also with the switch for light and dark.
    final dark = cherry.copyWith(mode: BrightnessMode.dark).settled(const Style(), PlanLevel.fond, day);
    expect(dark.needs(), PlanLevel.fond);
    // With the plan both are kept.
    final both = cherry.withTheme('winter', day).settled(const Style(), PlanLevel.devoted, day);
    expect((both.light, both.dark), ('cherry', 'winter'));
  });

  test('when a plan ends the look becomes free without forgetting the choice', () {
    const style = Style(light: 'winter', room: 'ocean', frame: 'pearl', accent: Color(0xFF123456));
    expect(style.needs(), PlanLevel.devoted);
    expect(style.needs(style), PlanLevel.fond, reason: 'what somebody already has may stay');
    expect(style.within(PlanLevel.fond), const Style());
    expect(style.within(PlanLevel.devoted), style);
  });

  test('the timetable shows the look that was due last, also since yesterday', () {
    const day = Style(light: 'ocean'), night = Style(dark: 'winter');
    const appearance = Appearance(
      presets: [Preset('Day', day), Preset('Night', night)],
      schedule: {8 * 60: 'Day', 20 * 60: 'Night'},
    );
    Style at(int hour, [PlanLevel level = PlanLevel.devoted]) =>
        appearance.styleAt(DateTime(2026, 12, 29, hour), level);
    expect([at(7), at(8), at(19), at(20)], [night, day, day, night]);
    expect(at(8, PlanLevel.smitten), const Style(), reason: 'a timetable belongs to Pro');
  });

  test('buttons, hearts and grounds use the full range of an iPhone', () {
    // How far a colour is from grey, in numbers of the ordinary range. Above 1 no ordinary colour gets there.
    double strength(Color color) {
      final c = color.withValues(colorSpace: ColorSpace.extendedSRGB);
      return max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
    }

    final blush = molyTheme(molyPalettes['blush']!).extension<MolyStyle>()!;
    for (final color in [blush.button.$1, blush.button.$2, blush.fill, blush.heart]) {
      expect(strength(color), greaterThan(1));
    }
    expect(strength(blush.glow), greaterThan(strength(const Color(0xFFFFBFD0))), reason: 'the ground until 1.0.6');
    for (final palette in molyPalettes.values.where((p) => !p.dark)) {
      final theme = molyTheme(palette);
      expect(theme.extension<MolyStyle>()!.glow.colorSpace, ColorSpace.displayP3, reason: palette.id);
      // Flutter's own parts mix these with each other, which it only does within one range.
      for (final color in [theme.colorScheme.surface, theme.colorScheme.secondary, theme.colorScheme.primary]) {
        expect(color.colorSpace, ColorSpace.sRGB, reason: palette.id);
      }
    }
  });

  testWidgets('a heart is painted, because a written sign would lose the full range', (tester) async {
    const pink = Vivid(0xFFFF0054);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: VividIcon(IconData(0x2665), color: pink),
      ),
    );
    expect(
      tester.widget<RichText>(find.byType(RichText)).text.style!.foreground!.color.colorSpace,
      ColorSpace.displayP3,
    );
  });

  test('every theme stays readable, and an own accent that is not is left out', () {
    for (final palette in molyPalettes.values) {
      expect(contrast(palette.onSurface, palette.surface), greaterThan(4.5), reason: palette.id);
      expect(contrast(palette.onSurface, molyGlow(palette)), greaterThan(4.5), reason: palette.id);
      expect(contrast(molyPrimary(palette), molyGlow(palette)), greaterThan(4.5), reason: palette.id);
      final theme = molyTheme(palette);
      final colors = theme.colorScheme;
      final moly = theme.extension<MolyStyle>()!;
      expect(contrast(colors.primary, moly.glow), greaterThan(4.5), reason: palette.id);
      expect(contrast(colors.error, moly.glow), greaterThan(4.5), reason: palette.id);
      expect(contrast(colors.primary, palette.surface), greaterThan(4.5), reason: palette.id);
      expect(contrast(colors.onPrimary, moly.fill), greaterThan(4.5), reason: palette.id);
      // The words of a main button are large and bold, for which 3 is enough.
      expect(contrast(colors.onPrimary, moly.button.$1), greaterThan(3), reason: palette.id);
      expect(contrast(colors.onPrimary, moly.button.$2), greaterThan(3), reason: palette.id);
      expect(contrast(colors.onSecondary, colors.secondary), greaterThan(4.5), reason: palette.id);
      expect(contrast(colors.primary, colors.secondary), greaterThan(4.5), reason: palette.id);
      expect(contrast(palette.onPrimary, palette.primary), greaterThan(4.5), reason: palette.id);
      expect(contrast(palette.onSecondary, palette.secondary), greaterThan(4.5), reason: palette.id);
      expect(contrast(palette.onPostcard, palette.postcard), greaterThan(4.5), reason: palette.id);
      expect(contrast(palette.onWidget, palette.widget), greaterThan(4.5), reason: palette.id);
    }
    final blush = molyPalettes['blush']!;
    expect(molyTheme(blush, accent: const Color(0xFFFFEE88)).colorScheme.primary, molyPrimary(blush));
    expect(molyTheme(blush, accent: const Color(0xFF1B4D8F)).colorScheme.primary, const Color(0xFF1B4D8F));
    expect(buttonFont().fontSize, greaterThan(18.66), reason: 'large enough for a rosy button');
    expect(buttonFont().fontWeight, FontWeight.w700);
  });

  test('the catalog holds what the plans promise', () {
    int count(Iterable<PlanLevel> needs, PlanLevel level) => needs.where((n) => n.index <= level.index).length;
    List<int> each(Iterable<PlanLevel> needs) => [for (final level in PlanLevel.values) count(needs, level)];
    expect(each(Catalog.widgets.map((w) => w.level)), [5, 7, 10]);
    expect(each(Catalog.themes.values), [4, 8, 12]);
    expect(each(Catalog.rooms.values), [4, 8, 12]);
    expect(each(Catalog.frames.values), [2, 6, 12]);
    expect(each(Catalog.outfits.values), [0, 4, 8]);
    expect(Catalog.presets.values, [1, 5, 20]);
    for (final design in Catalog.widgets.where((w) => w.level != PlanLevel.fond)) {
      expect(Catalog.widgets.firstWhere((w) => w.id == design.fallback).level, PlanLevel.fond);
    }
  });

  group('plans', () {
    late FakeServer server;
    setUp(() {
      server = FakeServer();
      server.routes['GET /pair'] = (_) => (200, pairJson());
    });
    Json plan(String level, {Duration? left, String source = 'OWN'}) => {
      'level': level,
      'plan': level,
      'source': source,
      'state': 'ACTIVE',
      'billing': 'OFF',
      'expiresAt': left == null ? null : DateTime.now().toUtc().add(left).toIso8601String(),
    };

    test('a server without plans has the free one', () async {
      server.routes['GET /plan'] = (_) => (404, {'code': 'NOT_FOUND'});
      final (phone1, _) = await phone(server);
      phone1.listen(accessProvider, (_, _) {});
      await settle();
      expect(phone1.read(accessProvider).level, PlanLevel.fond);
      expect(phone1.read(accessProvider).canBuy, isFalse);
    });

    test('a paid look stays offline until the paid time is over', () async {
      server.routes['GET /plan'] = (_) => (200, plan('devoted', left: const Duration(milliseconds: 500)));
      final (phone1, _) = await phone(server);
      phone1.listen(accessProvider, (_, _) {});
      await settle();
      expect(phone1.read(accessProvider).level, PlanLevel.devoted);
      server.routes['GET /plan'] = (_) => null;
      await phone1.read(accessProvider.notifier).refresh();
      expect(phone1.read(accessProvider).level, PlanLevel.devoted);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      phone1.invalidate(accessProvider);
      expect(phone1.read(accessProvider).level, PlanLevel.fond);
    });

    test('a plan that the partner buys arrives with the next news, and trouble does not take it away', () async {
      server.routes['GET /plan'] = (_) => (404, {'code': 'NOT_FOUND'});
      final (phone1, _) = await phone(server);
      phone1.listen(accessProvider, (_, _) {});
      await settle();
      expect(phone1.read(accessProvider).level, PlanLevel.fond);

      server.routes['GET /plan'] = (_) => (200, plan('smitten', source: 'PARTNER'));
      server.routes['GET /pair'] = (_) => (200, pairJson(revision: 9));
      await phone1.read(molyProvider.notifier).refresh();
      await settle();
      expect(phone1.read(accessProvider).level, PlanLevel.smitten);

      server.routes['GET /plan'] = (_) => (500, {'code': 'INTERNAL_ERROR'});
      await phone1.read(accessProvider.notifier).refresh();
      expect(phone1.read(accessProvider).level, PlanLevel.smitten, reason: 'or it would be sold again');
      await expectLater(phone1.read(accessProvider.notifier).check(), throwsA(isA<ApiFailure>()));
    });

    test('logging out ends the benefit on this phone', () async {
      server.routes['GET /plan'] = (_) => (200, plan('smitten', source: 'PARTNER'));
      final (phone1, _) = await phone(server);
      phone1.listen(accessProvider, (_, _) {});
      await settle();
      expect(phone1.read(accessProvider).level, PlanLevel.smitten);
      await phone1.read(molyProvider.notifier).logOut();
      await settle();
      expect(phone1.read(accessProvider).level, PlanLevel.fond);
      await phone1.read(molyProvider.notifier).enterPreview();
      expect(phone1.read(accessProvider).level, PlanLevel.fond);
    });
  });

  test('each person on a phone has their own look, and a preview look is offered once', () async {
    final server = FakeServer();
    final (phone1, widget) = await phone(server, signedIn: false);
    phone1.listen(appearanceProvider, (_, _) {});
    phone1.listen(widgetDisplayProvider, (_, _) {});
    final moly = phone1.read(molyProvider.notifier);
    await moly.enterPreview();
    final looks = phone1.read(appearanceProvider.notifier);
    await looks.save(const Appearance(style: Style(light: 'sage')));

    server.routes['POST /auth/verify'] = (_) => (200, {'accessToken': 'a', 'refreshToken': 'r'});
    server.routes['GET /me'] = (_) => (200, {...profileJson, 'id': 'robin'});
    server.routes['GET /pair'] = (_) => (200, pairJson());
    await moly.verify('robin@example.com', '123456');
    await settle();
    expect(phone1.read(appearanceProvider).style.light, 'blush');
    expect(looks.guestLookWaits, isTrue);
    await looks.keepGuestLook(true);
    expect(looks.guestLookWaits, isFalse);
    expect(phone1.read(appearanceProvider).style.light, 'sage');
    await settle();
    final (name, display) = widget.changes.last;
    expect(name, 'display');
    expect((display! as Json)['light'], 'sage');

    await looks.save(const Appearance(style: Style(light: 'lavender')));
    await moly.logOut();
    await moly.enterPreview();
    expect(phone1.read(appearanceProvider).style.light, 'sage', reason: 'the preview keeps its own');
    server.routes['GET /me'] = (_) => (200, {...profileJson, 'id': 'kim'});
    await moly.verify('kim@example.com', '123456');
    await settle();
    expect(phone1.read(appearanceProvider).style.light, 'blush', reason: 'not the look of the person before');
  });
}
