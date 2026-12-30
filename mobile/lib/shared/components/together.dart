import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker, CupertinoDatePickerMode;
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextThemeData, CupertinoTheme, CupertinoThemeData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'live_time.dart';
import 'moly_character.dart';
import 'moments.dart';
import 'needs_partner.dart';

/// `268d`, `2y 2d`, and `2y` on the day itself. Null on the first day, which has no number yet.
String? togetherShort(Strings s, Together time) => switch ((time.years, time.days)) {
  (0, 0) => null,
  (0, final days) => s.daysShort(days),
  (final years, 0) => s.yearsShort(years),
  (final years, final days) => s.yearsDaysShort(years, days),
};

/// One line for a widget: `268d together`.
String togetherLine(Strings s, Together time) => switch (togetherShort(s, time)) {
  null => s.togetherSinceToday,
  final short => s.togetherTime(short),
};

/// Two lines for the app, the second one larger: `Together for`, `268 days`.
(String, String) togetherLines(Strings s, Together time) => switch ((time.years, time.days)) {
  (0, 0) => (s.togetherSince, s.today),
  (0, final days) => (s.togetherFor, s.days(days)),
  (final years, 0) => (s.anniversaryToday, s.years(years)),
  (final years, final days) => (s.togetherFor, s.yearsDaysShort(years, days)),
};

/// The same in whole words, for people who listen.
String togetherSpoken(Strings s, Together time) => switch ((time.years, time.days)) {
  (0, 0) => s.togetherSinceToday,
  (0, final days) => '${s.togetherFor} ${s.days(days)}',
  (final years, 0) => '${s.anniversaryToday}. ${s.togetherFor} ${s.years(years)}',
  (final years, final days) => '${s.togetherFor} ${s.years(years)}, ${s.days(days)}',
};

/// Both faces and how long they have been together. Before anyone has entered the day, it asks for it.
class TogetherPill extends ConsumerWidget {
  const TogetherPill(this.pair, {super.key});

  final Pair pair;

  /// What it needs above the two, with some air.
  static const height = 66.0;

  /// Whether it has a place in the room. With large text it belongs on the page below.
  static bool inRoom(BuildContext context) => MediaQuery.textScalerOf(context).scale(1) < 1.3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final since = pair.togetherSince;
    // By day and by night it is light, like the bubbles below it.
    final ink = context.moly.onPostcard;
    Together time(DateTime now) => Together(since!, now.toLocal());
    Duration untilMidnight(DateTime now) {
      final today = now.toLocal();
      return DateTime(today.year, today.month, today.day + 1).difference(today);
    }

    final words = since == null
        ? Text(
            s.anniversaryAdd,
            style: context.text.labelLarge!.copyWith(color: ink, fontWeight: FontWeight.w600),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LiveLabel(
                (_, now) => togetherLines(s, time(now)).$1,
                lasts: untilMidnight,
                style: context.text.bodySmall!.copyWith(color: ink, height: 1.2),
              ),
              LiveLabel(
                (_, now) => '${togetherLines(s, time(now)).$2} ♡',
                lasts: untilMidnight,
                style: context.text.titleMedium!.copyWith(color: ink, fontWeight: FontWeight.w700, height: 1.2),
              ),
            ],
          );
    void open() => changeAnniversary(context, ref);
    return Semantics(
      button: true,
      label: since == null ? s.anniversaryAdd : togetherSpoken(s, time(ref.read(molyProvider).now)),
      hint: since == null ? null : s.anniversaryChange,
      excludeSemantics: true,
      onTap: open,
      child: Material(
        color: Color.lerp(context.moly.postcard, Colors.white, 0.6)!.withValues(alpha: 0.94),
        elevation: 0,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('together'),
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(5, 5, 10, 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Faces(pair, size: 40),
                const SizedBox(width: 10),
                Flexible(child: words),
                const SizedBox(width: 4),
                Icon(
                  since == null ? Icons.add_rounded : Icons.chevron_right_rounded,
                  size: 22,
                  color: context.colors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The partner, a heart and me, in the order in which the two sit in their room.
class _Faces extends StatelessWidget {
  const _Faces(this.pair, {required this.size});

  final Pair pair;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: size * 0.08,
    children: [
      MolyAvatar(look: pair.partner.look, size: size, close: true),
      MomentIcon('moly', size: size * 0.5),
      MolyAvatar(look: pair.me.look, size: size, close: true),
    ],
  );
}

/// Asks for the day, and tells both phones.
Future<void> changeAnniversary(BuildContext context, WidgetRef ref) async {
  final s = Strings.of(context);
  final state = ref.read(molyProvider);
  final pair = state.pair;
  if (pair == null) return;
  final chosen = await showFade<({DateTime? day})>(
    context,
    (_) => _AnniversaryDialog(pair, today: dayOf(state.now.toLocal())),
  );
  if (chosen == null || chosen.day == pair.togetherSince || !context.mounted) return;
  await attempt(
    context,
    ref,
    () => ref.read(molyProvider.notifier).setAnniversary(chosen.day),
    done: chosen.day == null ? s.anniversaryRemoved : s.anniversarySaved(pair.partner.nickname),
  );
}

class _AnniversaryDialog extends StatefulWidget {
  const _AnniversaryDialog(this.pair, {required this.today});

  final Pair pair;
  final DateTime today;

  @override
  State<_AnniversaryDialog> createState() => _AnniversaryDialogState();
}

class _AnniversaryDialogState extends State<_AnniversaryDialog> {
  late final DateTime? _before = widget.pair.togetherSince;

  /// Where the other one lives it may already be tomorrow. The wheel ends today.
  late DateTime _day = _before == null || _before.isAfter(widget.today) ? widget.today : _before;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final (first, second) = togetherLines(s, Together(_day, widget.today));
    DateTime local(DateTime day) => DateTime(day.year, day.month, day.day);
    return AlertDialog(
      scrollable: true,
      title: Column(
        spacing: MolyTokens.spaceSm,
        children: [
          _Faces(widget.pair, size: 56),
          Text(s.anniversaryTitle, textAlign: TextAlign.center),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(s.anniversaryBody(widget.pair.partner.nickname), textAlign: TextAlign.center),
          SizedBox(
            width: 320,
            height: 168,
            // The wheel has its own size, and rows that don't grow.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: context.colors.brightness,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: context.text.bodyLarge!.copyWith(
                      color: context.colors.onSurface,
                      fontSize: 19,
                    ),
                  ),
                ),
                child: CupertinoDatePicker(
                  key: const ValueKey('anniversary-wheel'),
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: local(_day),
                  minimumYear: 1950,
                  maximumDate: local(widget.today),
                  maximumYear: widget.today.year,
                  onDateTimeChanged: (day) => setState(() => _day = dayOf(day)),
                ),
              ),
            ),
          ),
          Text(
            '$first $second ♡',
            key: const ValueKey('anniversary-preview'),
            textAlign: TextAlign.center,
            style: context.text.titleMedium!.copyWith(color: context.colors.primary, fontWeight: FontWeight.w700),
          ),
        ],
      ),
      actions: [
        if (_before != null)
          TextButton(
            key: const ValueKey('anniversary-remove'),
            onPressed: () => Navigator.pop(context, (day: null)),
            child: Text(s.remove),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, (day: _day)), child: Text(s.save)),
      ],
    );
  }
}
