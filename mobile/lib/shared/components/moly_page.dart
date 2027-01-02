import 'dart:async';
import 'dart:math';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/swipe_back.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';
import 'sections.dart';

/// Standard page: a quiet top bar, scrolling content and actions that stay in reach at the bottom.
/// Everything scrolls together when text is large or the screen is short.
class MolyPage extends StatelessWidget {
  const MolyPage({
    required this.children,
    this.title,
    this.heading,
    this.trailing,
    this.actions = const [],
    this.bar,
    this.canGoBack = true,
    this.showSettings = false,
    this.onBack,
    super.key,
  });

  final String? title;

  /// A short name in the middle of the top bar, instead of a large [title].
  final String? heading;

  /// Stands at the right end of the top bar.
  final Widget? trailing;
  final List<Widget> children;
  final List<Widget> actions;

  /// Floats above the content instead, always in reach. The page leaves room for it below its last line.
  final Widget? bar;
  final bool canGoBack;
  final bool showSettings;

  /// Where the arrow leads, and a swipe. Without it, to the page before.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final page = Scaffold(
      body: Stack(
        children: [
          _page(context),
          BottomBar(bar: bar),
        ],
      ),
    );
    return onBack == null ? page : SwipeBack.to(onBack!, child: page);
  }

  Widget _page(BuildContext context) => SafeArea(
    bottom: false, // words may pass behind the tabs and the phone's own bar
    child: Column(
      children: [
        MolyTopBar(
          canGoBack: canGoBack && onBack == null,
          showSettings: showSettings,
          title: heading,
          trailing: trailing,
          leading: switch (onBack) {
            null => null,
            final back => RoundButton(
              Icons.arrow_back_ios_new_rounded,
              size: 19,
              tooltip: Strings.of(context).back,
              onPressed: back,
            ),
          },
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                MolyTokens.spaceGutter,
                MolyTokens.spaceSm,
                MolyTokens.spaceGutter,
                MediaQuery.paddingOf(context).bottom,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: max(0, box.maxHeight - MolyTokens.spaceSm - MediaQuery.paddingOf(context).bottom),
                    maxWidth: 480,
                  ),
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
                      if (bar != null) SizedBox(height: MediaQuery.textScalerOf(context).scale(148)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// The name with its heart.
class MolyWordmark extends StatelessWidget {
  const MolyWordmark({this.size = 30, this.color, this.heart, super.key});

  final double size;

  /// The theme's own colours when left out.
  final Color? color;
  final Color? heart;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3, // it is a picture more than a word
    child: Row(
      textDirection: TextDirection.ltr, // a name looks the same in every language
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          Strings.of(context).appName,
          style: MolyTokens.heading.copyWith(
            fontSize: size,
            height: 1.4,
            fontWeight: FontWeight.w700,
            letterSpacing: size * -0.055,
            color: color ?? context.colors.onSurface,
          ),
        ),
        SizedBox(width: size * 0.15),
        Padding(
          padding: EdgeInsets.only(bottom: size * 0.26),
          child: Transform.rotate(
            angle: 0.17,
            child: VividIcon(Icons.favorite_rounded, size: size * 0.7, color: heart ?? context.moly.heart),
          ),
        ),
      ],
    ),
  );
}

/// How high everything in a top bar is.
const barHeight = 40.0;

/// A small round button that stays readable on a picture.
class RoundButton extends StatelessWidget {
  const RoundButton(this.icon, {required this.tooltip, required this.onPressed, this.size = 22, super.key});

  final IconData icon;
  final double size;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: tooltip,
    iconSize: size,
    style: IconButton.styleFrom(
      foregroundColor: context.colors.onSurface,
      backgroundColor: context.colors.secondary.withValues(alpha: 0.78),
      fixedSize: const Size.square(barHeight),
    ),
    icon: Icon(icon),
  );
}

class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) => RoundButton(
    Icons.settings_outlined,
    tooltip: Strings.of(context).settings,
    onPressed: () => context.push('/settings'),
  );
}

/// The name in the middle on main pages, a back arrow elsewhere, settings when wanted.
class MolyTopBar extends StatefulWidget {
  const MolyTopBar({
    this.canGoBack = true,
    this.showSettings = false,
    this.leading,
    this.title,
    this.trailing,
    super.key,
  });

  final bool canGoBack;
  final bool showSettings;

  /// Stands on the left where there is no arrow.
  final Widget? leading;

  /// The name of the page, in the middle.
  final String? title;

  /// Stands on the right, before the settings.
  final Widget? trailing;

  @override
  State<MolyTopBar> createState() => _MolyTopBarState();
}

class _MolyTopBarState extends State<MolyTopBar> {
  /// Decided once. A page that fades away has nothing below it any more, but keeps its arrow to the end.
  late final bool _arrow = widget.canGoBack && (ModalRoute.of(context)?.canPop ?? false);

  @override
  Widget build(BuildContext context) {
    final first = _arrow
        ? RoundButton(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            tooltip: Strings.of(context).back,
            onPressed: () => context.canPop() ? context.pop() : null,
          )
        : widget.leading ?? const SizedBox.shrink();
    final last = [?widget.trailing, if (widget.showSettings) const SettingsButton()];
    return Padding(
      // What can be tapped is larger than a round button. What is seen of it ends where the cards below do.
      padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter - (MolyTokens.minTapSize - barHeight) / 2),
      child: SizedBox(
        height: 50,
        child: switch (widget.title) {
          // In the middle, as long as it doesn't touch what stands beside it. Then it moves aside, or becomes smaller.
          final title? => NavigationToolbar(
            middleSpacing: 12,
            leading: Center(widthFactor: 1, child: first),
            middle: FittedBox(
              fit: BoxFit.scaleDown,
              child: Semantics(header: true, child: Text(title, style: context.text.labelLarge)),
            ),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: last),
          ),
          null => Stack(
            alignment: Alignment.center,
            children: [
              if (!_arrow) const MolyWordmark(),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [first, ...last]),
            ],
          ),
        },
      ),
    );
  }
}

/// For a text button right under words: both start at the same edge.
final flushText = TextButton.styleFrom(padding: EdgeInsets.zero);

/// A button that shows it is working and can't be tapped twice.
class MolyButton extends StatefulWidget {
  const MolyButton(this.label, {required this.onPressed, this.icon, this.onLocked, this.onward = false, super.key})
    : _primary = true;

  const MolyButton.soft(this.label, {required this.onPressed, this.icon, super.key})
    : _primary = false,
      onLocked = null,
      onward = false;

  final String label;
  final Widget? icon;
  final Future<void> Function()? onPressed;

  /// While this is set the button is locked, and a tap only explains why.
  final VoidCallback? onLocked;

  /// An arrow after the words.
  final bool onward;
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
    final locked = widget.onLocked != null;
    final onPressed = widget.onPressed == null || _busy || locked ? null : _run;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: MolyTokens.spaceSm,
      children: [
        // Not behind a question that is still open.
        if (_busy && (ModalRoute.isCurrentOf(context) ?? true))
          const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.5))
        else if (locked)
          const Icon(Icons.lock_outline_rounded, size: 18)
        else
          ?widget.icon,
        Flexible(child: Text(widget.label, textAlign: TextAlign.center)),
        if (widget.onward && !locked)
          const Padding(
            padding: EdgeInsetsDirectional.only(start: 6),
            child: Icon(Icons.arrow_forward_rounded, size: 24),
          ),
      ],
    );
    if (!widget._primary) return ElevatedButton(onPressed: onPressed, child: child);
    final button = FilledButton(onPressed: onPressed, child: child);
    return AnimatedSwitcher(
      duration: context.feedback,
      layoutBuilder: (now, before) => Stack(fit: StackFit.passthrough, children: [...before, ?now]),
      child: KeyedSubtree(
        key: ValueKey(locked),
        child: !locked
            ? button
            : Semantics(
                container: true,
                button: true,
                enabled: false,
                label: widget.label,
                onTap: widget.onLocked,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onLocked,
                  child: AbsorbPointer(child: button),
                ),
              ),
      ),
    );
  }
}

/// Soft rounded container for a group of related things.
class MolyPanel extends StatelessWidget {
  const MolyPanel({required this.child, this.padding = const EdgeInsets.all(MolyTokens.spaceMd), super.key});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.secondary,
      borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
    ),
    child: Padding(padding: padding, child: child),
  );
}

OverlayEntry? _note;

/// What a message is about: something worked, something to know, or something went wrong.
enum NoteKind { done, info, problem }

/// A short message on a small card above the bottom edge. It only fades, takes no space and closes by itself or with a tap.
///
/// On a tab it always stands right above the bar with the tabs, and elsewhere where a button would end. [low] where
/// there is no such button. [lift] where something else floats there.
void showNote(BuildContext context, String text, {NoteKind kind = NoteKind.info, bool low = false, double lift = 0}) {
  // A page that passes behind the tabs is told how high they are. Everywhere else this is the phone's own edge.
  final under = MediaQuery.paddingOf(context).bottom;
  final tabs = under > MediaQuery.viewPaddingOf(context).bottom ? under : null;
  showNoteIn(Overlay.of(context, rootOverlay: true), text, kind: kind, low: low, lift: lift, tabs: tabs);
}

/// Takes the message away when what it covers is needed.
void hideNote() {
  _note?.remove();
  _note = null;
}

/// For messages that outlive the page they come from.
void showNoteIn(
  OverlayState overlay,
  String text, {
  NoteKind kind = NoteKind.info,
  bool low = false,
  double lift = 0,
  double? tabs,
}) {
  hideNote();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Note(
      text,
      kind: kind,
      low: low,
      lift: lift,
      tabs: tabs,
      onDone: () {
        if (_note != entry) return;
        entry.remove();
        _note = null;
      },
    ),
  );
  _note = entry;
  overlay.insert(entry);
}

class _Note extends StatefulWidget {
  const _Note(
    this.text, {
    required this.kind,
    required this.low,
    required this.lift,
    required this.tabs,
    required this.onDone,
  });

  final String text;
  final NoteKind kind;
  final bool low;
  final double lift;

  /// How much of the lower edge the tabs take. Null without them.
  final double? tabs;
  final VoidCallback onDone;

  @override
  State<_Note> createState() => _NoteState();
}

class _NoteState extends State<_Note> with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
  late final _soft = CurvedAnimation(parent: _fade, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer != null) return;
    MediaQuery.disableAnimationsOf(context) ? _fade.value = 1 : unawaited(_fade.forward());
    // Longer when a screen reader or switch needs time to get there.
    _timer = Timer(Duration(seconds: MediaQuery.accessibleNavigationOf(context) ? 10 : 4), _close);
  }

  Future<void> _close() async {
    _timer?.cancel();
    if (!MediaQuery.disableAnimationsOf(context)) await _fade.reverse();
    if (mounted) widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _soft.dispose();
    _fade.dispose();
    super.dispose();
  }

  double _bottom(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final edge = MediaQuery.viewPaddingOf(context).bottom;
    if (widget.tabs case final tabs?) return max(keyboard, tabs + widget.lift) + 4;
    return widget.low ? max(keyboard + 4, edge) : max(keyboard, edge + 72 + widget.lift) + 24;
  }

  @override
  Widget build(BuildContext context) => Positioned(
    left: MolyTokens.spaceGutter,
    right: MolyTokens.spaceGutter,
    bottom: _bottom(context),
    child: FadeTransition(
      opacity: _soft,
      child: ScaleTransition(
        scale: Tween(begin: 0.94, end: 1.0).animate(_soft),
        child: Center(
          child: Semantics(
            liveRegion: true,
            child: GestureDetector(onTap: _close, child: _card(context)),
          ),
        ),
      ),
    ),
  );

  /// Like the bar with the tabs: light, round and with a soft shadow. A sign says at a glance what it is about.
  Widget _card(BuildContext context) {
    final (sign, ground, front) = switch (widget.kind) {
      NoteKind.done => (Icons.check_rounded, context.moly.fill, context.colors.onPrimary),
      NoteKind.info => (
        Icons.info_outline_rounded,
        context.colors.primary.withValues(alpha: 0.12),
        context.colors.primary,
      ),
      NoteKind.problem => (
        Icons.priority_high_rounded,
        context.colors.error.withValues(alpha: 0.12),
        context.colors.error,
      ),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: MolyTokens.minTapSize, maxWidth: 420),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 22, offset: const Offset(0, 8))],
      ),
      child: Material(
        color: context.colors.secondary,
        borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 18, 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: ground, shape: BoxShape.circle),
                child: SizedBox.square(dimension: 28, child: Icon(sign, size: 18, color: front)),
              ),
              Flexible(
                child: Text(
                  widget.text,
                  style: context.text.labelMedium!.copyWith(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Largest postcard or picture that still leaves room for the controls below it.
double heroWidth(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return min(size.width * 0.8, size.height * 0.4);
}

/// A question with a clear way out. True only for a yes.
Future<bool> ask(BuildContext context, {required String title, required String body, required String yes}) async =>
    await showFade<bool>(
      context,
      (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(Strings.of(context).cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(yes)),
        ],
      ),
    ) ??
    false;

/// One of a few things. Null when nothing was chosen.
Future<T?> pickOne<T extends Object>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
  T? selected,
}) => showFade<T>(
  context,
  (context) => SimpleDialog(
    title: Text(title),
    children: [
      for (final MapEntry(key: value, value: label) in options.entries)
        Semantics(
          selected: value == selected,
          child: SimpleDialogOption(
            onPressed: () => Navigator.pop(context, value),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: MolyTokens.spaceSm),
              child: Row(
                spacing: MolyTokens.spaceSm,
                children: [
                  Expanded(child: Text(label)),
                  if (value == selected) Icon(Icons.check_rounded, color: context.colors.primary),
                ],
              ),
            ),
          ),
        ),
    ],
  ),
);

/// Starts a part of a longer page.
class MolyHeading extends StatelessWidget {
  const MolyHeading(this.text, {this.body, super.key});

  final String text;
  final String? body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: MolyTokens.spaceLg, bottom: MolyTokens.spaceSm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(text, style: context.text.titleMedium)),
        if (body != null) Text(body!, style: context.text.bodySmall),
      ],
    ),
  );
}
