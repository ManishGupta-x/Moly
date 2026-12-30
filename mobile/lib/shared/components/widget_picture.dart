import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog.g.dart';
import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/platform/widget_bridge.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'live_time.dart';
import 'moments.dart';
import 'moly_character.dart';

/// The home-screen widget as Android and iPhone draw it: the same picture, the same places, the same words.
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final design = Catalog.widgets.firstWhere((d) => d.id == look.design, orElse: () => Catalog.widgets.first);
    final small = size == WidgetSize.small;
    final box = small ? const Size(164, 164) : const Size(344, 172);
    final status = partner.status;
    final what = statusText(s, status);
    return Semantics(
      label: hidden ? s.appName : '${partner.nickname}. $what',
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
              child: hidden ? const Center(child: MomentIcon('moly', size: 84)) : _open(context, design, small),
            ),
          ),
        ),
      ),
    );
  }

  Widget _open(BuildContext context, WidgetDesign design, bool small) {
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
        if (small)
          Align(alignment: Alignment.bottomCenter, child: _caption(context, palette))
        else
          Positioned.fromRect(
            rect: Rect.fromLTWH(
              design.text.left * scale,
              design.text.top * scale,
              design.text.width * scale,
              design.text.height * scale,
            ),
            child: design.centered ? _centered(context, ink) : _beside(context, design, ink),
          ),
      ],
    );
  }

  /// Where the feet are in every character picture, from the top.
  static const _feet = 960 / 1024;

  String? _until(BuildContext context) => partner.status?.kind?.hasEnd ?? false
      ? Strings.of(context).until(clockTime(context, partner.status!.expiresAt))
      : null;

  Widget _beside(BuildContext context, WidgetDesign design, Color ink) {
    final s = Strings.of(context);
    final status = partner.status;
    final until = _until(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5,
      children: [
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

  Widget _caption(BuildContext context, MolyPalette palette) {
    final s = Strings.of(context);
    final status = partner.status;
    final second = _until(context) ?? (look.showName ? partner.nickname : null);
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

/// Shows only what is above a line, where the flowers or the envelope begin.
class _Above extends CustomClipper<Rect> {
  const _Above(this.line);

  final double line;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width, line.clamp(0, size.height));

  @override
  bool shouldReclip(_Above old) => old.line != line;
}
