import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker, CupertinoDatePickerMode, CupertinoIcons;
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextThemeData, CupertinoTheme, CupertinoThemeData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';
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

/// The same in whole words, for people who listen.
String togetherSpoken(Strings s, Together time) => switch ((time.years, time.days)) {
  (0, 0) => s.togetherSinceToday,
  (0, final days) => '${s.togetherFor} ${s.days(days)}',
  (final years, 0) => '${s.anniversaryToday}. ${s.togetherFor} ${s.years(years)}',
  (final years, final days) => '${s.togetherFor} ${s.years(years)}, ${s.days(days)}',
};

/// A little heart and how long the two have been together, small enough for the place above and between their heads. A tap changes the day.
class TogetherSign extends ConsumerWidget {
  const TogetherSign(this.pair, {super.key});

  final Pair pair;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final since = pair.togetherSince;
    if (since == null) return const SizedBox.shrink();
    void open() => changeAnniversary(context, ref);
    Together time(DateTime now) => Together(since, now.toLocal());
    final today = time(ref.read(molyProvider).now);
    // No box around it, only a soft light, so that it can be read in every room.
    final light = [
      for (final blur in const [3.0, 9.0]) Shadow(color: context.colors.surface, blurRadius: blur),
    ];
    return Semantics(
      button: true,
      label: togetherSpoken(s, today),
      hint: s.anniversaryChange,
      excludeSemantics: true,
      onTap: open,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3, // it stands in a picture
        child: GestureDetector(
          key: const ValueKey('together'),
          behavior: HitTestBehavior.opaque,
          onTap: open,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 1,
              children: [
                Transform.rotate(
                  angle: 0.17, // like the one in the name
                  child: VividIcon(
                    today.years > 0 && today.days == 0 ? Icons.cake_rounded : Icons.favorite_rounded,
                    size: 17,
                    color: context.moly.heart,
                    shadows: light,
                  ),
                ),
                LiveLabel(
                  (_, now) => togetherShort(s, time(now)) ?? s.today,
                  lasts: (now) {
                    final day = now.toLocal();
                    return DateTime(day.year, day.month, day.day + 1).difference(day);
                  },
                  style: buttonFont(12.5).copyWith(color: context.colors.onSurface, shadows: light),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Before anyone has entered the day.
class AddAnniversary extends ConsumerWidget {
  const AddAnniversary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: TextButton.icon(
      key: const ValueKey('together'),
      style: TextButton.styleFrom(
        backgroundColor: context.colors.secondary,
        minimumSize: const Size(0, 30), // what can be tapped is larger
        padding: const EdgeInsetsDirectional.only(start: 8, end: 12),
        textStyle: buttonFont(12),
        iconSize: 16,
      ),
      onPressed: () => changeAnniversary(context, ref),
      icon: const Icon(Icons.add_rounded),
      label: Transform.translate(offset: const Offset(-3, 0), child: Text(Strings.of(context).anniversaryAdd)),
    ),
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
    final time = Together(_day, widget.today);
    DateTime local(DateTime day) => DateTime(day.year, day.month, day.day);
    return AlertDialog(
      scrollable: true,
      title: Column(
        spacing: MolyTokens.spaceSm,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              MolyAvatar(look: widget.pair.partner.look, size: 56, close: true),
              const MomentIcon('moly', size: 28),
              MolyAvatar(look: widget.pair.me.look, size: 56, close: true),
            ],
          ),
          Text(s.anniversaryTitle, textAlign: TextAlign.center),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
          Semantics(
            label: togetherSpoken(s, time),
            excludeSemantics: true,
            child: Row(
              key: const ValueKey('anniversary-preview'),
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                VividIcon(Icons.favorite_rounded, size: 20, color: context.moly.heart),
                Text(
                  togetherShort(s, time) ?? s.today,
                  style: context.text.titleMedium!.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
      actionsAlignment: _before == null ? MainAxisAlignment.end : MainAxisAlignment.spaceBetween,
      actions: [
        if (_before != null)
          IconButton(
            onPressed: () => Navigator.pop(context, (day: null)),
            tooltip: s.remove,
            icon: const Icon(CupertinoIcons.trash, size: 23), // Material's looks like a jar
          ),
        // Side by side, and below each other only for very large text.
        OverflowBar(
          spacing: MolyTokens.spaceXs,
          overflowAlignment: OverflowBarAlignment.end,
          children: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
            FilledButton(onPressed: () => Navigator.pop(context, (day: _day)), child: Text(s.save)),
          ],
        ),
      ],
    );
  }
}
