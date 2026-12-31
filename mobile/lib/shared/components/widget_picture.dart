import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog.g.dart';
import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/platform/widget_bridge.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'live_time.dart';
import 'moments.dart';
import 'moly_character.dart';
import 'together.dart';

/// The home-screen widget as this kind of phone draws it: the same picture, the same places, the same words. The iPhone's
/// is a small chat, with a bubble and a hug to send back. Android's own code (`WidgetContent.kt`) doesn't have that yet.
class WidgetPicture extends ConsumerWidget {
  const WidgetPicture({
    required this.partner,
    required this.look,
    this.size = WidgetSize.medium,
    this.hidden = false,
    super.key,
  });

  final Person partner;
  final WidgetLook look;
  final WidgetSize size;
  final bool hidden;

  static Size box(bool small) => small ? const Size(164, 164) : const Size(344, 172);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final design = Catalog.widgets.firstWhere((d) => d.id == look.design, orElse: () => Catalog.widgets.first);
    final small = size == WidgetSize.small;
    final box = WidgetPicture.box(small);
    // Only the iPhone's own widget counts the days so far, and says what the partner sent.
    final iPhone = Theme.of(context).platform == TargetPlatform.iOS;
    final pair = ref.watch(molyProvider.select((moly) => iPhone ? moly.pair : null));
    final now = ref.read(molyProvider).now;
    final since = pair?.togetherSince;
    final together = since == null ? null : Together(since, now.toLocal());
    final gesture = identical(pair?.partner, partner) ? _said(pair?.gesture, now) : null;
    final what = gestureSays(s, gesture?.kind) ?? statusText(s, partner.status);
    return Semantics(
      label: hidden
          ? s.appName
          : [partner.nickname, what, if (together != null) togetherSpoken(s, together)].join('. '),
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: box.aspectRatio,
        child: FittedBox(
          child: MediaQuery.withNoTextScaling(
            child: Container(
              width: box.width,
              height: box.height,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                color: molyPalettes['blush']!.widget,
                boxShadow: const [MolyTokens.postcardShadow],
              ),
              child: hidden
                  ? const Center(child: MomentIcon('moly', size: 84))
                  : _open(context, design, small, together, gesture),
            ),
          ),
        ),
      ),
    );
  }

  /// For an hour, unless a moment came after it. Same as in WidgetCard.swift.
  Gesture? _said(Gesture? gesture, DateTime now) =>
      gesture?.kind == null ||
          now.difference(gesture!.createdAt) >= const Duration(hours: 1) ||
          (partner.status?.createdAt.isAfter(gesture.createdAt) ?? false)
      ? null
      : gesture;

  Widget _open(BuildContext context, WidgetDesign design, bool small, Together? together, Gesture? gesture) {
    final s = Strings.of(context);
    final iPhone = Theme.of(context).platform == TargetPlatform.iOS;
    final chosen = switch (look.color) {
      WidgetLook.signature => null,
      WidgetLook.matchApp => context.moly.palette,
      WidgetLook.matchMoment =>
        molyPalettes[Catalog.momentPalettes[partner.status?.kind?.wire]] ?? molyPalettes['blush'],
      final id => molyPalettes[id],
    };
    final plain = look.calm || design.flat;
    // A plain background has to choose for itself. White words were made for a dark scene.
    final palette = chosen ?? molyPalettes[design.ink == const Color(0xFFFFFFFF) ? 'midnight' : 'blush']!;
    final ink = plain ? palette.onWidget : design.ink!;
    final scale = small ? 164 / 800 : 344 / 1600;
    final left = small ? -design.smallX * scale : 0.0;
    final (centre, feet, figure) = design.figure;
    final pose = gesture != null
        ? switch (gesture.kind!) {
            GestureKind.freeNow => Pose.awake,
            GestureKind.busyNow => Pose.busy,
            _ => Pose.heartHug,
          }
        : partner.status == null || design.resting == 'heart_hug' && partner.status!.kind == StatusKind.missingYou
        ? Pose.values.firstWhere((p) => p.asset == design.resting)
        : Pose.of(partner.status);

    Widget scene(String layer) => Positioned(
      left: left,
      top: 0,
      width: 1600 * scale,
      height: 800 * scale,
      child: _Recoloured(chosen?.widget, Image.asset('assets/widgets/${design.id}_$layer.webp', fit: BoxFit.fill)),
    );

    final full = iPhone && !look.calm;
    final short = together == null ? null : togetherShort(s, together);
    final chat = _Chat(
      name: look.showName ? partner.nickname : null,
      says: gestureSays(s, gesture?.kind) ?? statusSays(s, partner.status),
      shared: gesture?.createdAt ?? partner.status?.createdAt,
      until: gesture == null ? _until(context) : null,
      ink: ink,
      spoken: palette.onWidget.computeLuminance() > 0.5 ? molyPalettes['blush']!.onWidget : palette.onWidget,
    );
    Widget corner(Alignment where, Widget sign) => Align(
      alignment: where,
      child: Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
        decoration: BoxDecoration(
          color: palette.widget.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(12),
        ),
        child: sign,
      ),
    );
    final area = full ? _roomy(design) : design.text;
    return Stack(
      children: [
        if (plain) Positioned.fill(child: ColoredBox(color: palette.widget)) else scene('back'),
        Positioned(
          left: left + (centre - figure / 2) * scale,
          top: (feet - figure * _feet) * scale,
          width: figure * scale,
          height: figure * scale,
          child: ClipRect(
            clipper: plain ? null : _Above((design.clip - feet + figure * _feet) * scale),
            child: MolyCharacter(look: partner.look, pose: pose),
          ),
        ),
        // Flowers, an envelope or a frame in front of the character.
        if (design.front && !plain) scene('front'),
        if (full && design.flat) const Positioned.fill(child: _Hearts()),
        if (small && iPhone && (look.showName || short != null))
          corner(
            Alignment.topLeft,
            _title(look.showName ? partner.nickname : null, 12.5, palette.onWidget, time: short),
          )
        else if (full && !small) ...[
          if (short != null) corner(_sign(design), _title(null, 12.5, palette.onWidget, time: short)),
          if (design.centered) corner(Alignment.topLeft, chat.heading(0.75, palette.onWidget)),
        ],
        if (small && (iPhone || !design.centered))
          Align(
            alignment: Alignment.bottomCenter,
            child: iPhone ? _bubbleCaption(context, chat, gesture) : _caption(context, palette, named: true),
          )
        else
          Positioned.fromRect(
            rect: Rect.fromLTRB(
              small ? 10 : max(area.left * scale, full ? 18 : 0),
              area.top * scale,
              small ? box(small).width - 10 : min(area.right * scale, box(small).width - (full ? 14 : 0)),
              area.bottom * scale,
            ),
            child: switch ((design.centered, full)) {
              (true, true) => Center(child: chat.row(s)),
              (true, false) => _centered(context, ink),
              (false, true) => chat.column(
                s,
                Size((min(area.right * scale, 330) - max(area.left * scale, 18)), area.height * scale),
                centre > area.center.dx ? _Tail.right : _Tail.left,
              ),
              (false, false) => _beside(context, design, ink, short, iPhone: iPhone),
            },
          ),
      ],
    );
  }

  /// The corner for how long the two have been together, where it covers neither a face nor any words.
  static Alignment _sign(WidgetDesign design) => switch (design.id) {
    'pink_heart' || 'simple' || 'window_seat' => Alignment.bottomRight,
    'love_letter' || 'bloom' || 'night_garden' => Alignment.topRight,
    _ => Alignment.topLeft,
  };

  /// Where the feet are in every character picture, from the top.
  static const _feet = 960 / 1024;

  String? _until(BuildContext context) => partner.status?.kind?.hasEnd ?? false
      ? Strings.of(context).until(clockTime(context, partner.status!.expiresAt))
      : null;

  Widget _beside(BuildContext context, WidgetDesign design, Color ink, String? together, {required bool iPhone}) {
    final s = Strings.of(context);
    final status = partner.status;
    final until = _until(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5,
      children: [
        if (iPhone)
          _title(look.showName ? partner.nickname : s.appName, 13, ink, time: together)
        else
          Text('${look.showName ? partner.nickname : s.appName} ♡', maxLines: 1, style: _text(ink, 13, 600)),
        if (design.divider) Container(height: 1, color: ink.withValues(alpha: 0.35)),
        Text(statusText(s, status), maxLines: 2, overflow: TextOverflow.ellipsis, style: _text(ink, 19, 700)),
        if (until != null) Text(until, maxLines: 1, style: _text(ink, 13, 500)),
        if (status != null)
          DecoratedBox(
            decoration: BoxDecoration(color: ink.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              child: LiveLabel.ago(status.createdAt, style: _text(ink, 12, 600)),
            ),
          ),
      ],
    );
  }

  /// As far from the edge of the scene, or of the paper, on every side. Same as `roomy` in WidgetCard.swift.
  static Rect _roomy(WidgetDesign design) => switch (design.id) {
    'pink_heart' || 'simple' => const Rect.fromLTWH(100, 84, 780, 632),
    'moonlight' => const Rect.fromLTWH(900, 84, 600, 520),
    'postcard' => const Rect.fromLTWH(778, 113, 669, 595),
    'window_seat' => const Rect.fromLTWH(149, 172, 607, 474),
    'love_letter' => const Rect.fromLTWH(150, 150, 612, 500),
    'storybook' => const Rect.fromLTWH(862, 130, 606, 540),
    'heart_locket' => const Rect.fromLTWH(900, 100, 600, 600),
    _ => const Rect.fromLTWH(100, 580, 1400, 190),
  };

  /// The bubble of a small widget, below who says it.
  Widget _bubbleCaption(BuildContext context, _Chat chat, Gesture? gesture) {
    final s = Strings.of(context);
    final second = chat.until ?? (chat.shared == null ? s.moreNone : null);
    final style = _even(chat.spoken.withValues(alpha: 0.85), 11, 500);
    return Padding(
      padding: const EdgeInsets.all(10),
      child: CustomPaint(
        painter: _Bubble(look.calm || chat.shared == null ? null : _Tail.up, radius: 17, at: 0.5),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          child: Row(
            spacing: 7,
            children: [
              if (!look.calm)
                switch (gesture?.kind) {
                  null => MomentPicture(partner.status?.kind, size: 30),
                  GestureKind.hug => const MomentPicture(StatusKind.needHug, size: 30),
                  GestureKind.freeNow => const MomentPicture(StatusKind.freeForCall, size: 30),
                  GestureKind.busyNow => const MomentPicture(StatusKind.busy, size: 30),
                  _ => const MomentIcon('moly', size: 30),
                },
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _line(chat.says, 14, 700, chat.spoken),
                    if (second != null) Text(second, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
                    if (chat.shared case final shared?) LiveLabel.ago(shared, style: style),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _centered(BuildContext context, Color ink) {
    final s = Strings.of(context);
    final status = partner.status;
    final until = _until(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          look.showName && status != null ? '${partner.nickname} · ${statusText(s, status)}' : statusText(s, status),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _text(ink, 14, 700),
        ),
        if (status != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LiveLabel.ago(status.createdAt, style: _text(ink, 12, 500)),
              if (until != null) Text(' · $until', style: _text(ink, 12, 500)),
            ],
          ),
      ],
    );
  }

  Widget _caption(BuildContext context, MolyPalette palette, {required bool named}) {
    final s = Strings.of(context);
    final status = partner.status;
    final second = _until(context) ?? (look.showName && named ? partner.nickname : null);
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      width: double.infinity,
      decoration: BoxDecoration(color: palette.widget.withValues(alpha: 0.93), borderRadius: BorderRadius.circular(18)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            statusText(s, status),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _text(palette.onWidget, 13, 700),
          ),
          if (second != null)
            Text(second, maxLines: 1, overflow: TextOverflow.ellipsis, style: _text(palette.onWidget, 11, 500)),
          if (status != null) LiveLabel.ago(status.createdAt, style: _text(palette.onWidget, 11, 500)),
        ],
      ),
    );
  }
}

TextStyle _text(Color ink, double size, int weight) => MolyTokens.body.copyWith(
  color: ink,
  fontSize: size,
  height: 1.2,
  fontWeight: FontWeight.values[weight ~/ 100 - 1],
  letterSpacing: 0, // not the one that belongs to the app's font
);

/// As high as the letters need, with the same room above and below, so that gaps look alike. Same as `line` in
/// WidgetCard.swift.
TextStyle _even(Color ink, double size, int weight, {double height = 1.2}) =>
    _text(ink, size, weight).copyWith(height: height, leadingDistribution: TextLeadingDistribution.even);

Widget _line(String words, double size, int weight, Color ink, {double height = 1.2}) => Text(
  words,
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  style: _even(ink, size, weight, height: height),
);

/// Moly's heart, next to words of the same size.
Widget _heart(double size, Color ink) => Transform.rotate(
  angle: 0.17,
  child: Icon(Icons.favorite_rounded, size: size * 0.92, color: _Hearts.on(ink)),
);

/// Whose widget this is, and with [time] how long it has been. A long name makes room for the rest.
Widget _title(String? name, double size, Color ink, {String? time}) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: size * 0.2 + 1.5,
  children: [
    if (name != null) Flexible(child: _line(name, size, 700, ink, height: 1)),
    _heart(size, ink),
    if (time != null) _line(time, size, 600, ink, height: 1),
  ],
);

/// Like a chat: who, what they say in a bubble that points at them, and a hug to send back. All three start at the same
/// edge, and the bubble and the button are equally wide, whatever is said. Same numbers as in WidgetCard.swift.
class _Chat {
  const _Chat({
    required this.name,
    required this.says,
    required this.shared,
    required this.until,
    required this.ink,
    required this.spoken,
  });

  final String? name;
  final String says;
  final DateTime? shared;
  final String? until;

  /// On the scene, and in the bubble.
  final Color ink;
  final Color spoken;

  Widget column(Strings s, Size room, _Tail tail) {
    final u = min(1.12, room.height / 111);
    final width = min(room.width, 150 * u);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: (shared == null ? 12 : 8) * u,
      children: [
        if (shared == null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3 * u,
            children: [
              _line(name == null ? s.appName : s.youAnd(name!), 21 * u, 700, ink, height: 1.1),
              _line(says, 13.5 * u, 500, ink.withValues(alpha: 0.85)),
            ],
          )
        else ...[
          Padding(
            padding: EdgeInsets.only(left: 5 * u),
            child: heading(u, ink),
          ),
          SizedBox(width: width, child: _bubble(u, tail)),
        ],
        SizedBox(width: width, child: _button(s, u)),
      ],
    );
  }

  /// Next to each other, where the partner sits in the middle.
  Widget row(Strings s) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: [
      SizedBox(width: 128, child: _bubble(0.88, shared == null ? null : _Tail.up)),
      SizedBox(width: 128, child: _button(s, 1)),
    ],
  );

  Widget heading(double u, Color ink) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 5 * u,
    children: [
      _heart(17 * u, ink),
      Flexible(child: _line(name ?? 'Moly', 17 * u, 700, ink, height: 1)),
      if (shared case final shared?) ...[
        _line('·', 13 * u, 500, ink.withValues(alpha: 0.85), height: 1),
        LiveLabel.brief(shared, style: _even(ink.withValues(alpha: 0.85), 13 * u, 500, height: 1)),
      ],
    ],
  );

  Widget _bubble(double u, _Tail? tail) => CustomPaint(
    key: const ValueKey('widget-says'),
    painter: _Bubble(tail, radius: 18 * u, at: 0.84),
    child: Container(
      constraints: BoxConstraints(minHeight: 41 * u),
      padding: EdgeInsets.symmetric(horizontal: 11 * u, vertical: 4 * u),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _fit(_line(says, (until == null ? 18.5 : 16) * u, 700, spoken, height: 1.1)),
          if (until case final until?) _fit(_line(until, 11.5 * u, 500, spoken.withValues(alpha: 0.85), height: 1.1)),
        ],
      ),
    ),
  );

  Widget _button(Strings s, double u) => Container(
    key: const ValueKey('widget-hug'),
    constraints: BoxConstraints(minHeight: 36 * u),
    padding: EdgeInsets.only(left: 7 * u, right: 11 * u),
    decoration: ShapeDecoration(
      shape: const StadiumBorder(),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [roseTop, roseBottom],
      ),
      shadows: [BoxShadow(color: roseBottom.withValues(alpha: 0.25), blurRadius: 5, offset: const Offset(0, 1.5))],
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 5 * u,
      children: [
        MomentPicture(StatusKind.needHug, size: 29 * u),
        Flexible(child: _fit(_line(s.sendHug, 15 * u, 700, Colors.white))),
      ],
    ),
  );

  static Widget _fit(Widget words) => FittedBox(fit: BoxFit.scaleDown, child: words);
}

enum _Tail { left, right, up }

/// A speech bubble. Its tail stands out of it and points at who is talking. Same shape as Bubble in WidgetCard.swift.
class _Bubble extends CustomPainter {
  const _Bubble(this.tail, {required this.radius, required this.at});

  final _Tail? tail;
  final double radius;

  /// Where a tail that points up stands, from the left.
  final double at;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, height: h) = size;
    final body = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(min(radius, h / 2))));
    final point = Path();
    if (tail == _Tail.up) {
      final x = width * at;
      point
        ..moveTo(x - 9, 4)
        ..quadraticBezierTo(x - 1, -1, x + 2, -9)
        ..quadraticBezierTo(x + 3, -1, x + 7, 4)
        ..close();
    } else if (tail != null) {
      double x(double out) => tail == _Tail.right ? width + out * h : -out * h;
      point
        ..moveTo(x(-0.12), 0.36 * h)
        ..quadraticBezierTo(x(0.02), 0.76 * h, x(0.28), 0.80 * h)
        ..quadraticBezierTo(x(0), 0.90 * h, x(-0.30), 0.86 * h)
        ..close();
    }
    final all = Path.combine(PathOperation.union, body, point);
    canvas
      ..drawPath(
        all.shift(const Offset(0, 1.5)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.1)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      )
      ..drawPath(all, Paint()..color = Colors.white.withValues(alpha: 0.96));
  }

  @override
  bool shouldRepaint(_Bubble old) => old.tail != tail || old.radius != radius || old.at != at;
}

/// Keeps how light every spot of a painting is and gives it the hue of [color]. Like [BlendMode.color], which would also
/// fill the see-through parts, but a little livelier: most widget colours are so pale that a painting would turn
/// grey. Android and iPhone use these numbers too.
class _Recoloured extends StatelessWidget {
  const _Recoloured(this.color, this.child);

  final Color? color;
  final Widget child;

  /// Added to how far apart the strongest and the weakest of red, green and blue are. Pale colours gain the most.
  static const _livelier = 0.1;

  @override
  Widget build(BuildContext context) {
    if (color == null) return child;
    final Color(:r, :g, :b) = color!;
    final light = 0.3 * r + 0.59 * g + 0.11 * b;
    final lively = 1 + _livelier / max(0.05, max(r, max(g, b)) - min(r, min(g, b)));
    return ColorFiltered(
      colorFilter: ColorFilter.matrix([
        for (final channel in [r, g, b]) ...[0.3, 0.59, 0.11, 0, (channel - light) * lively * 255],
        0, 0, 0, 1, 0, //
      ]),
      child: child,
    );
  }
}

/// A few quiet hearts, so that a plain background isn't empty.
class _Hearts extends StatelessWidget {
  const _Hearts();

  static const color = Color(0xFFD9597D);

  /// Next to words of this colour.
  static Color on(Color ink) => ink.computeLuminance() > 0.5 ? const Color(0xFFFFB8D1) : color;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Stack(
      children: [
        for (final (x, y, side, turn) in const [
          (0.52, 0.17, 0.15, -14),
          (0.60, 0.42, 0.09, 12),
          (0.95, 0.14, 0.12, 16),
          (0.47, 0.86, 0.10, -8),
          (0.955, 0.84, 0.08, -16),
        ])
          Positioned(
            left: (x - side * box.maxHeight / box.maxWidth / 2) * box.maxWidth,
            top: (y - side / 2) * box.maxHeight,
            child: Transform.rotate(
              angle: turn * pi / 180,
              child: Icon(Icons.favorite_rounded, size: side * box.maxHeight, color: color.withValues(alpha: 0.28)),
            ),
          ),
      ],
    ),
  );
}

/// Shows only what is above a line, where the flowers or the envelope begin.
class _Above extends CustomClipper<Rect> {
  const _Above(this.line);

  final double line;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width, line.clamp(0, size.height));

  @override
  bool shouldReclip(_Above old) => old.line != line;
}
