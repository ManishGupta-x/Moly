import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/needs_partner.dart';
import '../../shared/components/sliding_choice.dart';
import 'hearts_parts.dart';

enum _Shelf { avatars, extras, hearts }

/// Avatars and extras to unlock with Hearts. Everything can be looked at, also without having enough.
class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  _Shelf _shelf = _Shelf.avatars;

  void _choose(_Shelf shelf) {
    // A page of its own. Coming back, the shelf from before is still there.
    if (shelf == _Shelf.hearts) {
      context.push('/hearts');
    } else {
      setState(() => _shelf = shelf);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final avatars = _shelf == _Shelf.avatars;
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
            Expanded(
              child: SingleChildScrollView(
                key: const PageStorageKey('shop'),
                padding: EdgeInsets.fromLTRB(
                  MolyTokens.spaceGutter,
                  MolyTokens.spaceSm,
                  MolyTokens.spaceGutter,
                  MediaQuery.paddingOf(context).bottom + MolyTokens.spaceMd,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SlidingChoice(
                          name: 'shelf',
                          options: {
                            _Shelf.avatars: s.shopAvatars,
                            _Shelf.extras: s.shopExtras,
                            _Shelf.hearts: s.shopHearts,
                          },
                          selected: _shelf,
                          onChoose: _choose,
                        ),
                        const SizedBox(height: MolyTokens.spaceSm),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(avatars ? s.shopPickLook : s.shopFinishing, style: context.text.titleMedium),
                            ),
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
                        AnimatedSwitcher(
                          duration: context.feedback * 1.5,
                          layoutBuilder: (now, before) =>
                              Stack(alignment: Alignment.topCenter, children: [...before, ?now]),
                          child: Column(
                            key: ValueKey(_shelf),
                            spacing: 12,
                            children: [
                              CardGrid(
                                children: [
                                  for (final item in ShopItem.of(avatars ? ItemKind.avatar : ItemKind.extra))
                                    ItemCard.of(
                                      item,
                                      s: s,
                                      key: ValueKey('item-${item.name}'),
                                      onTap: () => context.push('/shop-item?id=${item.name}'),
                                    ),
                                ],
                              ),
                              if (!avatars) _ToAvatars(onTap: () => _choose(_Shelf.avatars)),
                            ],
                          ),
                        ),
                      ],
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

/// Extras need somebody who wears them.
class _ToAvatars extends StatelessWidget {
  const _ToAvatars({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final shape = BorderRadius.circular(MolyTokens.radiusPanel);
    return Material(
      color: context.colors.secondary,
      borderRadius: shape,
      child: InkWell(
        borderRadius: shape,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(MolyTokens.spaceMd),
          child: Row(
            spacing: MolyTokens.spaceMd,
            children: [
              const Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image(image: AssetImage('assets/hearts/tulip.webp'), excludeFromSemantics: true),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: MolyTokens.spaceSm,
                  children: [
                    Text(s.shopMakeYours, style: context.text.titleMedium),
                    Row(
                      spacing: 4,
                      children: [
                        Flexible(
                          child: Text(s.shopViewAvatars, style: buttonFont(15).copyWith(color: context.colors.primary)),
                        ),
                        Icon(Icons.arrow_forward_rounded, size: 18, color: context.colors.primary),
                      ],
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
}
