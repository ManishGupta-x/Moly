import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'moly_page.dart';
import 'needs_partner.dart';

/// The room at the top of a tab. It fades into the page below, and pulled down it grows instead of leaving a gap.
class RoomHeader extends StatelessWidget {
  const RoomHeader({
    required this.builder,
    this.bar = const MolyTopBar(canGoBack: false, showSettings: true, leading: ConnectButton()),
    this.stays = false,
    this.edge,
    super.key,
  });

  final Widget bar;

  /// Small, in the middle of the lower edge, where the room has already faded out.
  final Widget? edge;

  /// Becomes lower while the page is scrolled, and then stays, for something that has to be seen all the time. Only
  /// where the screen is high enough for both.
  final bool stays;

  /// What is in the room. Gets how far it is pulled, from 0 to 1. Always 0 for people who asked their phone for less
  /// motion: for them the room only grows.
  final Widget Function(BuildContext context, double pull) builder;

  static bool _roomy(BuildContext context) => MediaQuery.sizeOf(context).height > 640;

  /// Under two fifths of the screen. On a short one the picture shrinks before any words do.
  static double heightOn(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return MediaQuery.paddingOf(context).top +
        min(screen.height * 0.36, min(screen.width, 560) * 1.05).clamp(190.0, 460.0);
  }

  @override
  Widget build(BuildContext context) => SliverPersistentHeader(
    pinned: stays && _roomy(context),
    delegate: _Stretching(
      height: heightOn(context),
      least: stays && _roomy(context) ? MediaQuery.paddingOf(context).top + 178 : null,
      builder: (context, pull) => Stack(
        children: [
          // Fades into the page instead of ending in a hard edge.
          Positioned.fill(
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (box) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.9, 0.99],
                colors: [Colors.black, Colors.transparent],
              ).createShader(box),
              // The picture ends just before its fade does. Otherwise its last row of pixels shows as a thin line.
              child: Padding(padding: const EdgeInsets.only(bottom: 1), child: builder(context, pull)),
            ),
          ),
          // Keeps the top bar and the phone's own status icons readable over the picture.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: MediaQuery.paddingOf(context).top + 68, // ends above the bubbles
            child: IgnorePointer(child: DecoratedBox(decoration: _fade(context, 0.9, from: 0.2))),
          ),
          SafeArea(bottom: false, child: bar),
          if (edge case final edge?) Positioned(left: 0, right: 0, bottom: 0, child: Center(child: edge)),
        ],
      ),
    ),
  );
}

/// For the top of a page with a [RoomHeader]: the phone's clock stays readable while words scroll away under it.
class ClockFade extends StatelessWidget {
  const ClockFade({super.key});

  @override
  Widget build(BuildContext context) => Positioned(
    left: 0,
    right: 0,
    top: 0,
    height: MediaQuery.paddingOf(context).top + 4, // the bar below the clock keeps its own colors
    child: IgnorePointer(child: DecoratedBox(decoration: _fade(context, 0.9, from: 0.45))),
  );
}

BoxDecoration _fade(BuildContext context, double strength, {required double from}) => BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [from, 1],
    colors: [
      context.moly.glow.withValues(alpha: strength),
      context.moly.glow.withValues(alpha: 0),
    ],
  ),
);

class _Stretching extends SliverPersistentHeaderDelegate {
  const _Stretching({required this.height, required this.builder, this.least});

  final double height;
  final double? least;
  final Widget Function(BuildContext context, double pull) builder;

  static const _full = 140.0;

  @override
  double get minExtent => min(least ?? height, height);

  @override
  double get maxExtent => height;

  @override
  OverScrollHeaderStretchConfiguration get stretchConfiguration => OverScrollHeaderStretchConfiguration();

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => LayoutBuilder(
    builder: (context, box) {
      final pull = MediaQuery.disableAnimationsOf(context) ? 0.0 : ((box.maxHeight - height) / _full).clamp(0.0, 1.0);
      return SizedBox.expand(child: builder(context, Curves.easeOut.transform(pull)));
    },
  );

  @override
  bool shouldRebuild(_Stretching old) => true;
}
