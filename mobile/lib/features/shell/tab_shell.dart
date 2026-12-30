import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/needs_partner.dart';

/// The three places of a paired or curious person. While the partner is made up, that is said on every one of them.
class TabShell extends ConsumerWidget {
  const TabShell(this.tabs, {super.key});

  final StatefulNavigationShell tabs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final previewing = ref.watch(molyProvider.select((state) => state.previewing));
    final here = tabs.currentIndex;
    return PopScope(
      canPop: here == 0 && !previewing,
      onPopInvokedWithResult: (popped, _) {
        if (popped) return;
        here == 0 ? ref.read(molyProvider.notifier).leavePreview() : tabs.goBranch(0);
      },
      child: Scaffold(
        body: tabs,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (previewing) const _PreviewStrip(),
            NavigationBar(
              animationDuration: Duration.zero, // the highlight would otherwise grow
              selectedIndex: here,
              onDestinationSelected: (tab) => tabs.goBranch(tab, initialLocation: tab == here),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home_rounded),
                  label: s.tabHome,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.widgets_outlined),
                  selectedIcon: const Icon(Icons.widgets_rounded),
                  label: s.tabWidgets,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.palette_outlined),
                  selectedIcon: const Icon(Icons.palette_rounded),
                  label: s.tabPersonalize,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewStrip extends ConsumerWidget {
  const _PreviewStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    return Container(
      width: double.infinity,
      color: context.colors.secondary,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: 2),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: MolyTokens.spaceSm,
          children: [
            Text(s.previewLabel, style: context.text.bodySmall),
            TextButton(
              key: const ValueKey('connect'),
              style: flushText,
              onPressed: () => connect(context, ref),
              child: Text(s.previewConnect),
            ),
          ],
        ),
      ),
    );
  }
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
