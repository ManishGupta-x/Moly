/// The parts that pages with many choices are made of.
library;

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';

/// Keeps the usual distance from the edges. What is swiped sideways goes without.
class Inset extends StatelessWidget {
  const Inset({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter),
    child: child,
  );
}

/// Things that belong together, with fine lines between them.
class CardList extends StatelessWidget {
  const CardList({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Inset(
    child: Material(
      color: context.colors.secondary,
      borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: MolyTokens.spaceXs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0) const Divider(indent: MolyTokens.spaceMd, endIndent: MolyTokens.spaceMd),
              child,
            ],
          ],
        ),
      ),
    ),
  );
}

/// The number of a step, in a small circle.
class StepNumber extends StatelessWidget {
  const StepNumber(this.number, {this.size = 28, super.key});

  final int number;
  final double size;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: Color.lerp(context.colors.secondary, context.moly.glow, 0.6),
    child: Text(
      '$number',
      style: context.text.labelSmall!.copyWith(
        color: context.colors.primary,
        fontWeight: FontWeight.w700,
        fontSize: context.text.labelSmall!.fontSize! * size / 28,
      ),
    ),
  );
}

class AddRow extends StatelessWidget {
  const AddRow(this.label, {required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(Icons.add_rounded, color: context.colors.primary),
    title: Text(label, style: context.text.labelLarge!.copyWith(color: context.colors.primary)),
    onTap: onTap,
  );
}

/// Pictures to choose from in one row that is swiped sideways. Opens where the chosen one is in view.
class Shelf extends StatefulWidget {
  const Shelf({required this.name, required this.selected, required this.children, this.tile = 80, super.key});

  /// Remembers how far it was swiped, so it has to differ from other rows.
  final String name;
  final int selected;

  /// How wide each picture is.
  final double tile;
  final List<Widget> children;

  @override
  State<Shelf> createState() => _ShelfState();
}

class _ShelfState extends State<Shelf> {
  static const _gap = 12.0;

  late final _scroll = ScrollController(initialScrollOffset: max(0, widget.selected - 1.5) * (widget.tile + _gap));

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = widget.tile * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.7);
    return SingleChildScrollView(
      key: PageStorageKey('shelf-${widget.name}'),
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _gap,
        children: [for (final child in widget.children) SizedBox(width: wide, child: child)],
      ),
    );
  }
}

/// A theme in one small picture: its gradient, and its heart.
class ThemeSwatch extends StatelessWidget {
  const ThemeSwatch(this.palette, {super.key});

  final MolyPalette palette;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [molyGlow(palette), palette.surface],
      ),
    ),
    child: FractionallySizedBox(
      widthFactor: 0.42,
      child: FittedBox(child: VividIcon(Icons.favorite_rounded, color: molyHeart(palette))),
    ),
  );
}

/// Something shown in the room, for a [RoomHeader]. The room steps back a little behind it.
class InRoom extends StatelessWidget {
  const InRoom({required this.room, required this.child, this.top = 58, super.key});

  final String room;

  /// How much stays free at the top. Without the name there, less is enough.
  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset('assets/images/room_$room.webp', fit: BoxFit.cover, excludeFromSemantics: true),
      ColoredBox(color: context.moly.glow.withValues(alpha: 0.55)),
      // Between the name at the top and where the room fades out.
      Padding(
        padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + top, 24, 36),
        child: Center(child: child),
      ),
    ],
  );
}

/// What to do on a long page, always in reach above its lower edge.
class FloatingBar extends StatelessWidget {
  const FloatingBar({required this.child, this.hint, super.key});

  final Widget child;

  /// Something to know before doing it.
  final String? hint;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 480),
      padding: const EdgeInsets.all(MolyTokens.spaceSm),
      decoration: BoxDecoration(
        color: context.colors.secondary,
        borderRadius: BorderRadius.circular(34),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hint case final hint?)
            Padding(
              padding: const EdgeInsets.fromLTRB(MolyTokens.spaceSm, MolyTokens.spaceXs, MolyTokens.spaceSm, 8),
              child: Text(hint, textAlign: TextAlign.center, style: context.text.labelSmall),
            ),
          child,
        ],
      ),
    ),
  );
}

/// Puts a [FloatingBar] at the lower edge of a page, above the tabs if there are any, for the page's [Stack]. It is
/// always in reach, however long the page is. Words that pass behind it fade out.
class BottomBar extends StatelessWidget {
  const BottomBar({required this.bar, super.key});

  /// Null while there is nothing to do.
  final Widget? bar;

  /// How high a bar with one row is. A page leaves this free below its last line, and messages stand this much higher.
  static const room = 74.0;

  /// How much higher it is with a hint.
  static const hint = 26.0;

  @override
  Widget build(BuildContext context) {
    final edge = MediaQuery.paddingOf(context).bottom;
    // Above the tabs, which keep the distance themselves, there is more room below than the phone's own.
    final below = edge > MediaQuery.viewPaddingOf(context).bottom ? edge : edge + awayFromButtons(context);
    final ground = context.colors.surface;
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: below + 84,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: bar == null ? 0 : 1,
                duration: context.feedback,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0, 59 / (below + 84)], // nothing shows between the bar and the tabs
                      colors: [ground.withValues(alpha: 0), ground],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: below + (below > 0 ? 0 : MolyTokens.spaceSm),
            child: AnimatedSwitcher(
              duration: context.feedback,
              child: bar ?? const SizedBox(width: double.infinity),
            ),
          ),
        ],
      ),
    );
  }
}
