import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/network/api_client.dart';

/// Words and pictures for everything the server only names.
extension StatusWords on StatusKind {
  String label(Strings s) => switch (this) {
    StatusKind.awake => s.statusAwake,
    StatusKind.sleeping => s.statusSleeping,
    StatusKind.busy => s.statusBusy,
    StatusKind.missingYou => s.statusMissingYou,
    StatusKind.freeForCall => s.statusFreeForCall,
  };

  String get icon => switch (this) {
    StatusKind.awake => 'awake',
    StatusKind.sleeping => 'sleeping',
    StatusKind.busy => 'busy',
    StatusKind.missingYou => 'missing',
    StatusKind.freeForCall => 'call',
  };
}

extension GestureWords on GestureKind {
  String label(Strings s) => switch (this) {
    GestureKind.missYouToo => s.gestureMissYouToo,
    GestureKind.hug => s.gestureHug,
    GestureKind.kiss => s.gestureKiss,
    GestureKind.freeNow => s.gestureFreeNow,
    GestureKind.busyNow => s.gestureBusyNow,
  };

  String action(Strings s) => switch (this) {
    GestureKind.missYouToo => s.sendMissYouToo,
    GestureKind.hug => s.sendHug,
    GestureKind.kiss => s.sendKiss,
    GestureKind.freeNow => s.sendFreeNow,
    GestureKind.busyNow => s.sendBusyNow,
  };

  String get icon => switch (this) {
    GestureKind.missYouToo => 'misstoo',
    GestureKind.hug => 'hug',
    GestureKind.kiss => 'kiss',
    GestureKind.freeNow => 'call',
    GestureKind.busyNow => 'busy',
  };
}

String receivedText(Strings s, String name, GestureKind? kind) => switch (kind) {
  GestureKind.missYouToo => s.receivedMissYouToo(name),
  GestureKind.hug => s.receivedHug(name),
  GestureKind.kiss => s.receivedKiss(name),
  GestureKind.freeNow => s.receivedFreeNow(name),
  GestureKind.busyNow => s.receivedBusyNow(name),
  null => s.receivedUnknown(name),
};

/// The gentlest fitting answer comes first (Plan.md, everyday behaviour).
List<GestureKind> repliesTo(StatusKind? status) => switch (status) {
  StatusKind.sleeping => const [GestureKind.kiss, GestureKind.hug, GestureKind.missYouToo, GestureKind.busyNow],
  StatusKind.missingYou => const [GestureKind.missYouToo, GestureKind.hug, GestureKind.kiss, GestureKind.busyNow],
  StatusKind.freeForCall => const [GestureKind.freeNow, GestureKind.busyNow, GestureKind.hug, GestureKind.kiss],
  _ => const [GestureKind.hug, GestureKind.kiss, GestureKind.missYouToo, GestureKind.busyNow],
};

String statusText(Strings s, Status? status) =>
    status == null ? s.statusNone : status.kind?.label(s) ?? s.statusUnknown;

/// `10:42 AM` today, `Tue 10:42 AM` otherwise, in the viewer's own time zone.
String clockTime(BuildContext context, DateTime time) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final local = time.toLocal();
  final format = MediaQuery.alwaysUse24HourFormatOf(context) ? DateFormat.Hm(locale) : DateFormat.jm(locale);
  final today = DateUtils.isSameDay(local, DateTime.now());
  return today ? format.format(local) : '${DateFormat.E(locale).format(local)} ${format.format(local)}';
}

/// When something was shared, or until when for a short window.
String statusTime(BuildContext context, Status status) {
  final s = Strings.of(context);
  return status.kind == StatusKind.freeForCall
      ? s.freeUntil(clockTime(context, status.expiresAt))
      : s.sharedAt(clockTime(context, status.createdAt));
}

class MomentIcon extends StatelessWidget {
  const MomentIcon(this.name, {this.size = 32, super.key});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Image.asset('assets/images/icon_$name.webp', width: size, height: size, excludeFromSemantics: true);
}

String failureText(Strings s, ApiFailure failure, {bool sharing = false}) => switch (failure.code) {
  ApiFailure.offline => sharing ? s.errorNotSent : s.errorOffline,
  'CODE_INVALID' => s.errorCode,
  'TOO_MANY_REQUESTS' => s.errorTooMany,
  'MAIL_UNAVAILABLE' => s.errorMail,
  'INVITE_CLOSED' || 'NOT_FOUND' => s.errorInviteClosed,
  'OWN_INVITE' => s.errorOwnInvite,
  'ALREADY_PAIRED' => s.errorAlreadyPaired,
  'SHARING_PAUSED' => s.errorPaused,
  'MOMENT_PASSED' => s.errorMomentPassed,
  'STATUS_CHANGED' => s.errorStatusChanged,
  _ => s.errorOther,
};
