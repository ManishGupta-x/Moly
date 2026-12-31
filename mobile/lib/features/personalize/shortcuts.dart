import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/appearance.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/names.dart';
import '../../shared/components/sections.dart';
import '../moments/own_moment_screen.dart';

/// The moments that come first on Home. Rows are dragged into another order and swiped away, and a sheet with all
/// pictures adds more.
class ShortcutRows extends StatelessWidget {
  const ShortcutRows({
    required this.now,
    required this.offered,
    required this.onChoose,
    required this.onLength,
    super.key,
  });

  final Appearance now;

  /// What can be shared at all. An older server knows fewer.
  final List<StatusKind> offered;
  final ValueChanged<List<Moment>> onChoose;
  final void Function(Moment kind, int minutes) onLength;

  void _pick(BuildContext context) => showFade<void>(
    context,
    (context) => _Picker(
      chosen: now.favorites,
      kinds: [
        for (final kind in StatusKind.values)
          if (offered.contains(kind) || now.favorites.contains(kind)) kind,
      ],
      onChoose: onChoose,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final kinds = now.favorites;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSize(
          duration: context.feedback,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(), // the page scrolls
            padding: EdgeInsets.zero,
            buildDefaultDragHandles: false,
            itemCount: kinds.length,
            itemBuilder: (context, i) => _row(context, s, i, kinds[i]),
            proxyDecorator: (row, _, lift) => _Lifted(lift, row),
            onReorderStart: (_) => HapticFeedback.selectionClick(),
            onReorderItem: (from, to) {
              final order = [...kinds];
              order.insert(to, order.removeAt(from));
              onChoose(order);
            },
          ),
        ),
        AddRow(
          kinds.length < Appearance.mostFavorites ? s.shortcutAdd : s.shortcutChange,
          key: const ValueKey('add-shortcut'),
          onTap: () => _pick(context),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, Strings s, int i, Moment kind) => Dismissible(
    key: ValueKey('shortcut-${kind.id}'),
    // One has to stay. Screen readers take them away in the sheet.
    direction: now.favorites.length > 1 ? DismissDirection.endToStart : DismissDirection.none,
    onDismissed: (_) => onChoose([...now.favorites]..remove(kind)),
    background: Container(
      color: context.moly.fill,
      alignment: AlignmentDirectional.centerEnd,
      padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceLg),
      child: Text(s.shortcutRemove, style: context.text.labelLarge!.copyWith(color: context.colors.onPrimary)),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        MolyTokens.spaceMd,
        MolyTokens.spaceXs,
        MolyTokens.spaceXs,
        MolyTokens.spaceXs,
      ),
      child: Row(
        children: [
          MomentPicture(kind, size: 36),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.onSecondary,
                    textStyle: context.text.labelLarge, // the name of a row, like in the lists around it
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: () => _pick(context),
                  child: Text(kind.action(s)),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    textStyle: context.text.labelMedium,
                    padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceSm),
                  ),
                  onPressed: () async {
                    final minutes = await pickOne(
                      context,
                      title: s.usualLength,
                      selected: now.usual(kind).inMinutes,
                      options: {
                        for (final m in const [15, 30, 45, 60, 90, 120, 240, 480])
                          m: durationName(s, Duration(minutes: m)),
                      },
                    );
                    if (minutes != null) onLength(kind, minutes);
                  },
                  child: Text(durationName(s, now.usual(kind))),
                ),
              ],
            ),
          ),
          // Screen readers move a row with their own actions.
          ReorderableDragStartListener(
            index: i,
            child: SizedBox.square(
              key: ValueKey('drag-${kind.id}'),
              dimension: MolyTokens.minTapSize,
              child: Icon(Icons.drag_indicator_rounded, color: context.colors.onSecondary.withValues(alpha: 0.45)),
            ),
          ),
        ],
      ),
    ),
  );
}

/// All moments as pictures. The chosen ones carry their place on Home. Every tap counts at once, because the page
/// behind still asks whether to keep it all.
class _Picker extends ConsumerStatefulWidget {
  const _Picker({required this.chosen, required this.kinds, required this.onChoose});

  final List<Moment> chosen;
  final List<StatusKind> kinds;
  final ValueChanged<List<Moment>> onChoose;

  @override
  ConsumerState<_Picker> createState() => _PickerState();
}

class _PickerState extends ConsumerState<_Picker> {
  late List<Moment> _chosen = widget.chosen;

  void _tap(Moment kind) {
    HapticFeedback.selectionClick();
    setState(() => _chosen = _chosen.contains(kind) ? ([..._chosen]..remove(kind)) : [..._chosen, kind]);
    widget.onChoose(_chosen);
  }

  /// A new one goes to Home straight away, as long as there is a place for it.
  Future<void> _name() async {
    final own = await nameMoment(context);
    if (own != null && mounted && _chosen.length < Appearance.mostFavorites && !_chosen.contains(own)) _tap(own);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final full = _chosen.length >= Appearance.mostFavorites;
    final own = ref.watch(ownMomentsProvider);
    final takesOwn = ref.watch(molyProvider.select((moly) => moly.pair?.takesOwn ?? false));
    return Dialog(
      insetPadding: const EdgeInsets.all(MolyTokens.spaceLg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(MolyTokens.spaceLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(header: true, child: Text(s.shortcutPick, style: context.text.titleMedium)),
              const SizedBox(height: MolyTokens.spaceXs),
              Text(s.shortcutPickBody(_chosen.length, Appearance.mostFavorites), style: context.text.bodySmall),
              const SizedBox(height: MolyTokens.spaceMd),
              TileGrid(
                children: [
                  for (final kind in <Moment>[...widget.kinds, ...own])
                    Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        MomentTile(
                          key: ValueKey('pick-${kind.id}'),
                          kind: kind,
                          label: kind.action(s),
                          selected: _chosen.contains(kind),
                          onTap: (_chosen.contains(kind) ? _chosen.length == 1 : full) ? null : () => _tap(kind),
                        ),
                        Positioned(
                          top: 0,
                          child: Transform.translate(
                            offset: const Offset(24, -2),
                            child: IgnorePointer(child: _Place(_chosen.indexOf(kind) + 1)),
                          ),
                        ),
                      ],
                    ),
                  if (takesOwn && own.length < Appearance.mostOwn)
                    NewMomentTile(key: const ValueKey('own-new'), onTap: _name),
                ],
              ),
              const SizedBox(height: MolyTokens.spaceLg),
              MolyButton(s.done, key: const ValueKey('picked'), onPressed: () async => Navigator.pop(context)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Which place a moment has. Nothing while it has none.
class _Place extends StatelessWidget {
  const _Place(this.number);

  final int number;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: number > 0 ? 1 : 0,
    duration: context.feedback,
    curve: Curves.easeOutBack,
    child: ExcludeSemantics(
      child: CircleAvatar(
        radius: 10,
        backgroundColor: context.moly.fill,
        child: MediaQuery.withNoTextScaling(
          child: Text(
            '$number',
            style: context.text.labelSmall!.copyWith(
              color: context.colors.onPrimary,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A row while a finger holds it: a little larger, and above the others.
class _Lifted extends StatelessWidget {
  const _Lifted(this.lift, this.row);

  final Animation<double> lift;
  final Widget row;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: lift,
    builder: (context, row) {
      final up = Curves.easeOut.transform(lift.value);
      return Transform.scale(
        scale: MediaQuery.disableAnimationsOf(context) ? 1 : 1 + 0.03 * up,
        child: Material(
          color: context.colors.secondary,
          borderRadius: BorderRadius.circular(MolyTokens.radiusButton),
          elevation: 8 * up,
          shadowColor: Colors.black.withValues(alpha: 0.35),
          child: row,
        ),
      );
    },
    child: row,
  );
}
