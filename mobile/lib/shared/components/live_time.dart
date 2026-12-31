import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/moly_controller.dart';
import 'moments.dart';
import 'names.dart';

/// `10s ago`, `2 mins ago`. Counts from when something was shared, never from when this phone heard about it.
String agoText(Strings s, DateTime shared, DateTime now, {bool spoken = false}) {
  final passed = now.difference(shared);
  if (passed < const Duration(seconds: 5)) return s.agoNow; // also when a clock is slightly behind
  if (passed < const Duration(minutes: 1)) {
    return spoken ? s.agoSecondsSpoken(passed.inSeconds) : s.agoSeconds(passed.inSeconds);
  }
  if (passed < const Duration(hours: 1)) {
    return spoken ? s.agoMinutesSpoken(passed.inMinutes) : s.agoMinutes(passed.inMinutes);
  }
  if (passed < const Duration(days: 1)) {
    return spoken ? s.agoHoursSpoken(passed.inHours) : s.agoHours(passed.inHours);
  }
  final (then, today) = (shared.toLocal(), now.toLocal());
  final days = DateUtils.dateOnly(today).difference(DateUtils.dateOnly(then)).inHours / 24;
  return days.round() == 1 ? s.agoYesterday : DateFormat.MMMd(s.localeName).format(then);
}

/// How long [agoText] stays true.
Duration agoLasts(DateTime shared, DateTime now) {
  final passed = now.difference(shared);
  if (passed < const Duration(seconds: 5)) return const Duration(seconds: 5) - passed;
  final unit = passed < const Duration(minutes: 1)
      ? const Duration(seconds: 1)
      : passed < const Duration(hours: 1)
      ? const Duration(minutes: 1)
      : const Duration(hours: 1);
  return Duration(microseconds: unit.inMicroseconds - passed.inMicroseconds % unit.inMicroseconds);
}

/// `24:18`, and `2 hours 5 min` for longer ones, or `2h 5m` where there is little room. Never below zero.
String leftText(Strings s, DateTime end, DateTime now, {bool short = false}) {
  final seconds = end.difference(now).inMilliseconds <= 0 ? 0 : (end.difference(now).inMilliseconds / 1000).ceil();
  if (seconds < 3600) return '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}';
  if (short) return durationShort(s, seconds ~/ 60);
  final (hours, minutes) = (seconds ~/ 3600, seconds % 3600 ~/ 60);
  return minutes == 0 ? s.hours(hours) : '${s.hours(hours)} ${s.minutes(minutes)}';
}

Duration leftLasts(DateTime end, DateTime now) {
  final left = end.difference(now);
  if (left <= Duration.zero) return const Duration(days: 1);
  final unit = left <= const Duration(hours: 1) ? Duration.microsecondsPerSecond : Duration.microsecondsPerMinute;
  final rest = left.inMicroseconds % unit;
  return Duration(microseconds: rest == 0 ? unit : rest);
}

/// When a moment was shared, and until when if the partner plans around it.
String statusTime(BuildContext context, Status status, DateTime now, {bool spoken = false}) {
  final s = Strings.of(context);
  final ago = agoText(s, status.createdAt, now, spoken: spoken);
  if (!(status.kind?.hasEnd ?? false)) return ago;
  final until = s.until(clockTime(context, status.expiresAt));
  // Where both don't fit in one line, the second one begins with "Until". Large text needs every place to break at.
  final whole = !spoken && MediaQuery.textScalerOf(context).scale(1) < 1.3;
  return '$ago · ${whole ? until.replaceAll(' ', '\u00A0') : until}';
}

/// A line that is always right without redrawing anything around it. It sleeps until its words change, and
/// stops while its page is covered or the app is in the background.
class LiveLabel extends ConsumerStatefulWidget {
  const LiveLabel(this.text, {required this.lasts, this.style, this.align, super.key});

  LiveLabel.ago(DateTime shared, {TextStyle? style, Key? key})
    : this(
        (context, now) => agoText(Strings.of(context), shared, now),
        lasts: (now) => agoLasts(shared, now),
        style: style,
        key: key,
      );

  LiveLabel.status(Status status, {TextStyle? style, TextAlign? align, Key? key})
    : this(
        (context, now) => statusTime(context, status, now),
        lasts: (now) => agoLasts(status.createdAt, now),
        style: style,
        align: align,
        key: key,
      );

  LiveLabel.left(DateTime end, {TextStyle? style, Key? key})
    : this(
        (context, now) => Strings.of(context).timeLeft(leftText(Strings.of(context), end, now, short: true)),
        lasts: (now) => leftLasts(end, now),
        style: style,
        key: key,
      );

  final String Function(BuildContext context, DateTime now) text;
  final Duration Function(DateTime now) lasts;
  final TextStyle? style;
  final TextAlign? align;

  @override
  ConsumerState<LiveLabel> createState() => _LiveLabelState();
}

class _LiveLabelState extends ConsumerState<LiveLabel> {
  Timer? _timer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _timer?.cancel(),
      onShow: () {
        if (mounted) setState(() {}); // time went on meanwhile
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(molyProvider.select((state) => state.serverAhead));
    final now = ref.read(molyProvider).now;
    _timer?.cancel();
    if (TickerMode.valuesOf(context).enabled) {
      _timer = Timer(widget.lasts(now) + const Duration(milliseconds: 20), () {
        if (mounted) setState(() {});
      });
    }
    return Text(widget.text(context, now), style: widget.style, textAlign: widget.align);
  }
}
