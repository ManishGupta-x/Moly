import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'live_time.dart';
import 'liveliness.dart';
import 'moments.dart';
import 'names.dart';

/// Asks for how long, and always says until when that is. Null when nothing was chosen.
///
/// Before sharing [usual] is chosen already. For something that is shared now, [ends] is when it would be over.
Future<DateTime?> askHowLong(BuildContext context, StatusKind kind, {Duration? usual, DateTime? ends}) =>
    showFade<DateTime>(context, (_) => _HowLong(kind, usual: usual, ends: ends));

class _HowLong extends ConsumerStatefulWidget {
  const _HowLong(this.kind, {this.usual, this.ends});

  final StatusKind kind;
  final Duration? usual;
  final DateTime? ends;

  @override
  ConsumerState<_HowLong> createState() => _HowLongState();
}

class _HowLongState extends ConsumerState<_HowLong> {
  static const _choices = [15, 30, 45, 60, 90, 120];

  /// Around the window, and inside of it.
  static const _edge = 24.0;

  /// Counted from the moment it is confirmed. Null once an exact time was chosen.
  late int? _minutes = widget.usual?.inMinutes;
  late DateTime? _exact = widget.ends;

  DateTime get _now => ref.read(molyProvider).now;

  DateTime _until(DateTime now) => _minutes == null ? _exact! : now.add(Duration(minutes: _minutes!));

  /// The server takes nothing shorter than five minutes, but what is running may end sooner.
  bool get _fits => widget.ends == null
      ? !_until(_now).isBefore(_now.add(shortestMoment))
      : _until(_now) != widget.ends && _until(_now).isAfter(_now);

  Future<void> _pickExact() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_until(_now).toLocal()),
      helpText: Strings.of(context).untilWhen,
    );
    if (time == null || !mounted) return;
    final now = _now.toLocal();
    var until = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    // A quarter past midnight, chosen in the evening, is tomorrow.
    if (!until.isAfter(now)) until = DateTime(now.year, now.month, now.day + 1, time.hour, time.minute);
    setState(() {
      _minutes = null;
      _exact = until;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final usual = widget.usual?.inMinutes;
    final choices = {..._choices, ?usual}.toList()..sort();
    final strong = context.text.titleMedium!.copyWith(fontWeight: FontWeight.w700);
    // Three next to each other, and fewer on a very small phone or with large text.
    final (scaler, width) = (MediaQuery.textScalerOf(context), min(280.0, MediaQuery.widthOf(context) - 4 * _edge));
    final columns = ((width + MolyTokens.spaceSm) / (scaler.scale(56) + 20 + MolyTokens.spaceSm)).floor().clamp(1, 3);
    final buttons = [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(s.cancel, maxLines: 1)),
      FilledButton(
        key: const ValueKey('how-long-done'),
        onPressed: _fits ? () => Navigator.pop(context, _until(_now)) : null,
        child: Text(widget.ends == null ? s.share : s.save, maxLines: 1),
      ),
    ];
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(_edge),
      title: Column(
        children: [
          LivelyThing(sways: true, child: MomentPicture(widget.kind, size: 56)),
          const SizedBox(height: MolyTokens.spaceSm),
          Text(widget.kind.label(s), textAlign: TextAlign.center),
          Text(s.howLong, textAlign: TextAlign.center, style: context.text.bodyMedium),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: MolyTokens.spaceSm,
        children: [
          SizedBox(width: width, child: _grid(s, choices, columns)),
          // What the choice means. Also the way to a time that isn't among them.
          Tooltip(
            message: s.untilWhen,
            excludeFromSemantics: true,
            child: Semantics(
              button: true,
              hint: s.untilWhen,
              child: InkWell(
                key: const ValueKey('until'),
                borderRadius: BorderRadius.circular(MolyTokens.radiusButton),
                onTap: _pickExact,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: MolyTokens.minTapSize),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Flexible(
                          child: LiveLabel(
                            key: ValueKey((_minutes, _exact)),
                            (context, now) => s.until(clockTime(context, _until(now))),
                            lasts: (now) => Duration(seconds: 60 - now.second),
                            style: strong,
                          ),
                        ),
                        Icon(Icons.edit_outlined, size: 16, color: context.colors.primary),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (scaler.scale(1) > 1.3)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: MolyTokens.spaceXs,
            children: buttons.reversed.toList(),
          )
        else
          Row(
            spacing: MolyTokens.spaceSm,
            children: [for (final button in buttons) Expanded(child: button)],
          ),
      ],
    );
  }

  /// All equally wide, so that they stand below each other.
  Widget _grid(Strings s, List<int> choices, int columns) => Column(
    children: [
      for (var first = 0; first < choices.length; first += columns)
        Row(
          spacing: MolyTokens.spaceSm,
          children: [
            for (final minutes in choices.skip(first).take(columns))
              Expanded(
                child: ChoiceChip(
                  key: ValueKey('last-$minutes'),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  label: SizedBox(
                    width: double.infinity,
                    child: Text(
                      durationShort(s, minutes),
                      semanticsLabel: durationName(s, Duration(minutes: minutes)),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                    ),
                  ),
                  selected: _minutes == minutes,
                  onSelected: (_) => setState(() => _minutes = minutes),
                ),
              ),
            for (var i = choices.length; i < first + columns; i++) const Spacer(),
          ],
        ),
    ],
  );
}

/// How long it is until [end], in the whole minutes the server counts in. Never too short for what was promised.
Duration minutesUntil(DateTime end, DateTime now) =>
    Duration(minutes: max(shortestMoment.inMinutes, (end.difference(now).inSeconds / 60).ceil()));
