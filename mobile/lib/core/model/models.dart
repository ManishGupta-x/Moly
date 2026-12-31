import 'package:flutter/foundation.dart';

typedef Json = Map<String, dynamic>;

enum MomentGroup { together, focus, daily }

/// What a partner may share. The server speaks these names, each client owns the words and pictures.
enum StatusKind {
  awake('AWAKE', Duration(hours: 2), MomentGroup.daily),
  sleeping('SLEEPING', Duration(hours: 8), MomentGroup.daily),
  busy('BUSY', Duration(hours: 1), MomentGroup.focus),
  missingYou('MISSING_YOU', Duration(hours: 4), MomentGroup.together),
  freeForCall('FREE_FOR_CALL', Duration(minutes: 30), MomentGroup.together),
  inMeeting('IN_MEETING', Duration(minutes: 30), MomentGroup.focus),
  studying('STUDYING', Duration(minutes: 60), MomentGroup.focus),
  focusing('FOCUSING', Duration(minutes: 45), MomentGroup.focus),
  onMyWay('ON_MY_WAY', Duration(minutes: 30), MomentGroup.daily),
  travelling('TRAVELLING', Duration(hours: 4), MomentGroup.daily),
  takingBreak('TAKING_BREAK', Duration(minutes: 15), MomentGroup.daily),
  needHug('NEED_HUG', Duration(minutes: 60), MomentGroup.together),
  thinkingOfYou('THINKING_OF_YOU', Duration(hours: 4), MomentGroup.together),
  loveYou('LOVE_YOU', Duration(hours: 4), MomentGroup.together),
  eating('EATING', Duration(minutes: 30), MomentGroup.daily),
  workingOut('WORKING_OUT', Duration(minutes: 60), MomentGroup.focus),
  watching('WATCHING', Duration(minutes: 60), MomentGroup.daily),
  unwell('UNWELL', Duration(hours: 4), MomentGroup.daily);

  const StatusKind(this.wire, this.usual, this.group);

  final String wire;
  final Duration usual;
  final MomentGroup group;

  static StatusKind? byWire(Object? wire) => values.where((k) => k.wire == wire).firstOrNull;

  /// What every server accepts. A newer one lists the rest as well.
  static const first = [awake, sleeping, busy, missingYou, freeForCall];

  /// The partner plans around when these end, so the end is shown next to how long ago it was shared.
  bool get hasEnd =>
      group == MomentGroup.focus ||
      const [freeForCall, onMyWay, travelling, takingBreak, eating, watching].contains(this);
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
  needHug,

  /// On widgets while nothing particular is shared, and for moments without a pose of their own.
  heartHug,
  phone;

  /// File name of the artwork, for example `missing_you`.
  String get asset => name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

  static Pose of(Status? status) => switch (status?.kind) {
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
    : kind = StatusKind.byWire(json['kind']),
      createdAt = DateTime.parse(json['createdAt'] as String),
      expiresAt = DateTime.parse(json['expiresAt'] as String),
      version = json['version'] as int;

  /// Null when a newer app shared something this version doesn't know. It is shown neutrally.
  final StatusKind? kind;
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
  final bool canChangeEnd;

  /// The day the two count from. Null while neither has entered one.
  final DateTime? togetherSince;

  /// Whether this server can keep that day. An older one doesn't mention it.
  final bool canCount;
  final Json raw;

  /// The same pair with everything that has expired by [now] (server time) taken out.
  Pair at(DateTime now) => Pair(
    id: id,
    revision: revision,
    serverTime: serverTime,
    me: me.at(now),
    partner: partner.at(now),
    myStatusVersion: myStatusVersion,
    paused: paused,
    gesture: gesture != null && gesture!.expiresAt.isAfter(now) ? gesture : null,
    raw: raw,
    kinds: kinds,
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
