import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/network/api_client.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/couple_scene.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/needs_partner.dart';
import 'my_moment_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final state = ref.watch(molyProvider);
    final pair = state.pair;
    if (pair == null) return const Scaffold();
    void openPartner() => context.push('/home/partner');
    void openMine() =>
        showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => const MyMomentSheet());
    final gesture = pair.gesture;
    final exploring = state.phase == Phase.exploring;
    final page = Scaffold(
      body: RefreshIndicator(
        onRefresh: ref.read(molyProvider.notifier).refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    children: [
                      // Fades into the page instead of ending in a hard edge.
                      ShaderMask(
                        blendMode: BlendMode.dstIn,
                        shaderCallback: (box) => const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.9, 1],
                          colors: [Colors.black, Colors.transparent],
                        ).createShader(box),
                        child: CoupleScene(pair: pair, onPartner: openPartner, onMe: openMine),
                      ),
                      // Keeps the top bar and the phone's own status icons readable over the picture.
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: MediaQuery.paddingOf(context).top + 72,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: const [0.6, 1],
                                colors: [
                                  context.colors.surface.withValues(alpha: 0.88),
                                  context.colors.surface.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SafeArea(bottom: false, child: MolyTopBar(canGoBack: false, showSettings: true)),
                      if (gesture != null)
                        Positioned(
                          left: MolyTokens.spaceGutter,
                          right: MolyTokens.spaceGutter,
                          top: MediaQuery.paddingOf(context).top + 60,
                          child: _GestureNote(pair.partner.nickname, gesture),
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (exploring) ...[
                          _ExplorePanel(pair.partner.nickname),
                          const SizedBox(height: MolyTokens.spaceSm),
                        ],
                        if (state.offline && state.syncedAt != null) ...[
                          _Banner(Icons.cloud_off_rounded, s.lastUpdated(clockTime(context, state.syncedAt!))),
                          const SizedBox(height: MolyTokens.spaceSm),
                        ],
                        if (pair.paused) ...[
                          _Banner(Icons.pause_circle_outline_rounded, s.pausedBanner),
                          const SizedBox(height: MolyTokens.spaceSm),
                        ],
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: MolyTokens.spaceSm,
                          children: [
                            Expanded(child: _Caption(pair.partner.nickname, pair.partner.status, onTap: openPartner)),
                            Expanded(child: _Caption(s.you, pair.me.status, onTap: openMine, editable: true)),
                          ],
                        ),
                        const SizedBox(height: MolyTokens.spaceMd),
                        MolyButton(
                          pair.partner.status == null
                              ? s.seePartner(pair.partner.nickname)
                              : s.replyTo(pair.partner.nickname),
                          onPressed: () async => openPartner(),
                        ),
                        const SizedBox(height: MolyTokens.spaceLg),
                        Semantics(header: true, child: Text(s.shareMoment, style: context.text.titleMedium)),
                        const SizedBox(height: MolyTokens.spaceSm),
                        _MomentTiles(current: pair.me.status?.kind, enabled: !pair.paused),
                        const SizedBox(height: MolyTokens.spaceXl),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return PopScope(
      canPop: !exploring,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) ref.read(molyProvider.notifier).stopExploring();
      },
      child: page,
    );
  }
}

/// Says that this partner isn't real, shows what one can share, and leads back to inviting someone.
class _ExplorePanel extends ConsumerWidget {
  const _ExplorePanel(this.name);

  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final moly = ref.read(molyProvider.notifier);
    return MolyPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MolyTokens.spaceSm,
        children: [
          Text(s.exploreNote(name), style: context.text.bodySmall),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              TextButton(onPressed: moly.nextSample, child: Text(s.exploreNext)),
              TextButton(onPressed: moly.stopExploring, child: Text(s.inviteTitle)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption(this.name, this.status, {required this.onTap, this.editable = false});

  final String name;
  final Status? status;
  final VoidCallback onTap;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final what = statusText(s, status);
    final when = status == null ? '' : statusTime(context, status!);
    // The bubble above already says what was shared, so this line adds when.
    return Semantics(
      label: s.personSpoken(name, what, when),
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
        child: Padding(
          padding: const EdgeInsets.all(MolyTokens.spaceXs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: MolyTokens.spaceXs,
                children: [
                  Flexible(
                    child: Text(name, style: context.text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  if (editable) Icon(Icons.edit_outlined, size: 16, color: context.colors.primary),
                ],
              ),
              Text(status == null ? what : when, style: context.text.bodySmall),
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
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    key: ValueKey(gesture.id),
    tween: Tween(begin: 0.8, end: 1),
    duration: context.feedback * 2,
    curve: Curves.easeOutBack,
    builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
    child: Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.moly.postcard,
          borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
          boxShadow: const [MolyTokens.postcardShadow],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: MolyTokens.spaceSm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: MolyTokens.spaceSm,
            children: [
              MomentIcon(gesture.kind?.icon ?? 'missing', size: 36),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(receivedText(Strings.of(context), name, gesture.kind), style: context.text.labelLarge),
                    Text(clockTime(context, gesture.createdAt), style: context.text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Five moments in one row, wrapping to three and two when space or large text asks for it.
class _MomentTiles extends ConsumerStatefulWidget {
  const _MomentTiles({required this.current, required this.enabled});

  final StatusKind? current;
  final bool enabled;

  @override
  ConsumerState<_MomentTiles> createState() => _MomentTilesState();
}

class _MomentTilesState extends ConsumerState<_MomentTiles> {
  StatusKind? _sending;

  Future<void> _share(StatusKind kind) async {
    if (_sending != null) return;
    setState(() => _sending = kind);
    try {
      await ref.read(molyProvider.notifier).share(kind);
    } on ApiFailure catch (failure) {
      if (mounted) reportFailure(context, failure, sharing: true);
    } finally {
      if (mounted) setState(() => _sending = null);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final large = MediaQuery.textScalerOf(context).scale(1) > 1.25;
      final perRow = large || box.maxWidth < 320 ? 3 : 5;
      final width = (box.maxWidth - MolyTokens.spaceSm * (perRow - 1)) / perRow;
      return Wrap(
        spacing: MolyTokens.spaceSm,
        runSpacing: MolyTokens.spaceSm,
        alignment: WrapAlignment.center,
        children: [
          for (final kind in StatusKind.values)
            SizedBox(
              width: width.floorToDouble(),
              child: Semantics(
                button: true,
                selected: kind == widget.current,
                enabled: widget.enabled,
                label: kind.label(Strings.of(context)),
                excludeSemantics: true,
                onTap: widget.enabled ? () => _share(kind) : null,
                child: GestureDetector(
                  key: ValueKey('share-${kind.wire}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.enabled ? () => _share(kind) : null,
                  child: Opacity(
                    opacity: widget.enabled ? 1 : 0.45,
                    child: Column(
                      spacing: MolyTokens.spaceXs,
                      children: [
                        AnimatedContainer(
                          duration: context.feedback,
                          height: 64,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: context.colors.secondary,
                            borderRadius: BorderRadius.circular(MolyTokens.radiusButton),
                            border: Border.all(
                              color: kind == widget.current ? context.colors.primary : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: kind == _sending
                              ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5))
                              : MomentIcon(kind.icon, size: 36),
                        ),
                        Text(
                          kind.label(Strings.of(context)),
                          textAlign: TextAlign.center,
                          style: context.text.bodySmall!.copyWith(height: 1.15),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
