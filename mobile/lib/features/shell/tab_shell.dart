import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/hearts.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../hearts/daily_greeting.dart';
import '../home/notice_ask.dart';
import 'tab_sign.dart';

/// The places of a paired or curious person: three, and the shop where there are Hearts.
class TabShell extends ConsumerWidget {
  const TabShell(this.tabs, {super.key});

  final StatefulNavigationShell tabs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final previewing = ref.watch(molyProvider.select((state) => state.previewing));
    // The shop closes again when a server turns out to have no Hearts. Its place among the tabs stays.
    final hearts = ref.watch(heartsOnProvider);
    final shop = hearts && (ref.watch(heartsProvider.select((known) => known != null)) || previewing);
    final shown = [
      (0, TabSign.home, s.tabHome),
      (1, TabSign.widgets, s.tabWidgets),
      if (shop) (2, TabSign.shop, s.tabShop),
      (hearts ? 3 : 2, TabSign.personalize, s.tabPersonalize),
    ];
    final here = tabs.currentIndex;
    return PopScope(
      canPop: here == 0 && !previewing,
      onPopInvokedWithResult: (popped, _) {
        if (popped) return;
        here == 0 ? ref.read(molyProvider.notifier).leavePreview() : tabs.goBranch(0);
      },
      child: Scaffold(
        extendBody: true, // pages pass behind the floating bar
        body: NoticeAsk(
          atHome: here == 0,
          child: DailyGreeting(atHome: here == 0, child: tabs),
        ),
        bottomNavigationBar: SlidingTabs(
          here: max(0, shown.indexWhere((tab) => tab.$1 == here)),
          onChoose: (tab) => tabs.goBranch(shown[tab].$1, initialLocation: shown[tab].$1 == here),
          tabs: [for (final (_, sign, name) in shown) (sign, name)],
        ),
      ),
    );
  }
}

/// A floating bar. Its highlight slides to the chosen tab, and follows a finger that is drawn along the bar.
class SlidingTabs extends StatefulWidget {
  const SlidingTabs({required this.here, required this.tabs, required this.onChoose, super.key});

  final int here;
  final List<(TabSign, String)> tabs;
  final ValueChanged<int> onChoose;

  @override
  State<SlidingTabs> createState() => _SlidingTabsState();
}

class _SlidingTabsState extends State<SlidingTabs> {
  static const _height = 68.0, _inset = 5.0;

  /// Where the finger holds the highlight, counted in tabs. After letting go it waits there for the page to change.
  double? _held;
  bool _dragging = false;

  @override
  void didUpdateWidget(SlidingTabs old) {
    super.didUpdateWidget(old);
    if (!_dragging) _held = null;
  }

  void _letGo() {
    final tab = _held!.round();
    setState(() {
      _dragging = false;
      _held = tab == widget.here ? null : tab.toDouble();
    });
    if (tab != widget.here) widget.onChoose(tab);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = context.moly.palette.dark;
    final at = _held ?? widget.here.toDouble();
    final slide = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _dragging
        ? const Duration(milliseconds: 90)
        : const Duration(milliseconds: 380);
    final edge = MediaQuery.viewPaddingOf(context).bottom;
    final away = awayFromButtons(context);
    // The thin line for swiping may come a little closer.
    final below = away > 0 ? edge + away : max(12.0, edge - 6);
    return DecoratedBox(
      // Words that pass behind the bar fade out instead of showing below it.
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.2],
          colors: [colors.surface.withValues(alpha: 0), colors.surface],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, 8, 18, below),
        child: Center(
          heightFactor: 1,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            height: _height,
            decoration: ShapeDecoration(
              color: dark ? colors.secondary : Color.lerp(colors.secondary, Colors.white, 0.6),
              shape: const StadiumBorder(),
              shadows: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 18, offset: const Offset(0, 6)),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                final width = (box.maxWidth - 2 * _inset) / widget.tabs.length;
                final mirrored = Directionality.of(context) == TextDirection.rtl;
                double under(double x) =>
                    (((mirrored ? box.maxWidth - x : x) - _inset) / width - 0.5).clamp(0.0, widget.tabs.length - 1.0);
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onHorizontalDragUpdate: (drag) => setState(() {
                    _dragging = true;
                    _held = under(drag.localPosition.dx);
                  }),
                  onHorizontalDragEnd: (_) => _dragging ? _letGo() : null,
                  onHorizontalDragCancel: () => _dragging ? _letGo() : null,
                  child: Stack(
                    children: [
                      AnimatedPositionedDirectional(
                        key: const ValueKey('highlight'),
                        duration: slide,
                        curve: Curves.easeOutCubic,
                        start: _inset + at * width,
                        width: width,
                        top: _inset,
                        bottom: _inset,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: dark
                                ? colors.primary.withValues(alpha: 0.18)
                                : Color.lerp(colors.secondary, context.moly.glow, 0.5),
                            shape: const StadiumBorder(),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: _inset),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (i, (sign, label)) in widget.tabs.indexed)
                              Expanded(
                                child: _Tab(sign, label, chosen: i == at.round(), onTap: () => widget.onChoose(i)),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab(this.sign, this.label, {required this.chosen, required this.onTap});

  final TabSign sign;
  final String label;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: chosen,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: TweenAnimationBuilder(
        tween: Tween<double>(end: chosen ? 1 : 0),
        duration: context.feedback,
        builder: (context, now, _) {
          Color turning(Color chosen) => Color.lerp(context.colors.onSurface, chosen, now)!;
          return MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3, // the bar keeps its height
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Grows for a moment while it changes.
                Transform.scale(
                  scale: 1 + 0.12 * sin(pi * now),
                  child: TabPicture(sign, chosen: now, color: turning(context.moly.fill)),
                ),
                const SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5), // from the edge of the highlight
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: context.text.labelSmall!.copyWith(
                        color: turning(context.colors.primary),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

/// All tabs stay as they were left. Changing between them only fades.
class FadingTabs extends StatelessWidget {
  const FadingTabs({required this.index, required this.children, super.key});

  final int index;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      for (final (i, child) in children.indexed)
        AnimatedOpacity(
          opacity: i == index ? 1 : 0,
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PageFade.back,
          curve: Curves.easeInOut,
          child: IgnorePointer(
            ignoring: i != index,
            child: ExcludeFocus(
              excluding: i != index,
              child: ExcludeSemantics(
                excluding: i != index,
                child: TickerMode(enabled: i == index, child: child),
              ),
            ),
          ),
        ),
    ],
  );
}
