import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/platform/widget_bridge.dart';
import '../../core/state/appearance.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/couple_scene.dart';
import '../../shared/components/keep_look.dart';
import '../../shared/components/live_time.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/my_moment.dart';
import '../../shared/components/needs_partner.dart';
import '../../shared/components/widget_picture.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final state = ref.watch(molyProvider);
    final pair = state.pair;
    if (pair == null) return const Scaffold();
    void openPartner() => context.push('/home/partner');
    void openMoments() => context.push('/moments');
    final gesture = pair.gesture;
    final screen = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    // Under two fifths of the screen. On a short one the picture shrinks before any words do.
    final scene = top + min(screen.height * 0.36, min(screen.width, 560) * 1.05).clamp(190.0, 460.0);
    // What the two say stands in their bubbles, or below them where the room is too small for that.
    final spoken = CoupleScene.speaks(context, Size(screen.width, scene - 1));
    final page = CustomScrollView(
      key: const PageStorageKey('home'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPersistentHeader(
          delegate: _StretchingRoom(
            height: scene,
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
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 1),
                      child: CoupleScene(
                        pair: pair,
                        closeness: pull,
                        behind: pull > 0 ? _RisingHearts(pull) : null,
                        onPartner: openPartner,
                        onMe: openMoments,
                      ),
                    ),
                  ),
                ),
                // Keeps the top bar and the phone's own status icons readable over the picture.
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: top + 68, // ends above the bubbles
                  child: IgnorePointer(child: DecoratedBox(decoration: _fade(context, 0.9, from: 0.2))),
                ),
                const SafeArea(
                  bottom: false,
                  child: MolyTopBar(canGoBack: false, showSettings: true, leading: ConnectButton()),
                ),
              ],
            ),
          ),
        ),
        SliverSafeArea(
          top: false,
          sliver: SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: MolyTokens.spaceSm,
                    children: [
                      if (state.offline && state.syncedAt != null)
                        _Banner(Icons.cloud_off_rounded, s.lastUpdated(clockTime(context, state.syncedAt!))),
                      if (pair.paused) _Banner(Icons.pause_circle_outline_rounded, s.pausedBanner),
                      if (gesture != null) _GestureNote(pair.partner.nickname, gesture),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: MolyTokens.spaceSm,
                        children: [
                          Expanded(
                            child: _Caption(
                              pair.partner.nickname,
                              pair.partner.status,
                              spoken: spoken,
                              onTap: openPartner,
                            ),
                          ),
                          Expanded(
                            child: _Caption(s.you, pair.me.status, spoken: spoken, onTap: openMoments, editable: true),
                          ),
                        ],
                      ),
                      const SizedBox(height: MolyTokens.spaceXs),
                      MolyButton(
                        pair.partner.status == null
                            ? s.seePartner(pair.partner.nickname)
                            : s.replyTo(pair.partner.nickname),
                        icon: const Icon(Icons.reply_rounded, size: 24),
                        onPressed: () async => openPartner(),
                      ),
                      const KeepLook(),
                      if (pair.me.status != null) const MyMoment(),
                      Padding(
                        padding: const EdgeInsets.only(top: MolyTokens.spaceXs),
                        child: Row(
                          children: [
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  pair.me.status == null && pair.partner.status == null ? s.firstMoment : s.shareMoment,
                                  style: context.text.titleMedium,
                                ),
                              ),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(MolyTokens.minTapSize, 40),
                                textStyle: context.text.labelMedium!.copyWith(fontSize: 15),
                              ),
                              onPressed: openMoments,
                              child: Text(s.seeAll),
                            ),
                          ],
                        ),
                      ),
                      _Favorites(pair),
                      if (state.previewing) _SamplePanel(pair.partner.nickname),
                      MolyHeading(s.tabWidgets, body: s.widgetHint(pair.partner.nickname)),
                      _WidgetTeaser(pair.partner),
                      MolyHeading(s.personalizeTitle, body: s.personalizeHint),
                      const _RoomTeaser(),
                      const _EndOfPage(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
    return Scaffold(
      body: Stack(
        children: [
          // A preview has nothing to ask a server for.
          state.previewing
              ? page
              : RefreshIndicator(onRefresh: ref.read(molyProvider.notifier).refresh, edgeOffset: top, child: page),
          // The phone's clock stays readable while words scroll away under it.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: top + 24,
            child: IgnorePointer(child: DecoratedBox(decoration: _fade(context, 0.9, from: 0.45))),
          ),
        ],
      ),
    );
  }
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

/// The room at the top of the page. Pulled down past the top it grows instead of leaving an empty gap.
class _StretchingRoom extends SliverPersistentHeaderDelegate {
  const _StretchingRoom({required this.height, required this.builder});

  final double height;

  /// Gets how far the room is pulled, from 0 to 1. Always 0 for people who asked their phone for less motion: for them
  /// the room only grows.
  final Widget Function(BuildContext context, double pull) builder;

  static const _full = 140.0;

  @override
  double get minExtent => height;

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
  bool shouldRebuild(_StretchingRoom old) => true;
}

/// Hearts that climb from behind the two while the room is pulled, and sink back when it is let go.
class _RisingHearts extends StatelessWidget {
  const _RisingHearts(this.pull);

  final double pull;

  /// Where each one ends, sideways and upwards from between the two faces, its size, and when it sets off.
  static const _hearts = [
    (x: 0.02, y: 0.84, size: 0.22, from: 0.05),
    (x: -0.36, y: 0.98, size: 0.13, from: 0.15),
    (x: 0.38, y: 1.02, size: 0.15, from: 0.22),
    (x: -0.14, y: 1.24, size: 0.11, from: 0.32),
    (x: 0.2, y: 1.38, size: 0.09, from: 0.42),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final unit = min(box.maxWidth * 0.5, 230.0); // about the size of one person
      return Stack(
        children: [
          for (final heart in _hearts)
            if (((pull - heart.from) / (1 - heart.from)).clamp(0.0, 1.0) case final way when way > 0)
              Positioned(
                left: box.maxWidth / 2 + unit * (heart.x * way + 0.03 * sin(way * 2 * pi) - heart.size / 2),
                bottom: unit * (0.6 + (heart.y - 0.1) * way),
                width: unit * heart.size,
                child: Transform.rotate(
                  angle: heart.x * way * 0.8,
                  child: Transform.scale(
                    scale: 0.4 + 0.6 * way,
                    child: Image.asset(
                      'assets/images/icon_moly.webp',
                      opacity: AlwaysStoppedAnimation(min(1, way * 4)),
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
        ],
      );
    },
  );
}

/// The last bit of space. What waits below it only comes into view when the page is pulled up past its end: two hearts
/// that meet and become one.
class _EndOfPage extends StatelessWidget {
  const _EndOfPage();

  static const _full = 110.0;

  @override
  Widget build(BuildContext context) {
    final page = Scrollable.of(context).position;
    final still = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      height: MolyTokens.spaceLg,
      child: AnimatedBuilder(
        animation: page,
        builder: (context, _) {
          final pulled = page.hasContentDimensions ? page.pixels - page.maxScrollExtent : 0.0;
          if (pulled <= 0) return const SizedBox();
          final pull = Curves.easeOut.transform(min(1, pulled / _full));
          Widget heart(double side) => Transform.translate(
            offset: Offset(still ? 0 : side * 64 * (1 - pull), 0),
            child: Transform.rotate(
              angle: still ? 0 : side * 0.35 * (1 - pull),
              child: Transform.scale(
                scale: 0.55 + 0.45 * pull,
                child: const MomentIcon('moly', size: 40, key: ValueKey('end-heart')),
              ),
            ),
          );
          return ExcludeSemantics(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: MolyTokens.spaceLg,
                  child: Opacity(
                    opacity: pull,
                    child: Column(
                      spacing: MolyTokens.spaceXs,
                      children: [
                        Stack(children: [heart(-1), heart(1)]),
                        Text(Strings.of(context).tagline, style: context.text.bodySmall),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Says that this partner isn't real and shows what one can share.
class _SamplePanel extends ConsumerWidget {
  const _SamplePanel(this.name);

  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: MolyTokens.spaceLg),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: MolyTokens.spaceSm,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.previewWith(name), style: context.text.labelMedium!.copyWith(fontWeight: FontWeight.w600)),
                Text(s.previewNote, style: context.text.labelSmall!.copyWith(fontWeight: FontWeight.w400)),
              ],
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: context.colors.secondary,
                minimumSize: const Size(MolyTokens.minTapSize, 36), // what can be tapped is larger
                textStyle: context.text.labelMedium!.copyWith(fontWeight: FontWeight.w600),
                padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd),
              ),
              onPressed: ref.read(molyProvider.notifier).nextSample,
              icon: const Icon(Icons.shuffle_rounded, size: 17),
              label: Text(s.previewNext),
            ),
          ],
        ),
      ],
    );
  }
}

class _Caption extends ConsumerWidget {
  const _Caption(this.name, this.status, {required this.spoken, required this.onTap, this.editable = false});

  final String name;
  final Status? status;

  /// The bubble above already says what is shared.
  final bool spoken;
  final VoidCallback onTap;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final what = statusText(s, status);
    return Semantics(
      label: s.personSpoken(
        name,
        what,
        status == null ? '' : statusTime(context, status!, ref.read(molyProvider).now, spoken: true),
      ),
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
        child: Padding(
          padding: const EdgeInsets.all(MolyTokens.spaceXs),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: MolyTokens.spaceXs,
                children: [
                  Flexible(
                    child: Text(name, style: context.text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  if (editable) Icon(Icons.edit_outlined, size: 16, color: context.colors.primary),
                ],
              ),
              if (status != null && !spoken) Text(what, style: context.text.labelLarge, textAlign: TextAlign.center),
              status == null
                  ? Text(s.nothingYet, style: context.text.bodySmall, textAlign: TextAlign.center)
                  : LiveLabel.status(status!, style: context.text.bodySmall, align: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => MolyPanel(
    child: Row(
      spacing: MolyTokens.spaceSm,
      children: [
        Icon(icon, size: 20, color: context.colors.primary),
        Expanded(child: Text(text, style: context.text.bodySmall)),
      ],
    ),
  );
}

class _GestureNote extends StatelessWidget {
  const _GestureNote(this.name, this.gesture);

  final String name;
  final Gesture gesture;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: context.feedback,
    child: DecoratedBox(
      key: ValueKey(gesture.id),
      decoration: BoxDecoration(
        color: context.moly.postcard,
        borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
        boxShadow: const [MolyTokens.postcardShadow],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: MolyTokens.spaceSm),
        child: Row(
          spacing: MolyTokens.spaceSm,
          children: [
            MomentIcon(gesture.kind?.icon ?? 'missing', size: 36),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    receivedText(Strings.of(context), name, gesture.kind),
                    style: context.text.labelLarge!.copyWith(color: context.moly.onPostcard),
                  ),
                  LiveLabel.ago(
                    gesture.createdAt,
                    style: context.text.bodySmall!.copyWith(color: context.moly.onPostcard),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Two rows of moments. The first is this person's own choice, the second continues with the others.
class _Favorites extends ConsumerStatefulWidget {
  const _Favorites(this.pair);

  final Pair pair;

  @override
  ConsumerState<_Favorites> createState() => _FavoritesState();
}

class _FavoritesState extends ConsumerState<_Favorites> {
  StatusKind? _sending;

  Future<void> _share(StatusKind kind) async {
    if (_sending != null) return;
    // How long a meeting lasts is different every time.
    if (kind == StatusKind.inMeeting) {
      await context.push('/moments?kind=${kind.wire}');
      return;
    }
    if (!await mayReplace(context, ref, kind) || !mounted) return;
    setState(() => _sending = kind);
    final duration = ref.read(appearanceProvider).usual(kind);
    await attempt(context, ref, () => ref.read(molyProvider.notifier).share(kind, duration: duration));
    if (mounted) setState(() => _sending = null);
  }

  @override
  Widget build(BuildContext context) {
    final offered = widget.pair.kinds;
    final chosen = ref.watch(appearanceProvider.select((a) => a.favorites)).where(offered.contains);
    // An older server knows too few moments for a second row. A single one there would look lost.
    final kinds = {...chosen, ...offered}.take(offered.length < 8 ? 4 : 8);
    return TileGrid(
      children: [
        for (final kind in kinds)
          MomentTile(
            key: ValueKey('share-${kind.wire}'),
            kind: kind,
            label: kind.action(Strings.of(context)),
            selected: kind == widget.pair.me.status?.kind,
            busy: kind == _sending,
            onTap: widget.pair.paused ? null : () => _share(kind),
          ),
      ],
    );
  }
}

class _WidgetTeaser extends ConsumerWidget {
  const _WidgetTeaser(this.partner);

  final Person partner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final placed = ref.watch(placedWidgetsProvider).value ?? const [];
    final first = placed.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MolyTokens.spaceMd,
      children: [
        GestureDetector(
          onTap: () => context.go('/widgets'),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: WidgetPicture(partner: partner, look: first?.look ?? const WidgetLook()),
            ),
          ),
        ),
        MolyButton.soft(
          first == null ? s.widgetAdd : s.widgetCustomize,
          key: const ValueKey('to-widgets'),
          onPressed: () async => context.go('/widgets'),
        ),
      ],
    );
  }
}

/// A look into another room, as an invitation to change this one.
class _RoomTeaser extends ConsumerWidget {
  const _RoomTeaser();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = ref.watch(styleProvider).roomAt(MediaQuery.platformBrightnessOf(context), DateTime.now());
    final others = const ['lavender', 'sage', 'midnight', 'blush'].where((id) => id != room).take(3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MolyTokens.spaceMd,
      children: [
        GestureDetector(
          onTap: () => context.go('/personalize'),
          child: Row(
            spacing: MolyTokens.spaceSm,
            children: [
              for (final id in others)
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(MolyTokens.radiusButton),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Image.asset(
                        'assets/images/room_$id.webp',
                        fit: BoxFit.cover,
                        cacheWidth: 360,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        MolyButton.soft(
          Strings.of(context).personalizeOpen,
          key: const ValueKey('to-personalize'),
          onPressed: () async => context.go('/personalize'),
        ),
      ],
    );
  }
}
