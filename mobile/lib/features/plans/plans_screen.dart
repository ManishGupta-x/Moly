import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog.g.dart';
import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/network/api_client.dart';
import '../../core/platform/phone_store.dart';
import '../../core/platform/widget_bridge.dart';
import '../../core/state/access.dart';
import '../../core/state/appearance.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/couple_scene.dart';
import '../../shared/components/legal.dart';
import '../../shared/components/moly_character.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/names.dart';
import '../../shared/components/needs_partner.dart';
import '../../shared/components/room_header.dart';
import '../../shared/components/sections.dart';
import '../../shared/components/sliding_choice.dart';
import '../../shared/components/widget_picture.dart';

enum _Plan {
  free(PlanLevel.free, 'blush'),
  plus(PlanLevel.plus, 'rose'),
  pro(PlanLevel.pro, 'cherry'),
  lifetime(PlanLevel.pro, 'ocean');

  const _Plan(this.level, this.shown);

  final PlanLevel level;

  /// The theme that is tried on first.
  final String shown;
}

enum _Period { month, year }

/// Four plans, one at a time. The page wears the themes that a plan adds, and the two people their outfits, so that
/// nobody has to imagine them. What a plan unlocks comes from the shared catalog, prices from the shop once there is one.
class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({this.plan, super.key});

  /// The plan to begin with, for someone who comes from something that belongs to it.
  final String? plan;

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  late _Plan _plan = _Plan.values.asNameMap()[widget.plan] ?? _first(ref.read(accessProvider).plan);
  _Period _period = _Period.month;

  /// Null shows the plan's own first theme, and on the free plan the one this phone wears.
  String? _tried;

  @override
  void initState() {
    super.initState();
    unawaited(_ask());
  }

  Future<void> _ask() async {
    final shop = ref.read(accessProvider.notifier);
    if (const [Phase.paired, Phase.unpaired].contains(ref.read(molyProvider).phase)) await shop.refresh();
    if (mounted) await shop.loadPrices();
  }

  /// The plan someone has, or the smallest one that adds something.
  static _Plan _first(String current) => switch (_Plan.values.asNameMap()[current]) {
    null || _Plan.free => _Plan.plus,
    final plan => plan,
  };

  /// Above the bar, which has a line over its button here.
  void _say(String text, [NoteKind kind = NoteKind.info]) => showNote(context, text, kind: kind, lift: BottomBar.hint);

  Future<void> _buy(Offer offer) async {
    final s = Strings.of(context);
    if (ref.read(molyProvider).phase == Phase.guest) {
      _say(s.planNeedsAccount);
      return connect(context, ref, next: '/plans');
    }
    final shop = ref.read(accessProvider.notifier);
    final Access access;
    try {
      // One plan covers both, and the partner may have bought it a moment ago. Nobody pays twice for that.
      access = await shop.check();
    } on ApiFailure catch (failure) {
      if (mounted) _say(failureText(s, failure), NoteKind.problem);
      return;
    }
    if (!mounted) return;
    if (_covered(access, offer)) {
      return _say(access.source == 'PARTNER' ? s.planThroughPartner : s.planRestored, NoteKind.done);
    }
    if (!access.canBuy) return _say(s.planOff);
    final running = access.renews && offer.period == 'lifetime';
    if (access.billing != 'SANDBOX') return _pay(offer, running: running);
    final sure = await ask(
      context,
      title: s.planTestTitle,
      body: '${s.planTestBody(planName(s, offer.plan))}${running ? '\n\n${s.planLifetimeRunning}' : ''}',
      yes: s.planBuy(planName(s, offer.plan)),
    );
    // News may have come while the question was open. The page behind it already shows it.
    if (!sure || !mounted || _covered(ref.read(accessProvider), offer)) return;
    try {
      await shop.verify('SANDBOX', '${offer.id}:${ApiClient.newKey()}');
    } on ApiFailure catch (failure) {
      if (mounted) _say(failureText(s, failure), NoteKind.problem);
    }
  }

  /// In the phone's own store, which asks for the payment itself.
  Future<void> _pay(Offer offer, {required bool running}) async {
    final s = Strings.of(context);
    final name = planName(s, offer.plan);
    final shop = ref.read(accessProvider.notifier);
    final elsewhere = await shop.paysElsewhere();
    if (!mounted) return;
    if (running || elsewhere) {
      final sure = await ask(
        context,
        title: name,
        body: elsewhere ? s.planOtherStore : s.planLifetimeRunning,
        yes: s.planBuy(name),
      );
      if (!sure || !mounted) return;
    }
    final sale = await shop.buy(offer);
    if (!mounted) return;
    switch (sale) {
      case Sale.paid when _covered(ref.read(accessProvider), offer):
        _say(s.planYours(name), NoteKind.done);
      case Sale.paid || Sale.waiting:
        _say(s.planPending);
      case Sale.none:
        _say(s.planStoreClosed, NoteKind.problem);
      case Sale.closed:
    }
  }

  Future<void> _manage() async {
    final page = await ref.read(accessProvider.notifier).manage();
    if (page != null) await ref.read(widgetBridgeProvider).openPage(page);
  }

  Future<void> _restore() async {
    try {
      await ref.read(accessProvider.notifier).restore();
    } on ApiFailure catch (failure) {
      if (mounted) _say(failureText(Strings.of(context), failure), NoteKind.problem);
      return;
    }
    if (!mounted) return;
    final s = Strings.of(context);
    final own = ref.read(accessProvider).source == 'OWN';
    _say(own ? s.planRestored : s.planNothing, own ? NoteKind.done : NoteKind.info);
  }

  @override
  Widget build(BuildContext context) {
    final tried = _tried ?? (_plan == _Plan.free ? null : _plan.shown);
    final palette = molyPalettes[tried];
    return AnimatedTheme(
      duration: context.feedback,
      // Always made here. The theme that the app hands down has other kinds of text styles, and can't be faded into.
      data: palette == null
          ? molyTheme(context.moly.palette, accent: ref.watch(styleProvider).accent)
          : molyTheme(palette),
      child: Builder(
        builder: (context) => AnnotatedRegion(
          value: phoneEdges(dark: context.moly.palette.dark),
          child: MolyBackdrop(child: _page(context, tried)),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, String? tried) {
    final s = Strings.of(context);
    final access = ref.watch(accessProvider);
    final moly = ref.watch(molyProvider);
    final guest = moly.phase == Phase.guest;
    final pair = moly.pair;
    final name = planName(s, _plan.name);
    final offers = Catalog.offers.where((offer) => offer.plan == _plan.name);
    final offer = offers.where((offer) => offers.length == 1 || offer.period == _period.name).firstOrNull;
    final below = MediaQuery.paddingOf(context).bottom;
    final small = context.text.bodySmall!;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              RoomHeader(
                bar: const SizedBox.shrink(), // the arrow stays while the page is scrolled
                builder: (context, _) => pair != null
                    ? CoupleScene(
                        pair: pair,
                        room: tried,
                        bubbles: false,
                        closeness: 1,
                        outfit: Catalog.outfits.containsKey(tried) ? tried : null,
                      )
                    : InRoom(
                        room: tried ?? context.moly.palette.id,
                        top: 4,
                        child: MolyCharacter(look: _dressed(moly.profile!.look, tried), beat: 0),
                      ),
              ),
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Inset(
                          child: Semantics(header: true, child: Text(s.plansTitle, style: context.text.headlineMedium)),
                        ),
                        const SizedBox(height: MolyTokens.spaceXs),
                        Inset(child: Text(s.plansBody, style: small)),
                        const SizedBox(height: MolyTokens.spaceMd),
                        Inset(
                          child: SlidingChoice(
                            name: 'plan',
                            selected: _plan,
                            options: {for (final plan in _Plan.values) plan: planName(s, plan.name)},
                            onChoose: (plan) => setState(() {
                              _plan = plan;
                              _tried = null;
                            }),
                          ),
                        ),
                        const SizedBox(height: MolyTokens.spaceMd),
                        // Right below the two people who put them on.
                        Shelf(
                          name: 'plan-themes-${_plan.level.name}',
                          tile: 92,
                          selected: 0,
                          children: [
                            for (final MapEntry(key: id, value: level) in Catalog.themes.entries)
                              if (level == _plan.level)
                                PictureChoice(
                                  key: ValueKey('try-$id'),
                                  label: themeName(s, id),
                                  selected: id == (tried ?? context.moly.palette.id),
                                  onTap: () => setState(() => _tried = id),
                                  picture: Image.asset(
                                    'assets/images/room_$id.webp',
                                    fit: BoxFit.cover,
                                    cacheWidth: 276,
                                    excludeFromSemantics: true,
                                  ),
                                ),
                          ],
                        ),
                        const SizedBox(height: MolyTokens.spaceMd),
                        if (_notice(s, access) case final notice?) ...[
                          Inset(child: MolyPanel(child: Text(notice))),
                          const SizedBox(height: MolyTokens.spaceMd),
                        ],
                        _Details(
                          name: name,
                          price: _price(s, access, offer),
                          amount: access.shownPrices[offer?.id],
                          before: offer?.period == 'year' ? twelveMonths(access.shownPrices, _plan.name) : null,
                          current: access.plan == _plan.name,
                          // Also while the store is still being asked, so that nothing jumps when it answers.
                          periods: offers.length > 1 && (access.canBuy || access.shownPrices.isNotEmpty)
                              ? SlidingChoice(
                                  name: 'period',
                                  onCard: true,
                                  badges: {
                                    if (savedByYear(access.shownPrices, _plan.name) case final saved?)
                                      _Period.year: s.planSave(saved),
                                  },
                                  selected: _period,
                                  options: {_Period.month: s.planMonthly, _Period.year: s.planYearly},
                                  onChoose: (period) => setState(() => _period = period),
                                )
                              : null,
                          lines: _lines(s),
                        ),

                        Inset(child: MolyHeading(s.planWidgets)),
                        SizedBox(
                          height: 82,
                          child: ListView(
                            key: PageStorageKey('plan-widgets-${_plan.level.name}'),
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter),
                            children: [
                              for (final design in Catalog.widgets)
                                if (design.level == _plan.level)
                                  Padding(
                                    padding: const EdgeInsetsDirectional.only(end: 12),
                                    child: WidgetPicture(
                                      partner:
                                          pair?.partner ??
                                          Person(nickname: moly.profile!.nickname, look: moly.profile!.look),
                                      look: WidgetLook(design: design.id),
                                    ),
                                  ),
                            ],
                          ),
                        ),

                        Inset(child: MolyHeading(s.planCompare)),
                        _Compare(_plan.level, period: _period, prices: access.shownPrices),
                        const SizedBox(height: MolyTokens.spaceSm),
                        Inset(child: Text(s.planCompareNote, style: small)),
                        const SizedBox(height: MolyTokens.spaceLg),
                        for (final text in [s.planTerms, s.planLifetimeNote, s.planPrivacy]) ...[
                          Inset(
                            child: Text(text, style: context.text.labelSmall!.copyWith(fontWeight: FontWeight.w400)),
                          ),
                          const SizedBox(height: MolyTokens.spaceSm),
                        ],
                        if (access.renews && access.billing != 'SANDBOX')
                          TextButton(onPressed: _manage, child: Text(s.planManage)),
                        if (!guest) TextButton(onPressed: _restore, child: Text(s.planRestore)),
                        const LegalLinks(),
                        SizedBox(height: below + 140), // for the bar
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const ClockFade(),
          const SafeArea(child: MolyTopBar()),
          BottomBar(bar: _action(s, access, moly.phase, offer)),
        ],
      ),
    );
  }

  /// What can be done about the plan on screen. Nothing for one that someone already has.
  Widget? _action(Strings s, Access access, Phase phase, Offer? offer) {
    if (offer == null) {
      if (access.level != PlanLevel.free) return null;
      return FloatingBar(
        key: const ValueKey('stay'),
        child: MolyButton(s.planKeepFree, onPressed: () async => Navigator.of(context).pop()),
      );
    }
    if (_covered(access, offer)) return null;
    if (access.canBuy) {
      return FloatingBar(
        key: ValueKey('bar-${offer.id}'),
        hint: access.billing == 'SANDBOX' || ref.watch(phoneStoreProvider).test ? s.planTest : null,
        child: MolyButton(
          s.planBuy(planName(s, offer.plan)),
          key: ValueKey('buy-${offer.id}'),
          onPressed: () => _buy(offer),
        ),
      );
    }
    // Personalize is a tab, and tabs need somebody to be with, real or made up.
    final tabs = const [Phase.guest, Phase.exploring, Phase.paired].contains(phase);
    return FloatingBar(
      key: const ValueKey('later'),
      hint: s.planOffShort,
      child: tabs
          ? MolyButton(s.planOpenPersonalize, onPressed: () async => context.go('/personalize'))
          : MolyButton(s.planKeepFree, onPressed: () async => Navigator.of(context).pop()),
    );
  }

  /// Whether there is nothing left to buy in this offer, because either of the two has it already.
  static bool _covered(Access access, Offer offer) {
    // Someone on a running plan may still choose the one that never ends.
    final lifetime = access.source == 'OWN' && offer.period == 'lifetime' && access.until != null;
    return access.level != PlanLevel.free && access.level.index >= offer.level.index && !lifetime;
  }

  /// An avatar would cover the outfit.
  static Look _dressed(Look look, String? outfit) =>
      Catalog.outfits.containsKey(outfit) ? look.without('avatar').with_('outfitColor', outfit!) : look;

  String? _price(Strings s, Access access, Offer? offer) {
    if (offer == null) return s.planFree;
    final price = access.shownPrices[offer.id];
    return switch (offer.period) {
      'lifetime' => price == null ? s.planOnce : s.planOncePrice(price),
      _ when price == null => null,
      'month' => s.planPerMonth(price),
      _ => s.planPerYear(price),
    };
  }

  /// Counted from the catalog that also draws the locks, so the page can't promise something else.
  List<String> _lines(Strings s) {
    final level = _plan.level;
    int adds(Iterable<PlanLevel> needs) => needs.where((needed) => needed == level).length;
    final widgets = adds(Catalog.widgets.map((w) => w.level));
    final frames = adds(Catalog.frames.values);
    return switch (_plan) {
      _Plan.free => [
        s.planFreeBody,
        s.planLine(widgets, adds(Catalog.themes.values), adds(Catalog.rooms.values)),
        s.planLineMore(frames, 0, Catalog.presets[level]!),
      ],
      _Plan.lifetime => [s.planLifetime, s.planNoSubscription, s.planCovers],
      _ => [
        s.planAll(planName(s, _Plan.values[_plan.index - 1].name)),
        s.planMoreThemes(adds(Catalog.themes.values)),
        s.planMoreThings(frames, adds(Catalog.outfits.values)),
        s.planMoreWidgets(widgets),
        s.planMorePresets(Catalog.presets[level]!),
        if (level == Catalog.customAccent) s.planCustom,
        s.planCovers,
      ],
    };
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
      _ => null,
    };
  }
}

/// One plan in words.
class _Details extends StatelessWidget {
  const _Details({
    required this.name,
    required this.price,
    required this.amount,
    required this.before,
    required this.current,
    required this.periods,
    required this.lines,
  });

  final String name;
  final String? price;

  /// The part of [price] that is larger.
  final String? amount;

  /// What the same time costs without the discount.
  final String? before;
  final bool current;
  final Widget? periods;
  final List<String> lines;

  @override
  Widget build(BuildContext context) => CardList(
    children: [
      Padding(
        padding: const EdgeInsets.all(MolyTokens.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Name and price share a line, so that the price can be seen before anyone scrolls.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: MolyTokens.spaceSm,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: MolyTokens.spaceSm,
                  children: [
                    Text(name, style: context.text.titleMedium!.copyWith(fontSize: 24, height: 30 / 24)),
                    if (current) const _Yours(),
                  ],
                ),
                if (price case final price?)
                  AnimatedSwitcher(
                    duration: context.feedback,
                    layoutBuilder: (shown, leaving) =>
                        Stack(alignment: AlignmentDirectional.centerEnd, children: [...leaving, ?shown]),
                    child: _Price(price, amount: amount, before: before, key: ValueKey(price)),
                  ),
              ],
            ),
            if (periods != null) ...[const SizedBox(height: MolyTokens.spaceSm), periods!],
            const SizedBox(height: 12),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Padding(padding: const EdgeInsets.only(top: 1), child: _Check(context.moly.fill)),
                    Expanded(
                      child: Text(line, style: context.text.bodySmall!.copyWith(fontSize: 15, height: 21 / 15)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

/// Marks the plan that someone has.
class _Yours extends StatelessWidget {
  const _Yours();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(color: context.moly.fill, shape: const StadiumBorder()),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Text(
        Strings.of(context).planCurrent,
        style: context.text.labelSmall!.copyWith(color: context.colors.onPrimary, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

/// A price in words, with a larger [amount]. Languages put the amount in different places. [before] is crossed out in
/// front of it, which nobody can hear, so it is also said.
class _Price extends StatelessWidget {
  const _Price(this.words, {required this.amount, required this.before, super.key});

  final String words;
  final String? amount;
  final String? before;

  @override
  Widget build(BuildContext context) {
    final at = amount == null ? -1 : words.indexOf(amount!);
    return Text.rich(
      TextSpan(
        style: context.text.labelLarge!.copyWith(color: context.colors.primary),
        children: [
          if (before != null) ...[
            TextSpan(
              text: before,
              style: TextStyle(
                color: context.colors.onSecondary.withValues(alpha: 0.7),
                fontWeight: FontWeight.w400,
                decoration: TextDecoration.lineThrough,
                decorationThickness: 1.5,
              ),
            ),
            const TextSpan(text: '  '),
          ],
          if (at < 0)
            TextSpan(text: words)
          else ...[
            TextSpan(text: words.substring(0, at)),
            TextSpan(
              text: amount,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            TextSpan(text: words.substring(at + amount!.length)),
          ],
        ],
      ),
      semanticsLabel: before == null ? null : Strings.of(context).planInstead(words, before!),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 10,
    backgroundColor: color,
    child: Icon(Icons.check_rounded, size: 14, color: context.colors.onPrimary),
  );
}

/// What is in each plan, side by side. The column of the plan on screen stands out.
class _Compare extends StatelessWidget {
  const _Compare(this.shown, {required this.period, required this.prices});

  final PlanLevel shown;
  final _Period period;
  final Map<String, String> prices;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final names = [for (final level in PlanLevel.values) planName(s, level.name)];
    Object upTo(Iterable<PlanLevel> needs, PlanLevel level) =>
        needs.where((needed) => needed.index <= level.index).length;
    String? price(PlanLevel level) =>
        prices[Catalog.offers
            .where((offer) => offer.plan == level.name && offer.period == period.name)
            .firstOrNull
            ?.id];
    final rows = <(String, Object? Function(PlanLevel level))>[
      if (prices.isNotEmpty) (period == _Period.month ? s.planRowMonth : s.planRowYear, price),
      (s.planRowMoments, (_) => true),
      (s.planRowWidgets, (level) => upTo(Catalog.widgets.map((w) => w.level), level)),
      (s.planRowThemes, (level) => upTo(Catalog.themes.values, level)),
      (s.planRowFrames, (level) => upTo(Catalog.frames.values, level)),
      (s.outfitSets, (level) => upTo(Catalog.outfits.values, level)),
      (s.planRowPresets, (level) => Catalog.presets[level]!),
      (s.accent, (level) => level.index >= Catalog.customAccent.index),
      (s.schedule, (level) => level.index >= Catalog.schedule.index),
    ];
    final words = context.text.labelSmall!;
    Widget cell(PlanLevel level, Widget child) => Expanded(
      flex: 20,
      child: ColoredBox(
        color: level == shown ? context.moly.fill.withValues(alpha: 0.12) : Colors.transparent,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          ),
        ),
      ),
    );
    Widget row(String label, List<Widget> cells, {String? spoken}) => Semantics(
      label: spoken,
      excludeSemantics: true,
      child: IntrinsicHeight(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 42),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 40,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(MolyTokens.spaceMd, 8, 4, 8),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(label, style: words.copyWith(fontWeight: FontWeight.w400)),
                  ),
                ),
              ),
              ...cells,
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
    String said(Object? value) => switch (value) {
      null => s.planFree,
      true => s.planHas,
      false || 0 => s.planHasNot,
      _ => '$value',
    };
    return CardList(
      children: [
        row('', [
          for (final (i, level) in PlanLevel.values.indexed)
            cell(level, Text(names[i], style: words.copyWith(fontWeight: FontWeight.w700))),
        ]),
        for (final (label, value) in rows)
          row(
            label,
            [
              for (final level in PlanLevel.values)
                cell(level, switch (value(level)) {
                  true => _Check(context.moly.fill),
                  null ||
                  false ||
                  0 => Text('–', style: words.copyWith(color: context.colors.onSecondary.withValues(alpha: 0.5))),
                  final number => Text('$number', style: words.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
                }),
            ],
            spoken:
                '$label. ${[for (final (i, level) in PlanLevel.values.indexed) '${names[i]}: ${said(value(level))}'].join(', ')}',
          ),
      ],
    );
  }
}
