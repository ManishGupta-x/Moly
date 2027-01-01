import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/hearts.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_character.dart';
import '../../shared/components/moly_page.dart';
import 'hearts_parts.dart';

/// What someone has unlocked. Their own character is always there, and always free.
class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => WithWallet(Strings.of(context).collection, builder: _page);

  Widget _page(BuildContext context, WidgetRef ref, Hearts hearts) {
    final s = Strings.of(context);
    final look = ref.watch(molyProvider.select((state) => state.profile?.look));
    final self = hearts.worn[ItemKind.avatar] == null;
    return HeartsPage(
      s.collection,
      children: [
        CardGrid(
          children: [
            if (look != null)
              ItemCard(
                key: const ValueKey('item-you'),
                name: s.you,
                picture: MolyCharacter(look: look),
                ground: Color.alphaBlend(context.moly.heart.withValues(alpha: 0.14), context.colors.secondary),
                tag: OwnTag(self ? s.itemWorn : s.itemOwned, strong: self),
                onTap: () => ref.read(sampleHeartsProvider.notifier).takeOff(ItemKind.avatar),
              ),
            for (final item in ShopItem.values)
              if (hearts.owned.contains(item))
                ItemCard.of(
                  item,
                  s: s,
                  key: ValueKey('item-${item.name}'),
                  onTap: () => context.push('/shop-item?id=${item.name}'),
                ),
          ],
        ),
        if (hearts.owned.isEmpty) ...[
          const SizedBox(height: MolyTokens.spaceGutter),
          Text(s.collectionEmpty, textAlign: TextAlign.center, style: context.text.bodySmall),
          const SizedBox(height: MolyTokens.spaceMd),
          MolyButton(s.toShop, onPressed: () async => context.go('/shop')),
        ],
      ],
    );
  }
}
