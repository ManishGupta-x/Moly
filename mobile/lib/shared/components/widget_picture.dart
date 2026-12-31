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
/// is fuller, with a bubble and the drawing of the moment. Android's own code (`WidgetContent.kt`) doesn't have that yet.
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
    final status = partner.status;
    final what = statusText(s, status);
    final since = ref.watch(molyProvider.select((moly) => moly.pair?.togetherSince));
    // Only the iPhone's own widget can count so far.
    final together = since == null || Theme.of(context).platform != TargetPlatform.iOS
        ? null
        : Together(since, ref.read(molyProvider).now.toLocal());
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
                  : _open(context, design, small, together),
            ),
          ),
        ),
      ),
    );
  }

  Widget _open(BuildContext context, WidgetDesign design, bool small, Together? together) {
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
    final pose =
        partner.status == null || design.resting == 'heart_hug' && partner.status!.kind == StatusKind.missingYou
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
    // In the corner, where a widget has no other place for it.
    final tag = !iPhone
        ? null
        : small
        ? (name: look.showName && !design.centered ? partner.nickname : null, time: short)
        : (name: null, time: design.centered && full ? short : null);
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
        if (tag != null && (tag.name != null || tag.time != null))
          Align(
            alignment: Alignment.topLeft,
            child: Container(
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
              decoration: BoxDecoration(
                color: palette.widget.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _title(tag.name, 12.5, palette.onWidget, time: tag.time),
            ),
          ),
        if (small && !(full && design.centered))
          Align(
            alignment: Alignment.bottomCenter,
            child: full ? _fullCaption(context, palette) : _caption(context, palette, named: !iPhone),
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
              (true, true) => _fullCentered(context, ink),
              (true, false) => _centered(context, ink),
              (false, true) => _full(context, design, ink, short),
              (false, false) => _beside(context, design, ink, short, iPhone: iPhone),
            },
          ),
      ],
    );
  }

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
    'pink_heart' || 'simple' => const Rect.fromLTWH(100, 84, 780, 632),
    'moonlight' => const Rect.fromLTWH(900, 84, 600, 520),
    'postcard' => const Rect.fromLTWH(778, 113, 669, 595),
    'window_seat' => const Rect.fromLTWH(149, 172, 607, 474),
    'love_letter' => const Rect.fromLTWH(150, 150, 612, 500),
    'storybook' => const Rect.fromLTWH(862, 130, 606, 540),
    'heart_locket' => const Rect.fromLTWH(900, 100, 600, 600),
    _ => Rect.fromLTRB(design.text.left, design.text.top - 10, design.text.right, design.text.bottom + 10),
  };

  /// This nearly black ink is only used where the words stand on painted paper.
  static const _onPaper = Color(0xFF292519);

  /// Whose widget this is, Moly's heart, and with [time] how long it has been. A long name makes room for the rest.
  Widget _title(String? name, double size, Color ink, {String? time, double? timeSize}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (name != null) ...[Flexible(child: _line(name, size, 700, ink, height: 1)), SizedBox(width: size * 0.2 + 1.5)],
      Transform.rotate(
        angle: 0.17,
        child: Icon(Icons.favorite_rounded, size: size * 0.92, color: _Hearts.on(ink)),
      ),
      if (time != null) ...[SizedBox(width: size * 0.2 + 1.5), _line(time, timeSize ?? size, 600, ink, height: 1)],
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

  /// Whose widget it is, and below it one box with what they say and since when, all words in one column. Same numbers as
  /// in WidgetCard.swift.
  Widget _full(BuildContext context, WidgetDesign design, Color ink, String? together) {
    final s = Strings.of(context);
    final status = partner.status;
    final light = ink.computeLuminance() > 0.5;
    final soft = ink.withValues(alpha: 0.85);
    final wide = design.id == 'pink_heart' || design.id == 'simple';
    final quiet = wide ? 12.5 : 11.5;
    final gap = wide ? 9.0 : 7.0;
    final until = _until(context);
    Widget row(Widget sign, Widget words) => Row(
      spacing: gap,
      children: [
        SizedBox(width: 28, child: Center(child: sign)),
        Flexible(child: words),
      ],
    );
    Widget sign(IconData icon) => Icon(icon, size: 16, color: _Hearts.on(ink));
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        ConstrainedBox(
          // Where there is most room, a heart in the scene begins before the box ends.
          constraints: BoxConstraints(maxWidth: wide ? 138 : double.infinity),
          child: _title(
            look.showName ? partner.nickname : s.appName,
            wide ? 22 : 19,
            ink,
            time: together,
            timeSize: wide ? 14 : 13,
          ),
        ),
        if (design.divider)
          Container(
            padding: EdgeInsets.only(left: gap),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(width: 1.5, color: ink.withValues(alpha: 0.4))),
            ),
            child: Column(
              spacing: 6,
              children: [
                row(MomentPicture(status?.kind, size: 28), _line(statusSays(s, status), 17, 700, ink)),
                if (until != null) row(sign(Icons.hourglass_bottom_rounded), _line(until, 13, 500, ink)),
                if (status != null)
                  row(sign(Icons.schedule_rounded), _ago(status.createdAt, _even(ink, 13, 500)))
                else
                  row(sign(Icons.favorite_rounded), _line(s.moreNone, 13, 500, ink)),
              ],
            ),
          )
        else
          Container(
            key: const ValueKey('widget-says'),
            padding: EdgeInsets.all(wide ? 10 : 8),
            decoration: BoxDecoration(
              color: light
                  ? Colors.white.withValues(alpha: 0.14)
                  : design.ink == _onPaper
                  ? ink.withValues(alpha: 0.07)
                  : Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(wide ? 18 : 14),
            ),
            child: Row(
              spacing: gap,
              children: [
                MomentPicture(status?.kind, size: wide ? 46 : 34),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      _line(statusSays(s, status), wide ? 17 : 15, 700, ink),
                      if (until != null || status == null) _line(until ?? s.moreNone, quiet, 500, soft),
                      if (status != null) _ago(status.createdAt, _even(soft, quiet, 500)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _fullCentered(BuildContext context, Color ink) {
    final s = Strings.of(context);
    final status = partner.status;
    final until = _until(context);
    final says = statusSays(s, status);
    final small = size == WidgetSize.small;
    final style = _even(ink, small ? 10 : 12, 500, height: small ? 1.1 : 1.2);
    final since = status == null
        ? null
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                LiveLabel.ago(status.createdAt, style: style),
                if (until != null) Text(' · $until', style: style),
              ],
            ),
          );
    if (small && until != null) {
      // Three lines would run into the edge. The age and the end share one.
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 1,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 5,
            children: [
              MomentPicture(status?.kind, size: 17),
              Flexible(child: _line(says, 13, 700, ink)),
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
        MomentPicture(status?.kind, size: small ? 22 : 30),
        Flexible(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _line(
                look.showName && status != null && !small ? '${partner.nickname} · $says' : says,
                small ? 13 : 14,
                700,
                ink,
              ),
              ?since,
            ],
          ),
        ),
      ],
    );
  }

  Widget _fullCaption(BuildContext context, MolyPalette palette) {
    final s = Strings.of(context);
    final status = partner.status;
    final second = _until(context) ?? (status == null ? s.moreNone : null);
    final style = _even(palette.onWidget.withValues(alpha: 0.85), 11, 500);
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(8),
      width: double.infinity,
      decoration: BoxDecoration(color: palette.widget.withValues(alpha: 0.93), borderRadius: BorderRadius.circular(18)),
      child: Row(
        spacing: 8,
        children: [
          MomentPicture(status?.kind, size: 32),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                _line(statusSays(s, status), 14, 700, palette.onWidget),
                if (second != null) _Fitting(second, style),
                if (status != null) _ago(status.createdAt, style),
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
