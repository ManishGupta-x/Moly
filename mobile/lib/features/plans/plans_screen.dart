import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog.g.dart';
import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/platform/widget_bridge.dart';
import '../../core/network/api_client.dart';
import '../../core/state/access.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/legal.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/names.dart';
import '../../shared/components/needs_partner.dart';
import '../../shared/components/widget_picture.dart';

/// Four plans, side by side in words. What they unlock comes from the shared catalog, prices only from the shop.
class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  bool _yearly = false;

  Future<void> _buy(Offer offer) async {
    final s = Strings.of(context);
    if (ref.read(molyProvider).phase == Phase.guest) {
      showNote(context, s.planNeedsAccount);
      return connect(context, ref, next: '/plans');
    }
    final access = ref.read(accessProvider);
    // Only the test shop exists so far. Google Play and the App Store take its place once they are approved.
    if (access.billing != 'SANDBOX') return showNote(context, s.planOff);
    final running = access.source == 'OWN' && access.until != null && offer.period == 'lifetime';
    final sure = await ask(
      context,
      title: s.planTestTitle,
      body: '${s.planTestBody(planName(s, offer.plan))}${running ? '\n\n${s.planLifetimeRunning}' : ''}',
      yes: s.planBuy(planName(s, offer.plan)),
    );
    if (!sure || !mounted) return;
    try {
      await ref.read(accessProvider.notifier).verify('SANDBOX', '${offer.id}:${ApiClient.newKey()}');
    } on ApiFailure catch (failure) {
      if (mounted) showNote(context, failureText(s, failure));
    }
  }

  Future<void> _restore() async {
    await ref.read(accessProvider.notifier).refresh();
    if (!mounted) return;
    final s = Strings.of(context);
    showNote(context, ref.read(accessProvider).source == 'OWN' ? s.planRestored : s.planNothing);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final access = ref.watch(accessProvider);
    final guest = ref.watch(molyProvider.select((state) => state.phase == Phase.guest));
    return MolyPage(
      title: s.plansTitle,
      actions: [
        if (access.level == PlanLevel.fond)
          MolyButton.soft(s.planKeepFree, onPressed: () async => Navigator.of(context).pop()),
        if (!guest) TextButton(onPressed: _restore, child: Text(s.planRestore)),
      ],
      children: [
        Text(s.plansBody),
        const SizedBox(height: MolyTokens.spaceMd),
        if (_notice(s, access) case final notice?) ...[
          MolyPanel(child: Text(notice)),
          const SizedBox(height: MolyTokens.spaceMd),
        ],
        Wrap(
          spacing: MolyTokens.spaceSm,
          children: [
            for (final yearly in [false, true])
              ChoiceChip(
                key: ValueKey(yearly ? 'yearly' : 'monthly'),
                label: Text(yearly ? s.planYearly : s.planMonthly),
                selected: yearly == _yearly,
                onSelected: (_) => setState(() => _yearly = yearly),
              ),
          ],
        ),
        const SizedBox(height: MolyTokens.spaceMd),
        _Card(
          plan: 'fond',
          price: s.planFree,
          pictures: _rooms(PlanLevel.fond),
          lines: [s.planFreeBody, ..._counts(s, PlanLevel.fond)],
          current: access.plan == 'fond',
        ),
        for (final plan in const ['smitten', 'devoted'])
          _offerCard(s, access, Catalog.offers.firstWhere((o) => o.plan == plan && (o.period == 'year') == _yearly)),
        _offerCard(s, access, Catalog.offers.firstWhere((o) => o.period == 'lifetime')),
        Text(s.planTerms, style: context.text.bodySmall),
        const SizedBox(height: MolyTokens.spaceSm),
        Text(s.planLifetimeNote, style: context.text.bodySmall),
        const SizedBox(height: MolyTokens.spaceSm),
        Text(s.planPrivacy, style: context.text.bodySmall),
        const LegalLinks(),
      ],
    );
  }

  static List<Widget> _rooms(PlanLevel level) => [
    for (final MapEntry(:key, :value) in Catalog.rooms.entries)
      if (value == level)
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            'assets/images/room_$key.webp',
            height: 56,
            fit: BoxFit.cover,
            cacheHeight: 220,
            excludeFromSemantics: true,
          ),
        ),
  ];

  Widget _offerCard(Strings s, Access access, Offer offer) {
    final price = access.prices[offer.id];
    final partner = ref.watch(molyProvider.select((state) => state.pair?.partner));
    final covered = access.level.index >= offer.level.index && access.level != PlanLevel.fond;
    // Someone on a running plan may still choose the one that never ends.
    final mayBuy =
        access.canBuy && (!covered || access.source == 'OWN' && offer.period == 'lifetime' && access.until != null);
    return _Card(
      plan: offer.plan,
      price: price == null
          ? null
          : switch (offer.period) {
              'month' => s.planPerMonth(price),
              'year' => s.planPerYear(price),
              _ => '$price · ${s.planOnce}',
            },
      // What this plan adds. The lifetime one shows the widgets instead of the same rooms again.
      pictures: offer.period == 'lifetime' && partner != null
          ? [
              for (final design in Catalog.widgets)
                if (design.level == offer.level)
                  ExcludeSemantics(
                    child: WidgetPicture(
                      partner: partner,
                      look: WidgetLook(design: design.id),
                      size: WidgetSize.small,
                    ),
                  ),
            ]
          : _rooms(offer.level),
      lines: [
        s.planCovers,
        if (offer.period == 'lifetime') s.planLifetime,
        ..._counts(s, offer.level),
        if (offer.level == PlanLevel.devoted) s.planCustom,
      ],
      current: access.plan == offer.plan,
      action: mayBuy
          ? MolyButton(
              s.planBuy(planName(s, offer.plan)),
              key: ValueKey('buy-${offer.id}'),
              onPressed: () => _buy(offer),
            )
          : null,
    );
  }

  /// Counted from the catalog that also draws the locks, so a card can't promise something else.
  List<String> _counts(Strings s, PlanLevel level) {
    int count(Iterable<PlanLevel> needs) => needs.where((needed) => needed.index <= level.index).length;
    return [
      s.planLine(count(Catalog.widgets.map((w) => w.level)), count(Catalog.themes.values), count(Catalog.rooms.values)),
      s.planLineMore(count(Catalog.frames.values), count(Catalog.outfits.values), Catalog.presets[level]!),
    ];
  }

  String? _notice(Strings s, Access access) {
    final date = access.until == null ? '' : DateFormat.yMMMMd(s.localeName).format(access.until!.toLocal());
    if (access.source == 'PARTNER') return s.planThroughPartner;
    return switch (access.state) {
      'PENDING' => s.planPending,
      'GRACE' => s.planGrace,
      'CANCELED' => s.planCanceled(date),
      'EXPIRED' || 'REFUNDED' || 'REVOKED' => s.planEnded,
      'ACTIVE' when access.until != null => s.planUntil(date),
      _ when !access.canBuy => s.planOff,
      _ when access.billing == 'SANDBOX' => s.planTest,
      _ => null,
    };
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.plan,
    required this.price,
    required this.pictures,
    required this.lines,
    required this.current,
    this.action,
  });

  final String plan;
  final String? price;
  final List<Widget> pictures;
  final List<String> lines;
  final bool current;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Padding(
      key: ValueKey('plan-$plan'),
      padding: const EdgeInsets.only(bottom: MolyTokens.spaceMd),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.moly.postcard,
          borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
          border: Border.all(
            color: current ? context.colors.primary : context.colors.secondary,
            width: current ? 2.5 : 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(MolyTokens.spaceMd),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: context.moly.onPostcard),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: MolyTokens.spaceXs,
              children: [
                Text(planName(s, plan), style: context.text.titleMedium!.copyWith(color: context.moly.onPostcard)),
                if (current) Text(s.planCurrent, style: const TextStyle(fontWeight: FontWeight.w600)),
                if (price != null) Text(price!, style: const TextStyle(fontWeight: FontWeight.w600)),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: MolyTokens.spaceXs),
                  child: Row(
                    spacing: MolyTokens.spaceSm,
                    children: [for (final picture in pictures) Expanded(child: picture)],
                  ),
                ),
                for (final line in lines)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: MolyTokens.spaceSm,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: MomentIcon(StatusKind.missingYou.icon, size: 18),
                      ),
                      Expanded(child: Text(line)),
                    ],
                  ),
                if (action != null) ...[const SizedBox(height: MolyTokens.spaceXs), action!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
