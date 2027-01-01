import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'liveliness.dart';

/// Words and pictures for everything the server only names.
extension MomentWords on Moment {
  String label(Strings s) => switch (this) {
    OwnMoment(:final title) => title,
    StatusKind.awake => s.statusAwake,
    StatusKind.sleeping => s.statusSleeping,
    StatusKind.busy => s.statusBusy,
    StatusKind.missingYou => s.statusMissingYou,
    StatusKind.freeForCall => s.statusFreeForCall,
    StatusKind.inMeeting => s.statusInMeeting,
    StatusKind.studying => s.statusStudying,
    StatusKind.focusing => s.statusFocusing,
    StatusKind.onMyWay => s.statusOnMyWay,
    StatusKind.travelling => s.statusTravelling,
    StatusKind.takingBreak => s.statusTakingBreak,
    StatusKind.needHug => s.statusNeedHug,
    StatusKind.thinkingOfYou => s.statusThinkingOfYou,
    StatusKind.loveYou => s.statusLoveYou,
    StatusKind.eating => s.statusEating,
    StatusKind.workingOut => s.statusWorkingOut,
    StatusKind.watching => s.statusWatching,
    StatusKind.gaming => s.statusGaming,
    StatusKind.unwell => s.statusUnwell,
  };

  /// What stands below its picture on a tile, the same everywhere. Shorter and warmer than the name where there is
  /// something better.
  String action(Strings s) => switch (this) {
    StatusKind.missingYou => s.shareMissingYou,
    StatusKind.freeForCall => s.shareFreeForCall,
    StatusKind.sleeping => s.shareSleeping,
    StatusKind.watching => s.shareWatching,
    StatusKind.unwell => s.shareUnwell,
    _ => label(s),
  };
}

/// A plain sign in its own colour, for where a drawing would be too small to see: in a bubble.
class MomentSign extends StatelessWidget {
  const MomentSign(this.kind, {required this.size, super.key});

  final Moment? kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final drawing = switch (kind) {
      OwnMoment(:final sign) when OwnMoment.isEmoji(sign) => null,
      OwnMoment(:final drawing) => drawing ?? StatusKind.missingYou,
      final StatusKind? kind => kind ?? StatusKind.missingYou,
    };
    if (drawing == null) return MomentPicture(kind, size: size + 1);
    final (icon, color) = _of(drawing);
    return Icon(icon, size: size, color: color);
  }

  static (IconData, Color) _of(StatusKind kind) => switch (kind) {
    StatusKind.missingYou => (Icons.favorite_rounded, const Color(0xFFF90054)),
    StatusKind.needHug => (Icons.diversity_1_rounded, const Color(0xFFB8622F)),
    StatusKind.freeForCall => (Icons.call_rounded, const Color(0xFF1F8767)),
    StatusKind.sleeping => (Icons.bedtime_rounded, const Color(0xFF705CBB)),
    StatusKind.awake => (Icons.wb_sunny_rounded, const Color(0xFFCB821B)),
    StatusKind.busy => (Icons.work_rounded, const Color(0xFFA4573D)),
    StatusKind.inMeeting => (Icons.headset_mic_rounded, const Color(0xFF93509F)),
    StatusKind.studying => (Icons.menu_book_rounded, const Color(0xFF2B78A6)),
    // Like the drawing and the character. A dot in a frame is how food is marked in India.
    StatusKind.focusing => (Icons.headphones_rounded, const Color(0xFF4C5FAE)),
    StatusKind.onMyWay => (Icons.directions_walk_rounded, const Color(0xFF26837F)),
    StatusKind.travelling => (Icons.flight_rounded, const Color(0xFF2B78A6)),
    StatusKind.takingBreak => (Icons.local_cafe_rounded, const Color(0xFF9A6338)),
    StatusKind.thinkingOfYou => (Icons.cloud_rounded, const Color(0xFF6F86C9)),
    StatusKind.loveYou => (Icons.volunteer_activism_rounded, const Color(0xFFE70047)),
    StatusKind.eating => (Icons.ramen_dining_rounded, const Color(0xFFBF6A22)),
    StatusKind.workingOut => (Icons.fitness_center_rounded, const Color(0xFF7A62C4)),
    StatusKind.watching => (Icons.live_tv_rounded, const Color(0xFF93509F)),
    StatusKind.gaming => (Icons.sports_esports_rounded, const Color(0xFF5B57B5)),
    StatusKind.unwell => (Icons.thermostat_rounded, const Color(0xFFC4503F)),
  };
}

extension GestureWords on GestureKind {
  String label(Strings s) => switch (this) {
    GestureKind.missYouToo => s.gestureMissYouToo,
    GestureKind.hug => s.gestureHug,
    GestureKind.hi => s.gestureHi,
    GestureKind.kiss => s.gestureKiss,
    GestureKind.freeNow => s.gestureFreeNow,
    GestureKind.busyNow => s.gestureBusyNow,
  };

  String action(Strings s) => switch (this) {
    GestureKind.missYouToo => s.sendMissYouToo,
    GestureKind.hug => s.sendHug,
    GestureKind.hi => s.sendHi,
    GestureKind.kiss => s.sendKiss,
    GestureKind.freeNow => s.sendFreeNow,
    GestureKind.busyNow => s.sendBusyNow,
  };

  String get icon => switch (this) {
    GestureKind.missYouToo => 'misstoo',
    GestureKind.hug => 'hug',
    GestureKind.hi => 'hi',
    GestureKind.kiss => 'kiss',
    GestureKind.freeNow => 'call',
    GestureKind.busyNow => 'busy',
  };
}

String receivedText(Strings s, String name, GestureKind? kind) => switch (kind) {
  GestureKind.missYouToo => s.receivedMissYouToo(name),
  GestureKind.hug => s.receivedHug(name),
  GestureKind.hi => s.receivedHi(name),
  GestureKind.kiss => s.receivedKiss(name),
  GestureKind.freeNow => s.receivedFreeNow(name),
  GestureKind.busyNow => s.receivedBusyNow(name),
  null => s.receivedUnknown(name),
};

/// The gentlest fitting answer comes first (Plan.md, everyday behaviour), after the person's own favourite.
///
/// With [hi], waving takes the place of "Busy now", which only answers someone who is free for a call. Older servers don't
/// know it.
List<GestureKind> repliesTo(Moment? status, {GestureKind? favorite, bool hi = false}) {
  final fitting = [
    for (final kind in _fitting(status))
      hi && kind == GestureKind.busyNow && status != StatusKind.freeForCall ? GestureKind.hi : kind,
  ];
  return favorite == null ? fitting : [favorite, ...fitting.where((kind) => kind != favorite)].take(4).toList();
}

List<GestureKind> _fitting(Moment? status) => switch (status) {
  StatusKind.sleeping => const [GestureKind.kiss, GestureKind.hug, GestureKind.missYouToo, GestureKind.busyNow],
  StatusKind.missingYou ||
  StatusKind.thinkingOfYou => const [GestureKind.missYouToo, GestureKind.hug, GestureKind.kiss, GestureKind.busyNow],
  StatusKind.loveYou => const [GestureKind.kiss, GestureKind.hug, GestureKind.missYouToo, GestureKind.busyNow],
  StatusKind.freeForCall => const [GestureKind.freeNow, GestureKind.busyNow, GestureKind.hug, GestureKind.kiss],
  _ => const [GestureKind.hug, GestureKind.kiss, GestureKind.missYouToo, GestureKind.busyNow],
};

/// What the partner would say, for a widget. The same words as in the iPhone's own files.
String statusSays(Strings s, Status? status) => switch (status?.kind) {
  _ when status == null => s.sayNone,
  StatusKind.awake => s.sayAwake,
  StatusKind.sleeping => s.saySleeping,
  StatusKind.busy => s.sayBusy,
  StatusKind.missingYou => s.sayMissingYou,
  StatusKind.freeForCall => s.sayFreeForCall,
  StatusKind.onMyWay => s.sayOnMyWay,
  StatusKind.travelling => s.sayTravelling,
  StatusKind.needHug => s.sayNeedHug,
  StatusKind.loveYou => s.sayLoveYou,
  StatusKind.eating => s.sayEating,
  _ => statusText(s, status),
};

/// What a partner who sent something would say.
String? gestureSays(Strings s, GestureKind? kind) => switch (kind) {
  GestureKind.missYouToo => s.sayMissYouToo,
  GestureKind.hug => s.sayHug,
  GestureKind.hi => s.sayHi,
  GestureKind.kiss => s.sayKiss,
  GestureKind.freeNow => s.sayFreeNow,
  GestureKind.busyNow => s.sayBusy,
  null => null,
};

String statusText(Strings s, Status? status) =>
    status == null ? s.statusNone : status.kind?.label(s) ?? s.statusUnknown;

/// `10:42 AM` today, `tomorrow 10:42 AM`, `Tue 10:42 AM` otherwise, in the viewer's own time zone. With [short] tomorrow is
/// a day of the week too, as on the widgets.
String clockTime(BuildContext context, DateTime time, {bool short = false}) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final local = time.toLocal();
  final format = MediaQuery.alwaysUse24HourFormatOf(context) ? DateFormat.Hm(locale) : DateFormat.jm(locale);
  final now = DateTime.now();
  if (DateUtils.isSameDay(local, now)) return format.format(local);
  if (!short && DateUtils.isSameDay(local, DateTime(now.year, now.month, now.day + 1))) {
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

/// The drawing of a moment, or the emoji somebody chose for it. A plain heart for a moment this app doesn't know.
class MomentPicture extends StatelessWidget {
  const MomentPicture(this.kind, {required this.size, super.key});

  final Moment? kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final drawing = switch (kind) {
      OwnMoment(:final sign) when OwnMoment.isEmoji(sign) => null,
      OwnMoment(:final drawing) => drawing,
      final StatusKind? kind => kind,
    };
    if (kind case OwnMoment(:final sign) when OwnMoment.isEmoji(sign)) return Emoji(sign, size: size);
    return drawing == null
        ? MomentIcon('missing', size: size)
        : Image.asset(
            'assets/images/moment_${drawing.icon}.webp',
            width: size,
            height: size,
            excludeFromSemantics: true,
          );
  }
}

/// An emoji as large as a drawing would be.
class Emoji extends StatelessWidget {
  const Emoji(this.text, {required this.size, super.key});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: FittedBox(
        // Not every phone draws them equally wide.
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Text(text, textScaler: TextScaler.noScaling, style: const TextStyle(fontSize: 40, height: 1.17)),
        ),
      ),
    ),
  );
}

String failureText(Strings s, ApiFailure failure, {bool sharing = false}) => switch (failure.code) {
  ApiFailure.offline => sharing ? s.errorNotSent : s.errorOffline,
  ApiFailure.slow => s.errorSlow,
  'CODE_INVALID' => s.errorCode,
  'TOO_MANY_REQUESTS' => s.errorTooMany,
  'MAIL_UNAVAILABLE' => s.errorMail,
  'PRICE_CHANGED' => s.errorPrice,
  'TOO_FEW_HEARTS' => s.errorHearts,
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

/// One moment to tap: its drawing, its name, and a frame while it is the one being shared.
class MomentTile extends StatelessWidget {
  const MomentTile({
    required this.kind,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.busy = false,
    this.onEdit,
    super.key,
  });

  final Moment kind;
  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final bool busy;

  /// What another tap does once it is selected. A small pencil says so.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) => PictureTile(
    picture: MomentPicture(kind, size: 50),
    label: label,
    spoken: kind.label(Strings.of(context)),
    selected: selected,
    busy: busy,
    edits: selected && onEdit != null,
    onTap: selected && onEdit != null ? onEdit : onTap,
  );
}

/// The way to a moment of one's own, among the others.
class NewMomentTile extends StatelessWidget {
  const NewMomentTile({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PictureTile(
    picture: SizedBox.square(
      dimension: 50,
      child: Center(
        child: CircleAvatar(
          radius: 21,
          backgroundColor: Color.lerp(context.colors.secondary, context.moly.glow, 0.6),
          child: Icon(Icons.add_rounded, size: 26, color: context.colors.primary),
        ),
      ),
    ),
    label: Strings.of(context).ownNew,
    spoken: Strings.of(context).ownPage,
    onTap: onTap,
  );
}

/// A drawing with its word below, to tap.
class PictureTile extends StatelessWidget {
  const PictureTile({
    required this.picture,
    required this.label,
    required this.onTap,
    this.spoken,
    this.selected = false,
    this.busy = false,
    this.edits = false,
    super.key,
  });

  /// 50 points wide and high.
  final Widget picture;
  final String label;

  /// What a screen reader says, where the word alone is too short.
  final String? spoken;
  final VoidCallback? onTap;
  final bool selected;
  final bool busy;

  /// A tap changes it. A small pencil says so.
  final bool edits;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    hint: edits ? Strings.of(context).ownEdit : null,
    selected: selected,
    enabled: onTap != null,
    label: spoken ?? label,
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
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: context.feedback,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
                    border: Border.all(color: selected ? context.colors.primary : Colors.transparent, width: 2.5),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      LivelyThing(sways: selected, child: picture),
                      if (busy)
                        const SizedBox.square(dimension: 50, child: CircularProgressIndicator(strokeWidth: 2.5)),
                    ],
                  ),
                ),
                PositionedDirectional(
                  top: -5,
                  end: -5,
                  child: AnimatedSwitcher(
                    duration: context.feedback,
                    switchInCurve: Curves.easeOutBack,
                    transitionBuilder: (sign, scale) => ScaleTransition(scale: scale, child: sign),
                    child: !edits
                        ? null
                        : CircleAvatar(
                            radius: 11,
                            backgroundColor: context.moly.fill,
                            child: Icon(Icons.edit_rounded, size: 13, color: context.colors.onPrimary),
                          ),
                  ),
                ),
              ],
            ),
            // Never touches the words of its neighbour, however little room there is.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(label, textAlign: TextAlign.center, style: context.text.labelSmall),
            ),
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
                  : box.maxWidth < 320
                  ? 4
                  : perRow)
              .clamp(1, perRow);
      // Five need the room for their words.
      final gap = columns > 4 ? MolyTokens.spaceXs : MolyTokens.spaceSm;
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: MolyTokens.spaceSm + MolyTokens.spaceXs,
        children: [for (final child in children) SizedBox(width: width.floorToDouble(), child: child)],
      );
    },
  );
}
