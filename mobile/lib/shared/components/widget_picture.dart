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
    final chat = _Said(
      says: gestureSays(s, gesture?.kind) ?? statusSays(s, partner.status),
      shared: gesture?.createdAt ?? partner.status?.createdAt,
      until: gesture == null ? _until(context) : null,
      picture: (size) => switch (gesture?.kind) {
        null => MomentPicture(partner.status?.kind, size: size),
        GestureKind.hug => MomentPicture(StatusKind.needHug, size: size),
        GestureKind.freeNow => MomentPicture(StatusKind.freeForCall, size: size),
        GestureKind.busyNow => MomentPicture(StatusKind.busy, size: size),
        _ => MomentIcon('moly', size: size),
      },
    );
    final wide = full && !small;
    final name = look.showName ? partner.nickname : s.appName;
    final area = !full
        ? design.text
        : small
        ? design.text.inflate(10)
        : _roomy(design);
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
        if (small && iPhone && (look.showName && !design.centered || short != null))
          corner(
            Alignment.topLeft,
            _title(look.showName && !design.centered ? partner.nickname : null, 12.5, palette.onWidget, time: short),
          )
        else if (wide) ...[
          if (short != null) corner(_sign(design), _days(short, 13, palette)),
          if (design.centered) corner(Alignment.topLeft, _title(name, 14, palette.onWidget)),
        ],
        if (small && !(full && design.centered))
          Align(
            alignment: Alignment.bottomCenter,
            child: full ? _fullCaption(context, palette, chat) : _caption(context, palette, named: !iPhone),
          )
        else
          Positioned.fromRect(
            rect: Rect.fromLTRB(
              small ? 10 : max(area.left * scale, full ? 14 : 0),
              area.top * scale,
              small ? box(small).width - 10 : min(area.right * scale, box(small).width - (full ? 14 : 0)),
              area.bottom * scale,
            ),
            child: switch ((design.centered, full)) {
              (true, true) when wide => Center(
                child: _row(s, chat, _Panel(palette.onWidget, fill: palette.widget.withValues(alpha: 0.85))),
              ),
              (true, true) => _fullCentered(context, ink, chat),
              (true, false) => _centered(context, ink),
              (false, true) => LayoutBuilder(
                builder: (context, room) => _talk(
                  s,
                  name,
                  chat,
                  ink,
                  _Panel(ink, onPaper: design.ink == _onPaper),
                  room.biggest,
                  centre > design.text.center.dx ? _Tail.right : _Tail.left,
                ),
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
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5,
      children: [
        if (iPhone)
          _title(look.showName ? partner.nickname : s.appName, 13, ink, time: together)
        else
          _Fitting('${look.showName ? partner.nickname : s.appName} ♡', _text(ink, 13, 600)),
        if (design.divider && !iPhone) Container(height: 1, color: ink.withValues(alpha: 0.35)),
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
    // A moment of two lines with its end is higher than some of the paintings' papers.
    return LayoutBuilder(
      builder: (context, box) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: SizedBox(width: box.maxWidth, child: words),
      ),
    );
  }

  /// As far from the edge of the scene, or of the paper, on every side. Same as `roomy` in WidgetCard.swift.
  static Rect _roomy(WidgetDesign design) => switch (design.id) {
    'pink_heart' || 'simple' => const Rect.fromLTWH(70, 86, 800, 676),
    'moonlight' => const Rect.fromLTWH(900, 60, 634, 530),
    'postcard' => const Rect.fromLTWH(778, 113, 700, 595),
    'window_seat' => const Rect.fromLTWH(149, 152, 607, 512),
    'love_letter' => const Rect.fromLTWH(150, 134, 612, 536),
    'storybook' => const Rect.fromLTWH(862, 108, 648, 594),
    'heart_locket' => const Rect.fromLTWH(900, 100, 634, 600),
    _ => const Rect.fromLTWH(100, 580, 1400, 190),
  };

  /// This nearly black ink is only used where the words stand on painted paper.
  static const _onPaper = Color(0xFF292519);

  /// Whose widget this is, Moly's heart, and with [time] how long it has been. A long name makes room for the rest.
  Widget _title(String? name, double size, Color ink, {String? time}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (name != null) ...[Flexible(child: _line(name, size, 700, ink, height: 1)), SizedBox(width: size * 0.2 + 1.5)],
      Transform.rotate(
        angle: 0.17,
        child: Icon(Icons.favorite_rounded, size: size * 0.92, color: _Hearts.on(ink)),
      ),
      if (time != null) ...[SizedBox(width: size * 0.2 + 1.5), _line(time, size, 600, ink, height: 1)],
    ],
  );

  Widget _days(String time, double size, MolyPalette palette) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: size * 0.34,
    children: [
      CustomPaint(size: Size.square(size), painter: _Calendar(_Hearts.on(palette.onWidget), palette.widget)),
      _line(time, size, 700, palette.onWidget, height: 1),
    ],
  );

  Widget _line(String words, double size, int weight, Color ink, {double height = 1.2}) =>
      _Fitting(words, _even(ink, size, weight, height: height));

  /// The same for a time, which changes while one looks.
  Widget _ago(DateTime shared, TextStyle style) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: LiveLabel.ago(shared, style: style),
  );

  /// As high as the letters need, with the same room above and below, so that gaps look alike. Same as `line` in
  /// WidgetCard.swift.
  TextStyle _even(Color ink, double size, int weight, {double height = 1.2}) =>
      _text(ink, size, weight).copyWith(height: height, leadingDistribution: TextLeadingDistribution.even);

  /// Like a chat: whose widget it is, what they say in a bubble that points at them, and a hug to send back. All three
  /// start at the same edge, and the bubble and the button are equally wide. Same numbers as in WidgetCard.swift.
  Widget _talk(Strings s, String name, _Said chat, Color ink, _Panel panel, Size room, _Tail tail) {
    final u = min(1.16, room.height / 117);
    // On a narrow paper the drawing makes room for the words.
    final narrow = min(1.0, room.width / (152 * u));
    final quiet = 11.5 * u * max(0.9, narrow);
    final soft = panel.ink.withValues(alpha: 0.85);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5 * u,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: u),
          child: ConstrainedBox(
            // Where there is most room, a heart in the scene begins before the bubble ends.
            constraints: BoxConstraints(maxWidth: room.width > 155 ? 146 : double.infinity),
            child: _title(name, 21 * u, ink),
          ),
        ),
        CustomPaint(
          key: const ValueKey('widget-says'),
          painter: _Bubble(panel, chat.shared == null ? null : tail, radius: 17 * u),
          child: Container(
            constraints: BoxConstraints(minHeight: 52 * u),
            padding: EdgeInsets.symmetric(horizontal: 10 * u * narrow, vertical: 6 * u),
            child: Row(
              spacing: 8 * u * narrow,
              children: [
                chat.picture(38 * u * narrow),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _line(chat.says, 16.5 * u * max(0.9, narrow), 700, panel.ink, height: 1.15),
                      if (chat.until != null || chat.shared == null)
                        _line(chat.until ?? s.moreNone, quiet, 500, soft, height: 1.15),
                      if (chat.shared case final shared?) _ago(shared, _even(soft, quiet, 500, height: 1.15)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        _hug(s, u, panel, 26 * u),
      ],
    );
  }

  /// The same next to each other, where the partner sits in the middle.
  Widget _row(Strings s, _Said chat, _Panel panel) {
    final style = _even(panel.ink.withValues(alpha: 0.85), 10, 500, height: 1.15);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        CustomPaint(
          key: const ValueKey('widget-says'),
          painter: _Bubble(panel, chat.shared == null ? null : _Tail.up, radius: 15),
          child: Container(
            width: 160,
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: Row(
              spacing: 6,
              children: [
                chat.picture(26),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _line(chat.says, 13.5, 700, panel.ink, height: 1.15),
                      chat.since(style) ?? _Fitting(s.moreNone, style),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 112, child: _hug(s, 0.96, panel, 38)),
      ],
    );
  }

  Widget _hug(Strings s, double u, _Panel panel, double height) => Container(
    key: const ValueKey('widget-hug'),
    height: height,
    padding: EdgeInsets.symmetric(horizontal: 9 * u),
    decoration: ShapeDecoration(
      color: panel.fill,
      shape: StadiumBorder(side: BorderSide(color: panel.rim)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6 * u,
      children: [
        MomentPicture(StatusKind.needHug, size: 23 * u),
        Flexible(child: _line(s.sendHug, 14 * u, 700, panel.link)),
      ],
    ),
  );

  /// A small widget with the partner in the middle.
  Widget _fullCentered(BuildContext context, Color ink, _Said chat) {
    final since = chat.since(_even(ink, 10, 500, height: 1.1));
    if (chat.until != null) {
      // Three lines would run into the edge. The age and the end share one.
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 1,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 5,
            children: [
              chat.picture(17),
              Flexible(child: _line(chat.says, 13, 700, ink)),
            ],
          ),
          ?since,
        ],
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        chat.picture(22),
        Flexible(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [_line(chat.says, 13, 700, ink), ?since],
          ),
        ),
      ],
    );
  }

  Widget _fullCaption(BuildContext context, MolyPalette palette, _Said chat) {
    final second = chat.until ?? (chat.shared == null ? Strings.of(context).moreNone : null);
    final style = _even(palette.onWidget.withValues(alpha: 0.85), 11, 500);
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(8),
      width: double.infinity,
      decoration: BoxDecoration(color: palette.widget.withValues(alpha: 0.93), borderRadius: BorderRadius.circular(18)),
      child: Row(
        spacing: 8,
        children: [
          chat.picture(32),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                _line(chat.says, 14, 700, palette.onWidget),
                if (second != null) _Fitting(second, style),
                if (chat.shared case final shared?) _ago(shared, style),
              ],
            ),
          ),
        ],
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
        _Fitting(
          look.showName && status != null ? '${partner.nickname} · ${statusText(s, status)}' : statusText(s, status),
          _text(ink, 14, 700),
        ),
        if (status != null)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                LiveLabel.ago(status.createdAt, style: _text(ink, 12, 500)),
                if (until != null) Text(' · $until', style: _text(ink, 12, 500)),
              ],
            ),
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
          _Fitting(statusText(s, status), _text(palette.onWidget, 13, 700)),
          if (second != null) _Fitting(second, _text(palette.onWidget, 11, 500)),
          if (status != null) LiveLabel.ago(status.createdAt, style: _text(palette.onWidget, 11, 500)),
        ],
      ),
    );
  }

  TextStyle _text(Color ink, double size, int weight) => MolyTokens.body.copyWith(
    color: ink,
    fontSize: size,
    height: 1.2,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    letterSpacing: 0, // not the one that belongs to the app's font
  );
}

/// What the partner says, or what they sent after that.
class _Said {
  const _Said({required this.says, required this.shared, required this.until, required this.picture});

  final String says;
  final DateTime? shared;
  final String? until;
  final Widget Function(double size) picture;

  /// The age and the end in one line. Null while there is nothing to say.
  Widget? since(TextStyle style) => shared == null
      ? null
      : FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              LiveLabel.ago(shared!, style: style),
              if (until != null) Text(' · $until', style: style),
            ],
          ),
        );
}

/// What the bubble and the button are made of. The scene shines through a little. Same as Panel in WidgetCard.swift.
class _Panel {
  _Panel(this.ink, {Color? fill, bool onPaper = false})
    : _light = ink.computeLuminance() > 0.5,
      _solid = onPaper || fill != null,
      _fill = fill,
      _onPaper = onPaper;

  final Color ink;
  final Color? _fill;
  final bool _light, _solid, _onPaper;

  static Color _white(double alpha) => Colors.white.withValues(alpha: alpha);

  Color get fill =>
      _fill ??
      _white(
        _light
            ? 0.15
            : _onPaper
            ? 0.62
            : 0.5,
      );
  Color get link => _light ? Colors.white : const Color(0xFFB01245);
  Color get line => _light ? _white(0.22) : _Hearts.color.withValues(alpha: 0.24);
  Color get rim => _light
      ? _white(0.45)
      : _solid
      ? _Hearts.color.withValues(alpha: 0.4)
      : _white(0.9);
}

enum _Tail { left, right, up }

/// A speech bubble. Its small tail stands out of it and points at who is talking. Same shape as Bubble in
/// WidgetCard.swift.
class _Bubble extends CustomPainter {
  const _Bubble(this.panel, this.tail, {required this.radius});

  final _Panel panel;
  final _Tail? tail;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    var shape = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(min(radius, size.height / 2))));
    if (tail case final tail?) {
      // Drawn upwards from a point on the edge, and turned to its side.
      final point = Path()
        ..moveTo(-9, 2)
        ..lineTo(-9, 0)
        ..quadraticBezierTo(-1.5, -1.5, 0, -10)
        ..quadraticBezierTo(1.5, -1.5, 9, 0)
        ..lineTo(9, 2)
        ..close();
      final (x, y, turn) = switch (tail) {
        _Tail.up => (size.width * 0.86, 0.0, 0.0),
        _Tail.right => (size.width, size.height * 0.42, pi / 2),
        _Tail.left => (0.0, size.height * 0.42, -pi / 2),
      };
      final placed = point.transform((Matrix4.translationValues(x, y, 0)..rotateZ(turn)).storage);
      shape = Path.combine(PathOperation.union, shape, placed);
    }
    canvas
      ..drawPath(shape, Paint()..color = panel.fill)
      ..drawPath(
        shape,
        Paint()
          ..color = panel.line
          ..style = PaintingStyle.stroke,
      );
  }

  @override
  bool shouldRepaint(_Bubble old) => old.panel.fill != panel.fill || old.tail != tail || old.radius != radius;
}

/// A small calendar, for the days. Same as CalendarSign in WidgetCard.swift.
class _Calendar extends CustomPainter {
  const _Calendar(this.color, this.paper);

  final Color color, paper;

  @override
  void paint(Canvas canvas, Size size) {
    final a = size.width;
    final (sign, holes) = (Paint()..color = color, Paint()..color = paper);
    Rect at(double x, double y, double w, double h) =>
        Rect.fromCenter(center: Offset(x * a, y * a), width: w * a, height: h * a);
    canvas.drawRRect(RRect.fromRectAndRadius(at(0.5, 0.56, 1, 0.88), Radius.circular(0.2 * a)), sign);
    for (final x in [0.275, 0.725]) {
      canvas.drawRRect(RRect.fromRectAndRadius(at(x, 0.08, 0.13, 0.24), Radius.circular(0.065 * a)), sign);
    }
    canvas.drawRect(at(0.5, 0.37, 1, 0.08), holes);
    for (final y in [0.59, 0.83]) {
      for (final x in [0.25, 0.5, 0.75]) {
        canvas.drawCircle(Offset(x * a, y * a), 0.07 * a, holes);
      }
    }
  }

  @override
  bool shouldRepaint(_Calendar old) => old.color != color || old.paper != paper;
}

/// One line that becomes smaller instead of being cut off, down to three fifths, as the phone itself does it. The line
/// keeps its height, so nothing around it moves.
class _Fitting extends StatelessWidget {
  const _Fitting(this.words, this.style);

  final String words;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final whole = TextPainter(
        text: TextSpan(text: words, style: DefaultTextStyle.of(context).style.merge(style)),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      final part = whole.width <= box.maxWidth ? 1.0 : max(0.6, box.maxWidth / whole.width * 0.99);
      final height = whole.height;
      whole.dispose();
      return SizedBox(
        height: height,
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          child: Text(
            words,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(fontSize: style.fontSize! * part),
          ),
        ),
      );
    },
  );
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
          (0.575, 0.76, 0.10, -8),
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
