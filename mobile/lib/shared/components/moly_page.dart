import 'dart:math';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';

/// Standard page: a quiet top bar, scrolling content and actions that stay in reach at the bottom.
/// Everything scrolls together when text is large or the screen is short.
class MolyPage extends StatelessWidget {
  const MolyPage({required this.children, this.title, this.actions = const [], this.canGoBack = true, super.key});

  final String? title;
  final List<Widget> children;
  final List<Widget> actions;
  final bool canGoBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          MolyTopBar(canGoBack: canGoBack),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight, maxWidth: 480),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (title != null) ...[
                              Semantics(header: true, child: Text(title!, style: context.text.headlineMedium)),
                              const SizedBox(height: MolyTokens.spaceSm),
                            ],
                            ...children,
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: MolyTokens.spaceMd),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: MolyTokens.spaceSm,
                            children: actions,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// `Moly ♡` on main pages, a back arrow elsewhere, settings when wanted.
class MolyTopBar extends StatelessWidget {
  const MolyTopBar({this.canGoBack = true, this.showSettings = false, super.key});

  final bool canGoBack;
  final bool showSettings;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceSm),
    child: SizedBox(
      height: 56,
      child: Row(
        children: [
          if (canGoBack && context.canPop())
            IconButton(
              onPressed: context.pop,
              tooltip: Strings.of(context).back,
              icon: const Icon(Icons.arrow_back_rounded),
            )
          else
            Padding(
              padding: const EdgeInsets.only(left: MolyTokens.spaceSm + MolyTokens.spaceXs),
              child: Text('${Strings.of(context).appName} ♡', style: context.text.titleMedium),
            ),
          const Spacer(),
          if (showSettings)
            IconButton(
              onPressed: () => context.push('/settings'),
              tooltip: Strings.of(context).settings,
              icon: const Icon(Icons.settings_outlined),
            ),
        ],
      ),
    ),
  );
}

/// A button that shows it is working and can't be tapped twice.
class MolyButton extends StatefulWidget {
  const MolyButton(this.label, {required this.onPressed, this.icon, super.key}) : _primary = true;

  const MolyButton.soft(this.label, {required this.onPressed, this.icon, super.key}) : _primary = false;

  final String label;
  final Widget? icon;
  final Future<void> Function()? onPressed;
  final bool _primary;

  @override
  State<MolyButton> createState() => _MolyButtonState();
}

class _MolyButtonState extends State<MolyButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await widget.onPressed!();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onPressed = widget.onPressed == null || _busy ? null : _run;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: MolyTokens.spaceSm,
      children: [
        if (_busy)
          const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.5))
        else
          ?widget.icon,
        Flexible(child: Text(widget.label, textAlign: TextAlign.center)),
      ],
    );
    return widget._primary
        ? FilledButton(onPressed: onPressed, child: child)
        : ElevatedButton(onPressed: onPressed, child: child);
  }
}

/// Soft rounded container for a group of related things.
class MolyPanel extends StatelessWidget {
  const MolyPanel({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.secondary,
      borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
    ),
    child: Padding(padding: const EdgeInsets.all(MolyTokens.spaceMd), child: child),
  );
}

void showNote(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text, textAlign: TextAlign.center)));

/// Largest postcard or picture that still leaves room for the controls below it.
double heroWidth(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return min(size.width * 0.8, size.height * 0.4);
}
