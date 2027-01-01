import 'package:flutter/foundation.dart';

typedef Json = Map<String, dynamic>;

enum MomentGroup { together, focus, daily }

/// What someone can share: one of Moly's moments, or one that they named themself.
@immutable
sealed class Moment {
  /// Tells it apart from all others, and is what this phone remembers it by.
  String get id;

  /// What the server calls it.
  String get wire;

  /// How long it lasts unless something else is chosen.
  Duration get usual;

  /// The partner plans around when these end, so the end is shown next to how long ago it was shared.
  bool get hasEnd;

  MomentGroup? get group;

  static Moment? byId(Object? id) => StatusKind.byWire(id) ?? OwnMoment.byId(id);
}

/// Moly's own moments. The server speaks these names, each client owns the words and pictures.
enum StatusKind implements Moment {
  awake('AWAKE', 'awake', Duration(hours: 2), MomentGroup.daily),
  sleeping('SLEEPING', 'sleeping', Duration(hours: 8), MomentGroup.daily),
  busy('BUSY', 'busy', Duration(hours: 1), MomentGroup.focus),
  missingYou('MISSING_YOU', 'missing', Duration(hours: 4), MomentGroup.together),
  freeForCall('FREE_FOR_CALL', 'call', Duration(minutes: 30), MomentGroup.together),
  inMeeting('IN_MEETING', 'meeting', Duration(minutes: 30), MomentGroup.focus),
  studying('STUDYING', 'studying', Duration(minutes: 60), MomentGroup.focus),
  focusing('FOCUSING', 'focusing', Duration(minutes: 45), MomentGroup.focus),
  onMyWay('ON_MY_WAY', 'onway', Duration(minutes: 30), MomentGroup.daily),
  travelling('TRAVELLING', 'travelling', Duration(hours: 4), MomentGroup.daily),
  takingBreak('TAKING_BREAK', 'break', Duration(minutes: 15), MomentGroup.daily),
  needHug('NEED_HUG', 'needhug', Duration(minutes: 60), MomentGroup.together),
  thinkingOfYou('THINKING_OF_YOU', 'thinking', Duration(hours: 4), MomentGroup.together),
  loveYou('LOVE_YOU', 'love', Duration(hours: 4), MomentGroup.together),
  eating('EATING', 'eating', Duration(minutes: 30), MomentGroup.daily),
  workingOut('WORKING_OUT', 'gym', Duration(minutes: 60), MomentGroup.focus),
  watching('WATCHING', 'watching', Duration(minutes: 60), MomentGroup.daily),
  gaming('GAMING', 'gaming', Duration(minutes: 60), MomentGroup.daily),
  unwell('UNWELL', 'unwell', Duration(hours: 4), MomentGroup.daily);

  const StatusKind(this.wire, this.icon, this.usual, this.group);

  @override
  final String wire;

  /// What its drawing is called. A moment that somebody named themself can borrow it, so these names stay as they are.
  final String icon;
  @override
  final Duration usual;
  @override
  final MomentGroup group;

  @override
  String get id => wire;

  static StatusKind? byWire(Object? wire) => values.where((k) => k.wire == wire).firstOrNull;

  /// What every server accepts. A newer one lists the rest as well.
  static const first = [awake, sleeping, busy, missingYou, freeForCall];

  @override
  bool get hasEnd =>
      group == MomentGroup.focus ||
      const [freeForCall, onMyWay, travelling, takingBreak, eating, watching, gaming].contains(this);
}

/// A moment that somebody named themself.
@immutable
class OwnMoment implements Moment {
  const OwnMoment(this.title, this.sign);

  /// What it is called, in the words of whoever made it.
  final String title;

  /// The name of one of Moly's drawings, or an emoji.
  final String sign;

  static const kind = 'OWN';

  /// As many letters as a small widget can show and people can still read. The server would take 20.
  static const longestTitle = 17;

  /// Null for something that nobody could show.
  static OwnMoment? from(Object? title, Object? sign) =>
      title is String && title.trim().isNotEmpty && sign is String && (isEmoji(sign) || _name.hasMatch(sign))
      ? OwnMoment(title, sign)
      : null;

  static OwnMoment? byId(Object? id) => switch (id is String ? id.split(' ') : const <String>[]) {
    [kind, final sign, ...final title] => from(title.join(' '), sign),
    _ => null,
  };

  static final _name = RegExp(r'^[a-z]{2,20}$');
  static final _emoji = RegExp(
    r'^(?=.*[\p{Extended_Pictographic}\u{1F1E6}-\u{1F1FF}])(?:(?![0-9#*])[\p{Emoji}\p{Emoji_Component}]){1,16}$',
    unicode: true,
  );

  /// The same rule as on the server, which takes nothing else.
  static bool isEmoji(String text) => _emoji.hasMatch(text);

  /// The drawing it borrows. Null with an emoji, and with a drawing that only a newer app has.
  StatusKind? get drawing => StatusKind.values.where((kind) => kind.icon == sign).firstOrNull;

  @override
  String get id => '$kind $sign $title';
  @override
  String get wire => kind;
  @override
  Duration get usual => const Duration(hours: 1);
  @override
  bool get hasEnd => true;
  @override
  MomentGroup? get group => null;

  @override
  bool operator ==(Object other) => other is OwnMoment && other.title == title && other.sign == sign;

  @override
  int get hashCode => Object.hash(title, sign);
}

/// The server refuses anything outside, and anything that would end later than a day after it was shared.
const shortestMoment = Duration(minutes: 5);
const longestMoment = Duration(hours: 24);

enum GestureKind {
  missYouToo('MISS_YOU_TOO'),
  hug('HUG'),
  kiss('KISS'),

  /// Only from the widget so far, where nothing has been shared yet.
  hi('HI'),
  freeNow('FREE_NOW'),
  busyNow('BUSY_NOW');

  const GestureKind(this.wire);

  final String wire;

  /// What the app itself offers. Every server knows these.
  static const offered = [missYouToo, hug, kiss, freeNow, busyNow];
}

enum Pose {
  neutral,
  awake,
  sleeping,
  missingYou,
  freeForCall,
  busy,
  inMeeting,
  studying,
  focusing,
  onMyWay,
  takingBreak,
  eating,
  gaming,
  needHug,

  /// On widgets while nothing particular is shared, and for moments without a pose of their own.
  heartHug,
  phone;

  /// File name of the artwork, for example `missing_you`.
  String get asset => name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

  static Pose of(Status? status) => switch (status?.kind) {
    // With an emoji nobody can tell what they are doing.
    final OwnMoment own => _of(own.drawing),
    final StatusKind? kind => _of(kind),
  };

  static Pose _of(StatusKind? kind) => switch (kind) {
    StatusKind.awake => awake,
    StatusKind.sleeping => sleeping,
    StatusKind.busy => busy,
    StatusKind.missingYou => missingYou,
    StatusKind.freeForCall => freeForCall,
    StatusKind.inMeeting => inMeeting,
    StatusKind.studying => studying,
    StatusKind.focusing => focusing,
    StatusKind.onMyWay => onMyWay,
    StatusKind.takingBreak => takingBreak,
    StatusKind.eating => eating,
    StatusKind.gaming => gaming,
    StatusKind.needHug => needHug,
    // These have no pose of their own yet. The iPhone's and Android's widgets choose the same ones.
    StatusKind.thinkingOfYou => missingYou,
    StatusKind.loveYou => heartHug,
    StatusKind.travelling => onMyWay,
    StatusKind.workingOut => onMyWay,
    StatusKind.watching => phone,
    StatusKind.unwell => needHug,
    null => neutral,
  };
}

/// Character choices such as `skin: honey`. The allowed ones come from the shared manifest.
@immutable
class Look {
  Look(Map<String, String> choices) : choices = Map.unmodifiable(choices);

  Look.fromJson(Json json) : this(json.cast<String, String>());

  final Map<String, String> choices;

  /// Same value for the same look on every platform. Also names the drawn widget artwork.
  late final String key = (choices.keys.toList()..sort()).map((k) => choices[k]).join('-');

  Look with_(String option, String value) => Look({...choices, option: value});
  Look without(String option) => Look({...choices}..remove(option));

  /// What is worn over the character, like `bunny`. Null for most people. The character below keeps all its choices, and is
  /// what an app shows that doesn't know the avatar.
  String? get avatar => choices['avatar'];

  @override
  bool operator ==(Object other) => other is Look && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

@immutable
class Profile {
  const Profile({required this.nickname, required this.look, this.id});

  /// Null until the character has been saved once.
  static Profile? fromJson(Json json) => json['look'] == null
      ? null
      : Profile(
          nickname: json['nickname'] as String,
          look: Look.fromJson(json['look'] as Json),
          id: json['id'] as String?,
        );

  /// Tells accounts on one phone apart. Null from a server that doesn't send it yet.
  final String? id;
  final String nickname;
  final Look look;
}

@immutable
class Status {
  const Status({required this.kind, required this.createdAt, required this.expiresAt, required this.version});

  Status.fromJson(Json json)
    : kind = json['kind'] == OwnMoment.kind
          ? OwnMoment.from(json['title'], json['sign'])
          : StatusKind.byWire(json['kind']),
      createdAt = DateTime.parse(json['createdAt'] as String),
      expiresAt = DateTime.parse(json['expiresAt'] as String),
      version = json['version'] as int;

  /// Null when a newer app shared something this version doesn't know. It is shown neutrally.
  final Moment? kind;
  final DateTime createdAt;
  final DateTime expiresAt;
  final int version;
}

@immutable
class Gesture {
  const Gesture({required this.id, required this.kind, required this.createdAt, required this.expiresAt});

  Gesture.fromJson(Json json)
    : id = json['id'] as String,
      kind = GestureKind.values.where((k) => k.wire == json['kind']).firstOrNull,
      createdAt = DateTime.parse(json['createdAt'] as String),
      expiresAt = DateTime.parse(json['expiresAt'] as String);

  final String id;
  final GestureKind? kind;
  final DateTime createdAt;
  final DateTime expiresAt;
}

@immutable
class Person {
  const Person({required this.nickname, required this.look, this.status});

  Person.fromJson(Json json)
    : nickname = json['nickname'] as String,
      look = Look.fromJson(json['look'] as Json),
      status = json['status'] == null ? null : Status.fromJson(json['status'] as Json);

  final String nickname;
  final Look look;
  final Status? status;

  Person at(DateTime now) =>
      status != null && !status!.expiresAt.isAfter(now) ? Person(nickname: nickname, look: look) : this;
}

/// A day on the calendar. It has no time and no time zone, so it is the same one on both phones.
DateTime dayOf(DateTime time) => DateTime.utc(time.year, time.month, time.day);

/// How long two people have been together: full years, and the days since their last anniversary. Who began on a
/// 29 February has it on 1 March in the years between. Same as Together in WidgetStore.swift.
@immutable
class Together {
  const Together._(this.years, this.days);

  /// [today] is the day where this phone is.
  factory Together(DateTime since, DateTime today) {
    final (from, to) = (dayOf(since), dayOf(today));
    if (!to.isAfter(from)) return const Together._(0, 0); // where the partner is it may already be tomorrow
    final passed = to.month > from.month || to.month == from.month && to.day >= from.day;
    final years = to.year - from.year - (passed ? 0 : 1);
    return Together._(years, to.difference(DateTime.utc(from.year + years, from.month, from.day)).inDays);
  }

  final int years;
  final int days;
}

/// The couple as the server last described it.
@immutable
class Pair {
  const Pair({
    required this.id,
    required this.revision,
    required this.serverTime,
    required this.me,
    required this.partner,
    required this.myStatusVersion,
    required this.paused,
    required this.gesture,
    required this.raw,
    this.kinds = StatusKind.first,
    this.takesOwn = false,
    this.canChangeEnd = false,
    this.togetherSince,
    this.canCount = false,
  });

  Pair.fromJson(Json json)
    : id = json['pairId'] as String,
      revision = json['revision'] as int,
      serverTime = DateTime.parse(json['serverTime'] as String),
      me = Person.fromJson(json['me'] as Json),
      partner = Person.fromJson(json['partner'] as Json),
      myStatusVersion = (json['me'] as Json)['statusVersion'] as int,
      paused = (json['me'] as Json)['paused'] as bool,
      gesture = json['reaction'] == null ? null : Gesture.fromJson(json['reaction'] as Json),
      kinds = json['statusKinds'] == null
          ? StatusKind.first
          : StatusKind.values.where((k) => (json['statusKinds'] as List<dynamic>).contains(k.wire)).toList(),
      takesOwn = (json['statusKinds'] as List<dynamic>?)?.contains(OwnMoment.kind) ?? false,
      canChangeEnd = json['statusKinds'] != null,
      togetherSince = json['togetherSince'] == null ? null : dayOf(DateTime.parse(json['togetherSince'] as String)),
      canCount = json.containsKey('togetherSince'),
      raw = json;

  final String id;
  final int revision;
  final DateTime serverTime;
  final Person me;
  final Person partner;
  final int myStatusVersion;
  final bool paused;
  final Gesture? gesture;

  /// What this server lets people share. An older one, or one that was switched back, offers less.
  final List<StatusKind> kinds;

  /// Whether people can also share what they named themself.
  final bool takesOwn;
  final bool canChangeEnd;

  /// The day the two count from. Null while neither has entered one.
  final DateTime? togetherSince;

  /// Whether this server can keep that day. An older one doesn't mention it.
  final bool canCount;
  final Json raw;

  /// The same pair with everything that has expired by [now] (server time) taken out, and the gesture that was put away.
  Pair at(DateTime now, {String? putAway}) => Pair(
    id: id,
    revision: revision,
    serverTime: serverTime,
    me: me.at(now),
    partner: partner.at(now),
    myStatusVersion: myStatusVersion,
    paused: paused,
    gesture: gesture != null && gesture!.expiresAt.isAfter(now) && gesture!.id != putAway ? gesture : null,
    raw: raw,
    kinds: kinds,
    takesOwn: takesOwn,
    canChangeEnd: canChangeEnd,
    togetherSince: togetherSince,
    canCount: canCount,
  );

  DateTime? get nextExpiry => [
    me.status?.expiresAt,
    partner.status?.expiresAt,
    gesture?.expiresAt,
  ].nonNulls.fold<DateTime?>(null, (a, b) => a == null || b.isBefore(a) ? b : a);
}

enum InviteState { waiting, confirming, paired, closed }

@immutable
class Invite {
  Invite.fromJson(Json json)
    : id = json['inviteId'] as String,
      state = InviteState.values.byName((json['state'] as String).toLowerCase()),
      expiresAt = DateTime.parse(json['expiresAt'] as String),
      partner = json['partner'] == null ? null : Person.fromJson(json['partner'] as Json),
      youConfirmed = json['youConfirmed'] as bool;

  final String id;
  final InviteState state;
  final DateTime expiresAt;
  final Person? partner;
  final bool youConfirmed;
}
