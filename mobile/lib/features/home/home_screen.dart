import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/platform/widget_bridge.dart';
import '../../core/state/appearance.dart';
import '../../core/state/hearts.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/couple_scene.dart';
import '../../shared/components/how_long.dart';
import '../../shared/components/keep_look.dart';
import '../../shared/components/live_time.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/my_moment.dart';
import '../../shared/components/needs_partner.dart';
import '../../shared/components/room_header.dart';
import '../../shared/components/soft_room.dart';
import '../../shared/components/together.dart';
import '../../shared/components/widget_picture.dart';
import '../hearts/hearts_parts.dart';
import '../hearts/streak_row.dart';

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
    final counts = pair.canCount && !state.previewing;
    final top = MediaQuery.paddingOf(context).top;
    // What the two say stands in their bubbles, or below them where the room is too small for that.
    final spoken = CoupleScene.speaks(
      context,
      Size(MediaQuery.sizeOf(context).width, RoomHeader.heightOn(context) - 1),
    );
    final page = CustomScrollView(
      key: const PageStorageKey('home'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        RoomHeader(
          bar: MolyTopBar(
            canGoBack: false,
            showSettings: true,
            leading: state.phase == Phase.paired && ref.watch(heartsOnProvider)
                ? const BalancePill()
                : counts
                ? null
                : const ConnectButton(),
          ),
          edge: counts && pair.togetherSince == null ? const AddAnniversary() : null,
          builder: (context, pull) => CoupleScene(
            pair: pair,
            closeness: pull,
            behind: pull > 0 ? _RisingHearts(pull) : null,
            above: counts && pair.togetherSince != null ? TogetherSign(pair) : null,
            onPartner: openPartner,
            onMe: openMoments,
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SoftRoom(child: gesture == null ? null : _GestureNote(pair.partner.nickname, gesture)),
                          // One line more or less moves what is below, softly.
                          AnimatedSize(
                            duration: context.feedback * 2,
                            curve: Curves.easeInOutCubic,
                            alignment: Alignment.topCenter,
                            child: Row(
                              textDirection: TextDirection.ltr, // each name below its own character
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
                                  child: _Caption(
                                    s.you,
                                    pair.me.status,
                                    spoken: spoken,
                                    onTap: openMoments,
                                    editable: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          KeepLook(),
                          MyMoment(above: MolyTokens.spaceSm),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: MolyTokens.spaceXs),
                        child: Semantics(
                          header: true,
                          child: Text(
                            pair.me.status == null && pair.partner.status == null ? s.firstMoment : s.shareMoment,
                            style: context.text.titleMedium,
                          ),
                        ),
                      ),
                      _Favorites(pair),
                      Center(
                        child: TextButton(
                          key: const ValueKey('see-all'),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd),
                            minimumSize: const Size(MolyTokens.minTapSize, 40),
                            textStyle: buttonFont(15),
                          ),
                          onPressed: openMoments,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 5,
                            children: [
                              Text(s.seeAll),
                              // As narrow as the arrow itself, so that the two stand in the middle together.
                              const SizedBox(
                                width: 7,
                                height: 22,
                                child: OverflowBox(
                                  maxWidth: 22,
                                  child: Icon(Icons.chevron_right_rounded, key: ValueKey('see-all-arrow'), size: 22),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Not "reply": there are only small gestures behind it, and no chat.
                      MolyButton(
                        s.sendLove(pair.partner.nickname),
                        key: const ValueKey('send-love'),
                        icon: const Icon(Icons.favorite_rounded, size: 21),
                        onPressed: () async => openPartner(),
                      ),
                      const StreakRow(),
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
          const ClockFade(),
        ],
      ),
    );
  }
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
                textStyle: buttonFont(14),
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
                  // In one line, a little smaller where it has to be. Large text gets two.
                  : MediaQuery.textScalerOf(context).scale(1) < 1.3
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      child: LiveLabel.status(status!, style: context.text.bodySmall),
                    )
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

/// What the partner sent. It goes by itself after a while, or with the cross.
class _GestureNote extends ConsumerWidget {
  const _GestureNote(this.name, this.gesture);

  final String name;
  final Gesture gesture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final ink = context.moly.onPostcard;
    return AnimatedSwitcher(
      duration: context.feedback,
      child: Padding(
        key: ValueKey(gesture.id),
        padding: const EdgeInsets.only(bottom: MolyTokens.spaceSm),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.moly.postcard,
            borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
            boxShadow: const [MolyTokens.postcardShadow],
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MolyTokens.spaceMd,
              MolyTokens.spaceSm,
              MolyTokens.spaceSm,
              MolyTokens.spaceSm,
            ),
            child: Row(
              spacing: MolyTokens.spaceSm,
              children: [
                MomentIcon(gesture.kind?.icon ?? 'missing', size: 36),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(receivedText(s, name, gesture.kind), style: context.text.labelLarge!.copyWith(color: ink)),
                      LiveLabel.ago(gesture.createdAt, style: context.text.bodySmall!.copyWith(color: ink)),
                    ],
                  ),
                ),
                SmallButton(
                  key: const ValueKey('put-away'),
                  label: s.gestureHide,
                  color: ink,
                  onPressed: () => ref.read(molyProvider.notifier).putAway(gesture),
                  child: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two rows of moments. This person's own choice comes first, others fill the places that are left.
class _Favorites extends ConsumerStatefulWidget {
  const _Favorites(this.pair);

  final Pair pair;

  @override
  ConsumerState<_Favorites> createState() => _FavoritesState();
}

class _FavoritesState extends ConsumerState<_Favorites> {
  Moment? _sending;

  Future<void> _share(Moment kind) async {
    if (_sending != null) return;
    final running = widget.pair.me.status;
    if (kind.hasEnd && running?.kind == kind && widget.pair.canChangeEnd) return moveEnd(context, ref, running!);
    if (!await mayReplace(context, ref, kind) || !mounted) return;
    var duration = ref.read(appearanceProvider).usual(kind);
    // The other one plans around the end of these, so nobody should have to guess it.
    if (kind.hasEnd) {
      final until = await askHowLong(context, kind, usual: duration);
      if (until == null || !mounted) return;
      duration = minutesUntil(until, ref.read(molyProvider).now);
    }
    setState(() => _sending = kind);
    await attempt(context, ref, () => ref.read(molyProvider.notifier).share(kind, duration: duration));
    if (mounted) setState(() => _sending = null);
  }

  @override
  Widget build(BuildContext context) {
    final offered = widget.pair.kinds;
    final own = ref.watch(ownMomentsProvider);
    final chosen = ref
        .watch(appearanceProvider.select((a) => a.favorites))
        .where((kind) => offered.contains(kind) || own.contains(kind));
    // An older server knows too few moments for a second row. A single one there would look lost.
    final kinds = {
      ...chosen,
      ...offered,
    }.take(offered.length < Appearance.mostFavorites ? 4 : Appearance.mostFavorites);
    return TileGrid(
      children: [
        for (final kind in kinds)
          MomentTile(
            key: ValueKey('share-${kind.id}'),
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
