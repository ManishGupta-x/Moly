import 'package:material_ui/material_ui.dart';

import '../../core/catalog.g.dart';
import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/theme/app_theme.dart';

/// Words for the ids in contracts/catalog.json.
String themeName(Strings s, String id) => switch (id) {
  'blush' => s.themeBlush,
  'lavender' => s.themeLavender,
  'sage' => s.themeSage,
  'midnight' => s.themeMidnight,
  'picnic' => s.themePicnic,
  'cafe' => s.themeCafe,
  'rose' => s.themeRose,
  'starglow' => s.themeStarglow,
  'cherry' => s.themeCherry,
  'ocean' => s.themeOcean,
  'autumn' => s.themeAutumn,
  'winter' => s.themeWinter,
  _ => id,
};

String frameName(Strings s, String id) => switch (id) {
  'paper' => s.framePaper,
  'heart' => s.frameHeart,
  'pearl' => s.framePearl,
  'ribbon' => s.frameRibbon,
  _ => themeName(s, id),
};

String designName(Strings s, String id) => switch (id) {
  'pink_heart' => s.designPinkHeart,
  'moonlight' => s.designMoonlight,
  'bloom' => s.designBloom,
  'postcard' => s.designPostcard,
  'simple' => s.designSimple,
  'window_seat' => s.designWindowSeat,
  'love_letter' => s.designLoveLetter,
  'storybook' => s.designStorybook,
  'heart_locket' => s.designHeartLocket,
  'night_garden' => s.designNightGarden,
  _ => id,
};

/// The ids are older than the names. They stay, because the server and the offers in the shops go by them.
String planName(Strings s, String plan) => switch (plan) {
  'smitten' => s.planSmitten,
  'devoted' => s.planDevoted,
  'evermore' => s.planEvermore,
  _ => s.planFond,
};

String groupName(Strings s, MomentGroup group) => switch (group) {
  MomentGroup.together => s.groupTogether,
  MomentGroup.focus => s.groupFocus,
  MomentGroup.daily => s.groupDaily,
};

String durationName(Strings s, Duration time) =>
    time.inMinutes % 60 == 0 ? s.hours(time.inHours) : s.minutes(time.inMinutes);

/// `30m`, `4h` and `1h 30m`, where many stand in one row.
String durationShort(Strings s, int minutes) => switch ((minutes ~/ 60, minutes % 60)) {
  (0, final rest) => s.minutesShort(rest),
  (final hours, 0) => s.hoursShort(hours),
  (final hours, final rest) => '${s.hoursShort(hours)} ${s.minutesShort(rest)}',
};

/// Something to choose by its picture. Shows a check when chosen, and the plan it belongs to while that is missing.
class PictureChoice extends StatelessWidget {
  const PictureChoice({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.picture,
    this.locked,
    this.namesPlan = true,
    this.aspectRatio = 1,
    this.signBelow = false,
    this.editable = false,
    this.spoken,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget picture;

  /// Puts the check or the lock next to the name, for pictures with words in every corner.
  final bool signBelow;

  /// A small pencil next to the name: a tap changes what is shown.
  final bool editable;

  /// What a screen reader says instead of [label], where the picture tells more than the name.
  final String? spoken;

  /// The plan that includes it, or null when it is open.
  final PlanLevel? locked;

  /// Whether the plan is written below, or only told by the lock and to screen readers.
  final bool namesPlan;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final lock = locked == null ? null : planName(s, locked!.name);
    final marked = selected || lock != null;
    Widget sign(double radius) => CircleAvatar(
      radius: radius,
      backgroundColor: context.moly.fill,
      child: Icon(
        selected ? Icons.check_rounded : Icons.lock_outline_rounded,
        size: radius * 1.27,
        color: context.colors.onPrimary,
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: lock == null ? spoken ?? label : '$label. ${s.includedIn(lock)}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          spacing: 4,
          children: [
            AspectRatio(
              aspectRatio: aspectRatio,
              child: AnimatedContainer(
                duration: context.feedback,
                clipBehavior: Clip.antiAlias,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected ? context.colors.primary : context.colors.onSurface.withValues(alpha: 0.18),
                    width: selected ? 3 : 1,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(borderRadius: BorderRadius.circular(13), child: picture),
                    if (marked && !signBelow)
                      Align(
                        alignment: AlignmentDirectional.topEnd,
                        child: Padding(padding: const EdgeInsets.all(3), child: sign(11)),
                      ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 5,
              children: [
                if (marked && signBelow) sign(8),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: context.text.bodySmall!.copyWith(height: 1.15),
                  ),
                ),
                if (editable && !selected) Icon(Icons.edit_outlined, size: 14, color: context.colors.primary),
              ],
            ),
            if (lock != null && namesPlan)
              Text(
                lock,
                textAlign: TextAlign.center,
                style: context.text.bodySmall!.copyWith(height: 1.1, color: context.colors.primary),
              ),
          ],
        ),
      ),
    );
  }
}
