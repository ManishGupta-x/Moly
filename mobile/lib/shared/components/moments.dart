import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';

/// Words and pictures for everything the server only names.
extension StatusWords on StatusKind {
  String label(Strings s) => switch (this) {
    StatusKind.awake => s.statusAwake,
    StatusKind.sleeping => s.statusSleeping,
    StatusKind.busy => s.statusBusy,
    StatusKind.missingYou => s.statusMissingYou,
    StatusKind.freeForCall => s.statusFreeForCall,
    StatusKind.inMeeting => s.statusInMeeting,
    StatusKind.studying => s.statusStudying,
    StatusKind.focusing => s.statusFocusing,
    StatusKind.onMyWay => s.statusOnMyWay,
    StatusKind.takingBreak => s.statusTakingBreak,
    StatusKind.needHug => s.statusNeedHug,
  };

  /// What a tap on it says. Shorter and warmer than the name where there is something better.
  String action(Strings s) => switch (this) {
    StatusKind.missingYou => s.shareMissingYou,
    StatusKind.freeForCall => s.shareFreeForCall,
    StatusKind.sleeping => s.shareSleeping,
    _ => label(s),
  };

  /// The sign of a moment and the colour that belongs to it.
  (IconData, Color) get sign => switch (this) {
    StatusKind.missingYou => (Icons.favorite_rounded, const Color(0xFFD9446B)),
    StatusKind.needHug => (Icons.diversity_1_rounded, const Color(0xFFB8622F)),
    StatusKind.freeForCall => (Icons.call_rounded, const Color(0xFF1F8767)),
    StatusKind.sleeping => (Icons.bedtime_rounded, const Color(0xFF705CBB)),
    StatusKind.awake => (Icons.wb_sunny_rounded, const Color(0xFFCB821B)),
    StatusKind.busy => (Icons.laptop_mac_rounded, const Color(0xFF586A8E)),
    StatusKind.inMeeting => (Icons.headset_mic_rounded, const Color(0xFF93509F)),
    StatusKind.studying => (Icons.menu_book_rounded, const Color(0xFF2B78A6)),
    StatusKind.focusing => (Icons.center_focus_strong_rounded, const Color(0xFF4C5FAE)),
    StatusKind.onMyWay => (Icons.directions_walk_rounded, const Color(0xFF26837F)),
    StatusKind.takingBreak => (Icons.local_cafe_rounded, const Color(0xFF9A6338)),
  };

  String get icon => switch (this) {
    StatusKind.awake => 'awake',
    StatusKind.sleeping => 'sleeping',
    StatusKind.busy => 'busy',
    StatusKind.missingYou => 'missing',
    StatusKind.freeForCall => 'call',
    StatusKind.inMeeting => 'meeting',
    StatusKind.studying => 'studying',
    StatusKind.focusing => 'focusing',
    StatusKind.onMyWay => 'onway',
    StatusKind.takingBreak => 'break',
    StatusKind.needHug => 'needhug',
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

/// The gentlest fitting answer comes first (Plan.md, everyday behaviour), after the person's own favourite.
List<GestureKind> repliesTo(StatusKind? status, {GestureKind? favorite}) {
  final fitting = _fitting(status);
  return favorite == null ? fitting : [favorite, ...fitting.where((kind) => kind != favorite)].take(4).toList();
}

List<GestureKind> _fitting(StatusKind? status) => switch (status) {
  StatusKind.sleeping => const [GestureKind.kiss, GestureKind.hug, GestureKind.missYouToo, GestureKind.busyNow],
  StatusKind.missingYou => const [GestureKind.missYouToo, GestureKind.hug, GestureKind.kiss, GestureKind.busyNow],
  StatusKind.freeForCall => const [GestureKind.freeNow, GestureKind.busyNow, GestureKind.hug, GestureKind.kiss],
  _ => const [GestureKind.hug, GestureKind.kiss, GestureKind.missYouToo, GestureKind.busyNow],
};

String statusText(Strings s, Status? status) =>
    status == null ? s.statusNone : status.kind?.label(s) ?? s.statusUnknown;

/// `10:42 AM` today, `tomorrow 10:42 AM`, `Tue 10:42 AM` otherwise, in the viewer's own time zone.
String clockTime(BuildContext context, DateTime time) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final local = time.toLocal();
  final format = MediaQuery.alwaysUse24HourFormatOf(context) ? DateFormat.Hm(locale) : DateFormat.jm(locale);
  final now = DateTime.now();
  if (DateUtils.isSameDay(local, now)) return format.format(local);
  if (DateUtils.isSameDay(local, DateTime(now.year, now.month, now.day + 1))) {
    return Strings.of(context).tomorrowAt(format.format(local));
  }
  return '${DateFormat.E(locale).format(local)} ${format.format(local)}';
}

class MomentIcon extends StatelessWidget {
  const MomentIcon(this.name, {this.size = 32, super.key});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Image.asset('assets/images/icon_$name.webp', width: size, height: size, excludeFromSemantics: true);
}

/// The sign of a moment, alone or on a disc in its own light colour. A heart for a moment this app doesn't know.
class MomentSign extends StatelessWidget {
  const MomentSign(this.kind, {required this.size, this.disc = false, super.key});

  final StatusKind? kind;

  /// Of the whole thing, with the disc.
  final double size;
  final bool disc;

  @override
  Widget build(BuildContext context) {
    final (icon, own) = (kind ?? StatusKind.missingYou).sign;
    final dark = context.moly.palette.dark;
    final color = dark ? Color.lerp(own, Colors.white, 0.45)! : own;
    if (!disc) return Icon(icon, size: size, color: color);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.alphaBlend(
          own.withValues(alpha: dark ? 0.3 : 0.12),
          dark ? context.colors.secondary : Colors.white,
        ),
      ),
      child: Icon(icon, size: size * 0.5, color: color),
    );
  }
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
  'LIMIT_REACHED' => s.errorLimit,
  'END_PASSED' => s.errorEnd,
  'PLAN_REQUIRED' => s.errorPlan,
  'BILLING_OFF' => s.errorBillingOff,
  'PURCHASE_REFUSED' => s.errorPurchase,
  _ => s.errorOther,
};

/// One moment to tap: its sign, its name, and a ring while it is the one being shared.
class MomentTile extends StatelessWidget {
  const MomentTile({
    required this.kind,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.busy = false,
    super.key,
  });

  final StatusKind kind;
  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final bool busy;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    enabled: onTap != null,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: Column(
          spacing: MolyTokens.spaceXs,
          children: [
            AnimatedContainer(
              duration: context.feedback,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: selected ? context.colors.primary : Colors.transparent, width: 2.5),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  MomentSign(kind, size: 58, disc: true),
                  if (busy) const SizedBox.square(dimension: 58, child: CircularProgressIndicator(strokeWidth: 2.5)),
                ],
              ),
            ),
            Text(label, textAlign: TextAlign.center, style: context.text.labelMedium!.copyWith(height: 1.15)),
          ],
        ),
      ),
    ),
  );
}

/// Tiles of equal width that move to more rows when space or large text asks for it.
class TileGrid extends StatelessWidget {
  const TileGrid({required this.children, this.perRow = 4, super.key});

  final List<Widget> children;
  final int perRow;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final large = MediaQuery.textScalerOf(context).scale(1);
      final columns =
          (large > 1.6
                  ? 2
                  : large > 1.25 || box.maxWidth < 300
                  ? 3
                  : perRow)
              .clamp(1, perRow);
      final width = (box.maxWidth - MolyTokens.spaceSm * (columns - 1)) / columns;
      return Wrap(
        spacing: MolyTokens.spaceSm,
        runSpacing: MolyTokens.spaceSm + MolyTokens.spaceXs,
        children: [for (final child in children) SizedBox(width: width.floorToDouble(), child: child)],
      );
    },
  );
}
