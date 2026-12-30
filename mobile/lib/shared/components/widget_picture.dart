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
        ? [if (look.showName && !design.centered) '${partner.nickname} ♡' else if (short != null) '♡', ?short]
        : [if (design.centered && together != null) '♡ ${togetherLine(s, together)}'];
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
        if (tag != null && tag.isNotEmpty)
          Align(
            alignment: Alignment.topLeft,
            child: Container(
              margin: const EdgeInsets.all(9),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: palette.widget.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  // A long name makes room for the time.
                  Flexible(
                    child: Text(
                      tag.first,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _text(palette.onWidget, 12, 700),
                    ),
                  ),
                  for (final time in tag.skip(1)) Text(time, maxLines: 1, style: _text(palette.onWidget, 12, 600)),
                ],
              ),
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
              small ? 8 : max(area.left * scale, full ? 16 : 0),
              area.top * scale,
              small ? box(small).width - 8 : min(area.right * scale, box(small).width - (full ? 14 : 0)),
              area.bottom * scale,
            ),
            child: switch ((design.centered, full)) {
              (true, true) => _fullCentered(context, ink),
              (true, false) => _centered(context, ink),
              (false, true) => _full(context, design, ink, plain, together),
              (false, false) => _beside(context, design, ink, short),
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

  Widget _beside(BuildContext context, WidgetDesign design, Color ink, String? together) {
    final s = Strings.of(context);
    final status = partner.status;
    final until = _until(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5,
      children: [
        Text(
          ['${look.showName ? partner.nickname : s.appName} ♡', ?together].join(' '),
          maxLines: 1,
          style: _text(ink, 13, 600),
        ),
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

  /// Paper has edges. An open scene has more room, a locket none, and in the moonlight a cat sleeps below. Same as
  /// `roomy` in WidgetCard.swift.
  static Rect _roomy(WidgetDesign design) {
    final text = design.text;
    if (design.centered) return Rect.fromLTRB(text.left, text.top - 10, text.right, text.bottom + 10);
    if (design.ink == _onPaper) return Rect.fromLTRB(text.left, text.top - 32, text.right, text.bottom + 32);
    if (design.divider) return Rect.fromLTWH(text.left - 30, 48, text.width + 40, 600);
    if (design.front) return Rect.fromLTRB(text.left, text.top - 24, text.right, text.bottom + 24);
    return Rect.fromLTRB(text.left - 45, text.top - 30, text.right + 110, text.bottom + 30);
  }

  /// This nearly black ink is only used where the words stand on painted paper.
  static const _onPaper = Color(0xFF292519);

  /// Who, what they say with its drawing, and since when.
  Widget _full(BuildContext context, WidgetDesign design, Color ink, bool plain, Together? together) {
    final s = Strings.of(context);
    final status = partner.status;
    final light = ink.computeLuminance() > 0.5;
    final paper = !plain && design.ink == _onPaper;
    final panel = paper ? Colors.transparent : Colors.white.withValues(alpha: light ? 0.14 : 0.5);
    final until = _until(context);
    final more = until ?? statusMore(s, status);
    final name = '${look.showName ? partner.nickname : s.appName} ♡';
    // The iPhone tries what fits. In these designs a line of its own does.
    final below = status == null || _roomy(design).height >= (paper ? 600 : 690);
    Widget one(String words, double size, int weight) =>
        Text(words, maxLines: 1, overflow: TextOverflow.ellipsis, style: _text(ink, size, weight));
    Widget row(Widget sign, Widget words) => Row(
      spacing: 7,
      children: [
        SizedBox(width: 24, child: Center(child: sign)),
        Flexible(child: words),
      ],
    );
    Widget small(IconData sign) => Icon(sign, size: 14, color: light ? const Color(0xFFFFB8D1) : _Hearts.color);
    return Column(
      mainAxisAlignment: design.divider ? MainAxisAlignment.start : MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: design.divider ? 9 : 8,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (together == null || below)
              one(name, paper ? 16 : 20, 700)
            else
              one([name, ?togetherShort(s, together)].join(' '), 15, 700),
            if (together != null && below) one(togetherLine(s, together), paper ? 11.5 : 12.5, 600),
          ],
        ),
        if (design.divider)
          IntrinsicHeight(
            child: Row(
              spacing: 8,
              children: [
                Container(width: 1.5, color: ink.withValues(alpha: 0.4)),
                Expanded(
                  child: Column(
                    spacing: 8,
                    children: [
                      row(MomentPicture(status?.kind, size: 24), one(statusSays(s, status), 15.5, 700)),
                      if (more != null)
                        row(
                          small(until == null ? Icons.favorite_rounded : Icons.hourglass_bottom_rounded),
                          one(more, 13, 500),
                        ),
                      if (status != null)
                        row(small(Icons.schedule_rounded), LiveLabel.ago(status.createdAt, style: _text(ink, 13, 500))),
                    ],
                  ),
                ),
              ],
            ),
          )
        else ...[
          Container(
            padding: paper ? EdgeInsets.zero : const EdgeInsets.fromLTRB(7, 7, 11, 7),
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(17)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 7,
              children: [
                MomentPicture(status?.kind, size: paper ? 32 : 35),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [one(statusSays(s, status), 15, 700), if (more != null) one(more, 12, 500)],
                  ),
                ),
              ],
            ),
          ),
          if (status != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: paper ? ink.withValues(alpha: 0.1) : panel,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 5,
                children: [
                  Icon(Icons.schedule_rounded, size: 11, color: ink),
                  LiveLabel.ago(status.createdAt, style: _text(ink, 11.5, 600)),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _fullCentered(BuildContext context, Color ink) {
    final s = Strings.of(context);
    final status = partner.status;
    final until = _until(context);
    final says = statusSays(s, status);
    final small = size == WidgetSize.small;
    final style = _text(ink, small ? 10 : 12, 500).copyWith(height: small ? 1.1 : null); // up to three lines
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
              Text(
                look.showName && status != null && !small ? '${partner.nickname} · $says' : says,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _text(ink, small ? 13 : 14, 700),
              ),
              if (small && until != null) Text(until, maxLines: 1, style: style),
              if (status != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LiveLabel.ago(status.createdAt, style: style),
                    if (!small && until != null) Text(' · $until', style: style),
                  ],
                ),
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
    final style = _text(palette.onWidget, 11, 500);
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      width: double.infinity,
      decoration: BoxDecoration(color: palette.widget.withValues(alpha: 0.93), borderRadius: BorderRadius.circular(18)),
      child: Row(
        spacing: 7,
        children: [
          MomentPicture(status?.kind, size: 30),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusSays(s, status),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _text(palette.onWidget, 13.5, 700),
                ),
                if (second != null) Text(second, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
                if (status != null) LiveLabel.ago(status.createdAt, style: style),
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

  TextStyle _text(Color ink, double size, int weight) => MolyTokens.body.copyWith(
    color: ink,
    fontSize: size,
    height: 1.2,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    letterSpacing: 0, // not the one that belongs to the app's font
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
