import 'dart:async';
import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/needs_partner.dart';
import '../../shared/components/sliding_choice.dart';
import 'heart_ways.dart';
import 'hearts_parts.dart';

enum _Shelf { avatars, extras, hearts }

/// Avatars, extras and ways to more Hearts, all on one long page. The choice at the top stays, scrolls to what was
/// tapped, and follows when the page is scrolled by hand.
class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  final _scroll = ScrollController();
  final _places = {for (final shelf in _Shelf.values) shelf: GlobalKey()};
  var _shelf = _Shelf.avatars;

  /// What was tapped stays chosen until somebody scrolls by hand. The last shelves may not reach the top.
  bool _tapped = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _to(_Shelf shelf) async {
    setState(() {
      _shelf = shelf;
      _tapped = true;
    });
    final still = MediaQuery.disableAnimationsOf(context);
    final to = _offset(shelf).clamp(0.0, _scroll.position.maxScrollExtent);
    if (still) return _scroll.jumpTo(to);
    await _scroll.animateTo(to, duration: const Duration(milliseconds: 520), curve: Curves.easeInOutCubic);
  }

  /// How far to scroll until it stands at the top.
  double _offset(_Shelf shelf) {
    if (shelf == _Shelf.avatars) return 0;
    final box = _places[shelf]!.currentContext!.findRenderObject()!;
    return RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
  }

  bool _scrolled(ScrollNotification scroll) {
    if (scroll is ScrollStartNotification && scroll.dragDetails != null) _tapped = false;
    if (scroll is! ScrollUpdateNotification || _tapped || scroll.metrics.axis != Axis.vertical) return false;
    final now = scroll.metrics;
    // A shelf counts as soon as it has the upper third. The last one also when there is nothing below it.
    final seen = now.maxScrollExtent > 0 && now.pixels >= now.maxScrollExtent - 1
        ? _Shelf.values.last
        : _Shelf.values.lastWhere(
            (shelf) => _offset(shelf) <= now.pixels + now.viewportDimension / 3,
            orElse: () => _Shelf.avatars,
          );
    if (seen != _shelf) setState(() => _shelf = seen);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    Widget cards(ItemKind kind) => CardGrid(
      children: [
        for (final item in ShopItem.of(kind))
          ItemCard.of(
            item,
            s: s,
            key: ValueKey('item-${item.name}'),
            onTap: () => context.push('/shop-item?id=${item.name}'),
          ),
      ],
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(MolyTokens.spaceGutter, 0, 16, 0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 50),
                child: Row(
                  spacing: MolyTokens.spaceSm,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(s.tabShop, style: context.text.headlineMedium),
                        ),
                      ),
                    ),
                    const ConnectButton(),
                    const BalancePill(),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(MolyTokens.spaceGutter, MolyTokens.spaceSm, MolyTokens.spaceGutter, 0),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: SlidingChoice(
                    name: 'shelf',
                    options: {_Shelf.avatars: s.shopAvatars, _Shelf.extras: s.shopExtras, _Shelf.hearts: s.shopHearts},
                    selected: _shelf,
                    onChoose: (shelf) => unawaited(_to(shelf)),
                  ),
                ),
              ),
            ),
            Expanded(
              child: FadesAtTop(
                child: NotificationListener<ScrollNotification>(
                  onNotification: _scrolled,
                  child: LayoutBuilder(
                    builder: (context, view) => SingleChildScrollView(
                      key: const PageStorageKey('shop'),
                      controller: _scroll,
                      padding: EdgeInsets.fromLTRB(
                        MolyTokens.spaceGutter,
                        FadesAtTop.height,
                        MolyTokens.spaceGutter,
                        MediaQuery.paddingOf(context).bottom + MolyTokens.spaceMd,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Wrap(
                                key: _places[_Shelf.avatars],
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Semantics(header: true, child: Text(s.shopPickLook, style: context.text.titleMedium)),
                                  if (ref.watch(hasWalletProvider))
                                    TextButton(
                                      key: const ValueKey('collection'),
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 2),
                                        textStyle: buttonFont(15),
                                      ),
                                      onPressed: () => context.push('/collection'),
                                      child: Text(s.collection),
                                    )
                                  else
                                    const SizedBox(height: 52),
                                ],
                              ),
                              cards(ItemKind.avatar),
                              MolyHeading(s.shopFinishing, key: _places[_Shelf.extras]),
                              cards(ItemKind.extra),
                              ConstrainedBox(
                                key: _places[_Shelf.hearts],
                                // High enough to reach the top, so that nothing of the shelf above is left in view.
                                constraints: BoxConstraints(
                                  minHeight: max(
                                    0,
                                    view.maxHeight - MediaQuery.paddingOf(context).bottom - MolyTokens.spaceMd,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [MolyHeading(s.heartsGet), const HeartWays()],
                                ),
                              ),
                            ],
                          ),
                        ),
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
}

/// What is scrolled away under something that stays fades out there, instead of being cut off.
class FadesAtTop extends StatelessWidget {
  const FadesAtTop({required this.child, super.key});

  static const height = 14.0;

  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (box) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0, height / box.height],
      colors: const [Colors.transparent, Colors.black],
    ).createShader(box),
    child: child,
  );
}
