import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../catalog.g.dart';
import '../model/models.dart';
import '../platform/widget_bridge.dart';
import '../storage/vault.dart';
import '../theme/tokens.g.dart';
import 'access.dart';
import 'language.dart';
import 'moly_controller.dart';

enum BrightnessMode { system, light, dark }

/// One combination of colours, room and postcard. Presets and the timetable store several of these.
@immutable
class Style {
  const Style({
    this.light = 'blush',
    this.dark = 'midnight',
    this.mode = BrightnessMode.light,
    this.room,
    this.followDay = false,
    this.frame = 'paper',
    this.accent,
  });

  Style.fromJson(Json json)
    : light = _known(json['light'], Catalog.themes, 'blush'),
      dark = _known(json['dark'], Catalog.themes, 'midnight'),
      mode = BrightnessMode.values.asNameMap()[json['mode']] ?? BrightnessMode.light,
      room = Catalog.rooms.containsKey(json['room']) ? json['room'] as String : null,
      followDay = json['followDay'] == true,
      frame = _known(json['frame'], Catalog.frames, 'paper'),
      accent = json['accent'] is int ? Color(json['accent'] as int) : null;

  /// Anything this version doesn't know falls back to what everyone has.
  static String _known(Object? id, Map<String, PlanLevel> list, String fallback) =>
      list.containsKey(id) ? id! as String : fallback;

  final String light;
  final String dark;
  final BrightnessMode mode;

  /// Null for the room that belongs to the theme.
  final String? room;

  /// The moonlit room in the evening, by this phone's clock.
  final bool followDay;
  final String frame;

  /// An own accent colour. It is only used where it stays readable.
  final Color? accent;

  Json toJson() => {
    'light': light,
    'dark': dark,
    'mode': mode.name,
    'room': room,
    'followDay': followDay,
    'frame': frame,
    'accent': accent?.toARGB32(),
  };

  Style copyWith({
    String? light,
    String? dark,
    BrightnessMode? mode,
    String? Function()? room,
    bool? followDay,
    String? frame,
    Color? Function()? accent,
  }) => Style(
    light: light ?? this.light,
    dark: dark ?? this.dark,
    mode: mode ?? this.mode,
    room: room == null ? this.room : room(),
    followDay: followDay ?? this.followDay,
    frame: frame ?? this.frame,
    accent: accent == null ? this.accent : accent(),
  );

  /// Choosing a theme always shows it, also when the phone's own brightness would hide it.
  Style withTheme(String id, Brightness now) {
    final brightness = molyPalettes[id]!.dark ? Brightness.dark : Brightness.light;
    final visible = brightness == resolve(now);
    return copyWith(
      light: brightness == Brightness.light ? id : null,
      dark: brightness == Brightness.dark ? id : null,
      mode: visible ? null : BrightnessMode.values.byName(brightness.name),
    );
  }

  Brightness resolve(Brightness phone) => switch (mode) {
    BrightnessMode.system => phone,
    BrightnessMode.light => Brightness.light,
    BrightnessMode.dark => Brightness.dark,
  };

  String theme(Brightness phone) => resolve(phone) == Brightness.dark ? dark : light;

  String roomAt(Brightness phone, DateTime time) =>
      followDay && (time.hour < 6 || time.hour >= 19) ? 'midnight' : room ?? theme(phone);

  /// The lowest plan that includes everything that differs from [saved]. What somebody already has may stay as it is.
  PlanLevel needs([Style saved = const Style()]) => [
    PlanLevel.fond,
    if (light != saved.light) Catalog.themes[light]!,
    if (dark != saved.dark) Catalog.themes[dark]!,
    if (room != saved.room) Catalog.rooms[room] ?? PlanLevel.fond,
    if (frame != saved.frame) Catalog.frames[frame]!,
    if (accent != saved.accent && accent != null) Catalog.customAccent,
  ].reduce((a, b) => a.index > b.index ? a : b);

  /// There is one theme for the light and one for the dark. The one that nobody sees right now goes back to what [saved]
  /// has, when it belongs to a bigger plan than [level]: it was only looked at on the way, and a free look would still ask
  /// for that plan.
  Style settled(Style saved, PlanLevel level, Brightness phone) {
    bool locked(String theme) => Catalog.themes[theme]!.index > level.index;
    final night = resolve(phone) == Brightness.dark;
    return copyWith(
      light: night && locked(light) ? saved.light : null,
      dark: !night && locked(dark) ? saved.dark : null,
    );
  }

  /// What is shown on [level]. The choice itself is kept, so it comes back together with the plan.
  Style within(PlanLevel level) {
    bool open(PlanLevel? needed) => needed == null || needed.index <= level.index;
    return Style(
      light: open(Catalog.themes[light]) ? light : 'blush',
      dark: open(Catalog.themes[dark]) ? dark : 'midnight',
      mode: mode,
      room: open(Catalog.rooms[room]) ? room : null,
      followDay: followDay,
      frame: open(Catalog.frames[frame]) ? frame : 'paper',
      accent: open(Catalog.customAccent) ? accent : null,
    );
  }

  @override
  bool operator ==(Object other) => other is Style && mapEquals(other.toJson(), toJson());

  @override
  int get hashCode => Object.hashAll(toJson().values);
}

@immutable
class Preset {
  const Preset(this.name, this.style);

  Preset.fromJson(Json json) : name = json['name'] as String, style = Style.fromJson(json['style'] as Json);

  final String name;
  final Style style;

  Json toJson() => {'name': name, 'style': style.toJson()};
}

/// Everything someone made their own on this phone. Partners never see or change it.
@immutable
class Appearance {
  const Appearance({
    this.style = const Style(),
    this.favorites = standardFavorites,
    this.minutes = const {},
    this.own = const [],
    this.reply,
    this.presets = const [],
    this.schedule = const {},
    this.streak = true,
    this.sounds = true,
  });

  Appearance.fromJson(Json json)
    : style = Style.fromJson(json['style'] as Json? ?? const {}),
      own = _own(json['own']),
      favorites = _favorites(json['favorites'], json['version'] as int? ?? 1, _own(json['own'])),
      minutes = {
        for (final MapEntry(:key, :value) in (json['minutes'] as Json? ?? const {}).entries)
          if (Moment.byId(key) case final kind? when value is int) kind: value.clamp(5, 1440),
      },
      streak = json['streak'] as bool? ?? true,
      sounds = json['sounds'] as bool? ?? true,
      reply = GestureKind.values.where((k) => k.wire == json['reply']).firstOrNull,
      presets = [for (final preset in json['presets'] as List<dynamic>? ?? const []) Preset.fromJson(preset as Json)],
      schedule = {
        for (final MapEntry(:key, :value) in (json['schedule'] as Json? ?? const {}).entries)
          ?int.tryParse(key): value as String,
      };

  static List<OwnMoment> _own(Object? ids) => {if (ids is List) ...ids.map(OwnMoment.byId).nonNulls}.toList();

  static List<Moment> _favorites(Object? ids, int version, List<OwnMoment> own) {
    final kinds = {
      if (ids is List) ...ids.map(Moment.byId).nonNulls.where((kind) => kind is! OwnMoment || own.contains(kind)),
    }.toList();
    if (version > 1) return kinds.isEmpty ? standardFavorites : kinds.take(mostFavorites).toList();
    // Their number used to be fixed: first three, then four. Those who chose their own three keep them, and get a fourth.
    if (kinds.length == 3 && !listEquals(kinds, _formerStandard)) {
      kinds.add(standardFavorites.firstWhere((kind) => !kinds.contains(kind)));
    }
    return kinds.length == 4 ? kinds : standardFavorites;
  }

  static const _formerStandard = [StatusKind.missingYou, StatusKind.awake, StatusKind.inMeeting];
  static const standardFavorites = <Moment>[
    StatusKind.missingYou,
    StatusKind.needHug,
    StatusKind.freeForCall,
    StatusKind.sleeping,
  ];

  /// As many as Home has places for.
  static const mostFavorites = 8;

  /// More would be hard to find one's way in.
  static const mostOwn = 20;

  final Style style;

  /// The moments that come first on Home, in order. Others fill the places that are left.
  final List<Moment> favorites;

  /// Own usual lengths, in minutes.
  final Map<Moment, int> minutes;

  /// The moments this person named themself, in the order they were made.
  final List<OwnMoment> own;

  /// Offered first on the partner's postcard.
  final GestureKind? reply;
  final List<Preset> presets;

  /// Minute of the day → name of the preset that starts then.
  final Map<int, String> schedule;

  /// Whether the daily streak shows on Home, and asks to be collected. Nobody has to look at one.
  final bool streak;

  /// Whether collecting Hearts can be heard.
  final bool sounds;

  Duration usual(Moment kind) => minutes[kind] == null ? kind.usual : Duration(minutes: minutes[kind]!);

  Json toJson() => {
    'version': 2,
    'style': style.toJson(),
    'favorites': [for (final kind in favorites) kind.id],
    'minutes': {for (final MapEntry(:key, :value) in minutes.entries) key.id: value},
    'own': [for (final kind in own) kind.id],
    'reply': reply?.wire,
    'presets': [for (final preset in presets) preset.toJson()],
    'schedule': {for (final MapEntry(:key, :value) in schedule.entries) '$key': value},
    if (!streak) 'streak': false,
    if (!sounds) 'sounds': false,
  };

  Appearance copyWith({
    Style? style,
    List<Moment>? favorites,
    Map<Moment, int>? minutes,
    List<OwnMoment>? own,
    GestureKind? Function()? reply,
    List<Preset>? presets,
    Map<int, String>? schedule,
    bool? streak,
    bool? sounds,
  }) => Appearance(
    style: style ?? this.style,
    favorites: favorites ?? this.favorites,
    minutes: minutes ?? this.minutes,
    own: own ?? this.own,
    reply: reply == null ? this.reply : reply(),
    presets: presets ?? this.presets,
    schedule: schedule ?? this.schedule,
    streak: streak ?? this.streak,
    sounds: sounds ?? this.sounds,
  );

  /// The look for [time]: the last one that was due, also since yesterday, or the chosen one without a timetable.
  Style styleAt(DateTime time, PlanLevel level) {
    if (schedule.isEmpty || level.index < Catalog.schedule.index) return style.within(level);
    final minute = time.hour * 60 + time.minute;
    final starts = schedule.keys.toList()..sort();
    final name = schedule[starts.lastWhere((start) => start <= minute, orElse: () => starts.last)];
    return (presets.where((p) => p.name == name).firstOrNull?.style ?? style).within(level);
  }
}

/// Read once before the first frame, so that nobody sees the wrong colours flash by.
final savedAppearancesProvider = Provider<Json>((ref) => {});

/// The look of whoever uses the app right now: a guest, or one of the accounts that signed in on this phone.
class AppearanceController extends Notifier<Appearance> {
  Json get _all => ref.read(savedAppearancesProvider);
  late String _key;

  @override
  Appearance build() {
    final (phase, id) = ref.watch(molyProvider.select((s) => (s.phase, s.profile?.id)));
    // Between two people nothing changes colour.
    if (const {Phase.loading, Phase.signedOut, Phase.needsCharacter}.contains(phase)) {
      return _read(_all['last'] as String? ?? '');
    }
    _key = phase == Phase.guest ? 'guest' : id ?? 'account';
    // A server that sends ids now takes over what was kept without one.
    if (id != null && !_all.containsKey(_key) && _all.containsKey('account')) _all[_key] = _all.remove('account');
    if (_all['last'] != _key) {
      _all['last'] = _key;
      unawaited(ref.read(vaultProvider).saveAppearances(_all));
    }
    return _read(_key);
  }

  Appearance _read(String key) =>
      _all[key] == null ? const Appearance() : Appearance.fromJson((_all[key] as Map<dynamic, dynamic>).cast());

  Future<void> save(Appearance appearance) async {
    _all[_key] = appearance.toJson();
    state = _read(_key);
    await ref.read(vaultProvider).saveAppearances(_all);
  }

  /// Remembers a moment that this person named themself. One that was changed keeps its place, on Home too.
  Future<void> keepOwn(OwnMoment own, {OwnMoment? before}) {
    T now<T>(T kind) => kind == before ? own as T : kind;
    return save(
      state.copyWith(
        own: {...state.own.map(now), own}.toList(),
        favorites: {...state.favorites.map(now)}.toList(),
        minutes: {for (final MapEntry(:key, :value) in state.minutes.entries) now(key): value},
      ),
    );
  }

  Future<void> dropOwn(OwnMoment own) => save(
    state.copyWith(
      own: [...state.own]..remove(own),
      favorites: [...state.favorites]..remove(own),
      minutes: {...state.minutes}..remove(own),
    ),
  );

  /// Someone who just signed in may keep what they tried out before. Only offered to accounts without a look.
  bool get guestLookWaits =>
      _key != 'guest' && !_all.containsKey(_key) && _all['guest'] != null && _read('guest').style != const Style();

  Future<void> keepGuestLook(bool keep) => save(keep ? _read('guest') : const Appearance());

  Future<void> forgetGuest() => save(const Appearance());
}

final appearanceProvider = NotifierProvider<AppearanceController, Appearance>(AppearanceController.new);

/// The moments that this person named themself. Empty while the server doesn't take them.
final ownMomentsProvider = Provider<List<OwnMoment>>(
  (ref) => ref.watch(molyProvider.select((moly) => moly.pair?.takesOwn ?? false))
      ? ref.watch(appearanceProvider.select((appearance) => appearance.own))
      : const [],
);

/// Rises when the app comes back or a timetable moves on. Watching it is what keeps [styleProvider] current.
final clockTickProvider = NotifierProvider<ClockTick, int>(ClockTick.new);

class ClockTick extends Notifier<int> {
  Timer? _timer;

  @override
  int build() {
    final lifecycle = AppLifecycleListener(onResume: _tick, onPause: () => _timer?.cancel());
    ref.onDispose(() {
      lifecycle.dispose();
      _timer?.cancel();
    });
    _wait();
    return 0;
  }

  void _tick() {
    _wait();
    state++;
  }

  /// Rooms and timetables change on the minute at most, and hardly ever. A quarter of an hour is soon enough.
  void _wait() {
    _timer?.cancel();
    _timer = Timer(const Duration(minutes: 15), _tick);
  }
}

/// What to show right now, after plan and timetable.
final styleProvider = Provider<Style>((ref) {
  ref.watch(clockTickProvider);
  return ref.watch(appearanceProvider).styleAt(DateTime.now(), ref.watch(accessProvider).level);
});

/// The look that is being tried on Personalize, or null. The whole app wears it as long as that page is open, so that
/// nobody has to imagine it. Nothing is saved.
class TriedStyle extends Notifier<Style?> {
  @override
  Style? build() => null;

  void wear(Style? style) {
    if (ref.mounted) state = style;
  }
}

final triedStyleProvider = NotifierProvider<TriedStyle, Style?>(TriedStyle.new);

/// Keeps "match my app" on the home screen in step with the app. A preview changes nothing outside the app.
final widgetDisplayProvider = Provider<void>((ref) {
  final phase = ref.watch(molyProvider.select((s) => s.phase));
  final appearance = ref.watch(appearanceProvider);
  final access = ref.watch(accessProvider);
  final language = ref.watch(languageProvider);
  if (phase != Phase.paired) return;
  Json colors(Style style) => {'light': style.light, 'dark': style.dark, 'mode': style.mode.name};
  final timetable = access.level.index >= Catalog.schedule.index ? appearance.schedule : const <int, String>{};
  unawaited(
    ref.read(widgetBridgeProvider).setDisplay({
      ...colors(appearance.style.within(access.level)),
      // Widgets are redrawn while the app is closed, so they need to know when the next look starts.
      'schedule': [
        for (final MapEntry(key: minute, value: name) in timetable.entries)
          if (appearance.presets.where((p) => p.name == name).firstOrNull case final preset?)
            {'minute': minute, ...colors(preset.style.within(access.level))},
      ],
      'level': access.level.index,
      'until': access.until?.millisecondsSinceEpoch,
      'language': language,
    }),
  );
});

/// The widgets on this phone's home screen. Asked again whenever the app comes back.
final placedWidgetsProvider = FutureProvider<List<PlacedWidget>?>((ref) {
  ref.watch(clockTickProvider);
  return ref.watch(widgetBridgeProvider).placed();
});
