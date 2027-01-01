/// What the pages about Hearts share.
library;

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/hearts.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/liveliness.dart';
import '../../shared/components/moly_character.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/needs_partner.dart';

extension ItemWords on ShopItem {
  String label(Strings s) => switch (this) {
    ShopItem.bunny => s.itemBunny,
    ShopItem.moon => s.itemMoon,
    ShopItem.cocoa => s.itemCocoa,
    ShopItem.tulip => s.itemTulip,
    ShopItem.bow => s.itemBow,
    ShopItem.earmuffs => s.itemEarmuffs,
  };
}

extension AchievementWords on Achievement {
  String label(Strings s) => switch (this) {
    Achievement.hello => s.achieveHello,
    Achievement.hugs => s.achieveHugs,
    Achievement.week => s.achieveWeek,
    Achievement.nights => s.achieveNights,
    Achievement.close => s.achieveClose,
  };

  /// What to do for it. The [goal] is the server's.
  String body(Strings s, int goal) => switch (this) {
    Achievement.hello => s.achieveHelloBody,
    Achievement.hugs => s.achieveHugsBody(goal),
    Achievement.week => s.achieveWeekBody(goal),
    Achievement.nights => s.achieveNightsBody(goal),
    Achievement.close => s.achieveCloseBody(goal),
  };

  String get picture => switch (this) {
    Achievement.hello => 'assets/images/moment_missing.webp',
    Achievement.hugs => 'assets/images/moment_needhug.webp',
    Achievement.week => 'assets/hearts/flame.webp',
    Achievement.nights => 'assets/images/moment_sleeping.webp',
    Achievement.close => 'assets/hearts/trio.webp',
  };
}

/// With a real minus, which is as wide as the plus.
String heartsText(int count, {bool signed = false}) =>
    '${count < 0
        ? '−'
        : signed
        ? '+'
        : ''}${count.abs()}';

/// Whoever looks around without an account has no wallet.
final hasWalletProvider = Provider((ref) => ref.watch(heartsProvider.select((hearts) => hearts != null)));

/// Without a connection nothing can be earned, spent or bought. The server has to say yes to each of them.
final heartsOfflineProvider = Provider((ref) => ref.watch(molyProvider.select((s) => s.offline)));

/// A small picture that says nothing by itself.
class HeartsPicture extends StatelessWidget {
  const HeartsPicture(this.asset, {required this.size, super.key});

  const HeartsPicture.gem({required this.size, super.key}) : asset = 'assets/hearts/heart.webp';

  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    asset,
    width: size,
    height: size,
    cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}

/// An amount with the gem in front of it.
class HeartCount extends StatelessWidget {
  const HeartCount(this.count, {this.size = 17, this.color, this.signed = false, super.key});

  final int count;
  final double size;
  final Color? color;
  final bool signed;

  @override
  Widget build(BuildContext context) => Semantics(
    label: Strings.of(context).heartsNumber(count),
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: size * 0.35,
      children: [
        HeartsPicture.gem(size: MediaQuery.textScalerOf(context).scale(size * 1.15)),
        Text(
          heartsText(count, signed: signed),
          maxLines: 1,
          style: context.text.labelLarge!.copyWith(
            fontSize: size,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}

/// Counts up or down to its number whenever that changes.
class CountingHearts extends StatelessWidget {
  const CountingHearts(this.count, {required this.builder, super.key});

  final int count;
  final Widget Function(BuildContext context, int shown) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(end: count.toDouble()),
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 700),
    curve: Curves.easeOutCubic,
    builder: (context, now, _) => builder(context, now.round()),
  );
}

/// Grows for a moment when [value] becomes larger.
class PopsWith extends StatefulWidget {
  const PopsWith({required this.value, required this.child, super.key});

  final int value;
  final Widget child;

  @override
  State<PopsWith> createState() => _PopsWithState();
}

class _PopsWithState extends State<PopsWith> with SingleTickerProviderStateMixin {
  late final _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));

  @override
  void didUpdateWidget(PopsWith old) {
    super.didUpdateWidget(old);
    if (widget.value > old.value && !MediaQuery.disableAnimationsOf(context)) _pop.forward(from: 0);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pop,
    builder: (context, child) => Transform.scale(scale: 1 + 0.32 * sin(pi * _pop.value), child: child),
    child: widget.child,
  );
}

/// What someone has, always in the same place. Leads to where there are more.
class BalancePill extends ConsumerWidget {
  const BalancePill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(heartsProvider.select((hearts) => hearts?.balance));
    if (balance == null) return const SizedBox.shrink();
    final ready = ref.watch(heartsProvider.select((hearts) => hearts?.readyCount ?? 0));
    final screen = MediaQuery.sizeOf(context).width;
    final s = Strings.of(context);
    return Semantics(
      button: true,
      label: '${s.heartsBalanceSpoken(balance)}${ready > 0 ? '. ${s.collectReady(ready)}' : ''}',
      excludeSemantics: true,
      onTap: () => context.push('/hearts'),
      child: GestureDetector(
        key: const ValueKey('balance'),
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push('/hearts'),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3, // the bar keeps its height
          child: Container(
            // As far from the edge as a round button, whose tap area is larger than it looks.
            padding: const EdgeInsetsDirectional.only(end: (MolyTokens.minTapSize - barHeight) / 2),
            // The name Moly stands in the middle of the same bar.
            constraints: BoxConstraints(minHeight: MolyTokens.minTapSize, maxWidth: max(68, screen / 2 - 72)),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                height: barHeight,
                padding: const EdgeInsetsDirectional.only(start: 9.5, end: 7.5),
                decoration: ShapeDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      context.colors.secondary,
                      Color.alphaBlend(context.moly.heart.withValues(alpha: 0.035), context.colors.secondary),
                    ],
                  ),
                  shape: StadiumBorder(side: BorderSide(color: softRim(context), width: 1.1)),
                ),
                child: Row(
                  children: [
                    PopsWith(value: balance, child: const HeartsPicture.gem(size: 19)),
                    const SizedBox(width: 5),
                    CountingHearts(
                      balance,
                      builder: (context, shown) => Text(
                        heartsText(shown),
                        style: context.text.labelLarge!.copyWith(
                          fontSize: 17,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          letterSpacing: context.text.labelLarge!.letterSpacing! - 0.6,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    SoftPlus(dot: ready > 0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A plus on a pale round button. The [dot] says that something waits. It sits in a bite out of the button's edge.
class SoftPlus extends StatelessWidget {
  const SoftPlus({this.dot = false, this.size = 25, super.key});

  final bool dot;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _Plus(sign: context.moly.berry, tint: context.moly.heart, rim: softRim(context), dot: dot),
    ),
  );
}

/// The fine light line around what lies on a picture.
Color softRim(BuildContext context) =>
    Color.lerp(context.colors.secondary, Colors.white, context.moly.palette.dark ? 0.14 : 0.7)!;

class _Plus extends CustomPainter {
  const _Plus({required this.sign, required this.tint, required this.rim, required this.dot});

  final Color sign;
  final Color tint;
  final Color rim;
  final bool dot;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 28;
    final middle = size.center(Offset.zero);
    final corner = middle + Offset(11.2, -11.2) * unit;
    // A real bite: what is behind the button shows around the dot, whatever that is.
    Path round(Offset center, double radius) {
      final whole = Path()..addOval(Rect.fromCircle(center: center, radius: radius * unit));
      if (!dot) return whole;
      final bite = Path()..addOval(Rect.fromCircle(center: corner, radius: 6.1 * unit));
      return Path.combine(PathOperation.difference, whole, bite);
    }

    final ground = Rect.fromCircle(center: middle, radius: 13 * unit);
    canvas
      ..drawPath(round(middle + Offset(0, 0.55 * unit), 13.7), Paint()..color = tint.withValues(alpha: 0.22))
      ..drawPath(round(middle, 13.7), Paint()..color = rim)
      ..drawPath(
        round(middle, 13),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tint.withValues(alpha: 0.06), tint.withValues(alpha: 0.14)],
          ).createShader(ground),
      );
    final line = Paint()
      ..color = sign
      ..strokeWidth = 3.2 * unit
      ..strokeCap = StrokeCap.round;
    final arm = 5.75 * unit;
    canvas
      ..drawLine(middle - Offset(arm, 0), middle + Offset(arm, 0), line)
      ..drawLine(middle - Offset(0, arm), middle + Offset(0, arm), line);
    if (dot) canvas.drawCircle(corner, 4.2 * unit, Paint()..color = sign);
  }

  @override
  bool shouldRepaint(_Plus old) => old.sign != sign || old.tint != tint || old.rim != rim || old.dot != dot;
}

/// A large picture with a few sparkles around it. It floats a little, unless someone asked for less motion.
class Treasure extends ConsumerStatefulWidget {
  Treasure(String asset, {required double size, Key? key})
    : this.of(
        HeartsPicture(asset, size: size),
        size: size,
        key: key,
      );

  const Treasure.of(this.child, {required this.size, super.key});

  final Widget child;
  final double size;

  @override
  ConsumerState<Treasure> createState() => _TreasureState();
}

class _TreasureState extends ConsumerState<Treasure> with SingleTickerProviderStateMixin {
  late final _time = AnimationController(vsync: this, duration: const Duration(seconds: 5));

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alive = ref.watch(livelyProvider) && !MediaQuery.disableAnimationsOf(context);
    if (alive && !_time.isAnimating) _time.repeat();
    if (!alive && _time.isAnimating) _time.stop();
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size * 1.5,
          height: widget.size * 1.06,
          child: AnimatedBuilder(
            animation: _time,
            builder: (context, picture) => CustomPaint(
              painter: _Sparkles(_time.value, context.moly.heart),
              child: Transform.translate(
                offset: Offset(0, widget.size * 0.014 * sin(2 * pi * _time.value)),
                child: picture,
              ),
            ),
            child: Center(
              child: SizedBox.square(dimension: widget.size, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

class _Sparkles extends CustomPainter {
  const _Sparkles(this.time, this.color);

  final double time;
  final Color color;

  /// Where each one is, how large, whether it is white, and when it shines.
  static const _stars = [
    (x: 0.07, y: 0.30, size: 0.050, white: true, at: 0.0),
    (x: 0.14, y: 0.19, size: 0.022, white: false, at: 0.3),
    (x: 0.95, y: 0.56, size: 0.058, white: true, at: 0.55),
    (x: 0.87, y: 0.70, size: 0.024, white: false, at: 0.8),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final star in _stars) {
      final shine = 0.5 + 0.5 * cos(2 * pi * (time - star.at));
      final center = Offset(size.width * star.x, size.height * star.y);
      final reach = size.width * star.size * (0.75 + 0.25 * shine);
      final path = Path()..moveTo(center.dx, center.dy - reach);
      for (var i = 1; i <= 4; i++) {
        final angle = -pi / 2 + i * pi / 2;
        final tip = center + Offset(cos(angle), sin(angle)) * reach;
        path.quadraticBezierTo(center.dx, center.dy, tip.dx, tip.dy);
      }
      canvas.drawPath(path, Paint()..color = (star.white ? Colors.white : color).withValues(alpha: 0.45 + 0.5 * shine));
    }
  }

  @override
  bool shouldRepaint(_Sparkles old) => old.time != time || old.color != color;
}

/// A few words in a small capsule: a price, or that something is someone's own.
class HeartsTag extends StatelessWidget {
  const HeartsTag({required this.child, this.strong = false, super.key});

  final Widget child;
  final bool strong;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    // All equally high, whatever is in them, so that what stands above them lines up.
    constraints: BoxConstraints(minHeight: 10 + MediaQuery.textScalerOf(context).scale(23)),
    decoration: ShapeDecoration(
      color: strong
          ? context.moly.fill
          : Color.alphaBlend(context.moly.heart.withValues(alpha: 0.12), context.colors.secondary),
      shape: const StadiumBorder(),
    ),
    child: Align(widthFactor: 1, heightFactor: 1, child: child),
  );
}

/// For what can be seen already, and not used yet.
class SoonTag extends StatelessWidget {
  const SoonTag({super.key});

  @override
  Widget build(BuildContext context) => HeartsTag(
    child: Text(Strings.of(context).soon, style: buttonFont(15).copyWith(color: context.colors.primary)),
  );
}

/// What an item looks like. An avatar is shown with someone's own skin and hair, as they would wear it.
class ItemPicture extends ConsumerWidget {
  const ItemPicture(this.item, {super.key});

  final ShopItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = ref.watch(molyProvider.select((state) => state.profile?.look));
    return item.drawn && look != null
        ? MolyCharacter(look: look.with_('avatar', item.name))
        : Image.asset(item.picture, cacheWidth: 640, excludeFromSemantics: true);
  }
}

/// What an item costs, or whose it is.
class ItemTag extends ConsumerWidget {
  const ItemTag(this.item, {super.key});

  final ShopItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    if (ref.watch(heartsProvider.select((hearts) => hearts?.owned.contains(item) ?? false))) {
      final worn = ref.watch(wornProvider).contains(item);
      return OwnTag(worn ? s.itemWorn : s.itemOwned, strong: worn);
    }
    if (ref.watch(priceProvider(item)) case final price?) return HeartsTag(child: HeartCount(price));
    return HeartsTag(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Icon(Icons.schedule_rounded, size: 16, color: context.colors.onSurface),
          Flexible(
            child: Text(s.shopSoon, style: context.text.labelMedium!.copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class OwnTag extends StatelessWidget {
  const OwnTag(this.words, {required this.strong, super.key});

  final String words;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final color = strong ? context.colors.onPrimary : context.colors.primary;
    return HeartsTag(
      strong: strong,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(Icons.check_rounded, size: 17, color: color),
          Flexible(
            child: Text(
              words,
              style: context.text.labelMedium!.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// One thing in the shop or in the collection: its picture, its name and a tag.
class ItemCard extends StatelessWidget {
  const ItemCard({
    required this.name,
    required this.picture,
    required this.ground,
    required this.tag,
    required this.onTap,
    super.key,
  });

  ItemCard.of(ShopItem item, {required Strings s, required VoidCallback onTap, Key? key})
    : this(
        name: item.label(s),
        picture: ItemPicture(item),
        ground: Color(item.ground),
        tag: ItemTag(item),
        onTap: onTap,
        key: key,
      );

  final String name;
  final Widget picture;
  final Color ground;
  final Widget tag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: Material(
        color: context.colors.secondary,
        borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(7, 7, 7, 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(MolyTokens.radiusPanel - 7),
                  child: ColoredBox(
                    color: ground,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Padding(padding: const EdgeInsets.all(10), child: picture),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 9, 4, 7),
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: context.text.labelLarge!.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                tag,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Cards in two columns, or in one where the words are very large.
class CardGrid extends StatelessWidget {
  const CardGrid({required this.children, super.key});

  final List<Widget> children;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final columns = MediaQuery.textScalerOf(context).scale(1) > 1.5 ? 1 : 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        for (var i = 0; i < children.length; i += columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _gap,
              children: [
                for (var k = i; k < i + columns; k++)
                  Expanded(child: k < children.length ? children[k] : const SizedBox()),
              ],
            ),
          ),
      ],
    );
  }
}

/// Stands where a button was, and isn't one.
class Said extends StatelessWidget {
  const Said(this.icon, this.words, {super.key});

  /// Null while something is on its way.
  final IconData? icon;
  final String words;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onSurface.withValues(alpha: 0.86);
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: MolyTokens.spaceSm),
        decoration: ShapeDecoration(
          color: context.colors.onSurface.withValues(alpha: 0.07),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: MolyTokens.spaceSm,
          children: [
            icon == null
                ? SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: color))
                : Icon(icon, size: 19, color: color),
            Flexible(
              child: Text(
                words,
                textAlign: TextAlign.center,
                style: buttonFont(16).copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Earning, spending and buying need an account. Says so and leads there. True when nothing can go on.
bool needsWallet(BuildContext context, WidgetRef ref) {
  if (ref.read(hasWalletProvider)) return false;
  showNote(context, Strings.of(context).heartsSignIn);
  connect(context, ref);
  return true;
}

/// For what can't be shown without a wallet. It waits for the first answer, and says when there is no connection.
class WithWallet extends ConsumerWidget {
  const WithWallet(this.name, {required this.builder, super.key});

  final String name;
  final Widget Function(BuildContext context, WidgetRef ref, Hearts hearts) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hearts = ref.watch(heartsProvider);
    if (hearts != null) return builder(context, ref, hearts);
    return HeartsPage(
      name,
      children: [
        const SizedBox(height: 96),
        Center(
          child: ref.watch(heartsOfflineProvider)
              ? Text(Strings.of(context).offlineShort, style: context.text.bodySmall)
              : const CircularProgressIndicator(),
        ),
      ],
    );
  }
}

/// A page about Hearts: its name in the bar, and what someone has at the right.
class HeartsPage extends StatelessWidget {
  const HeartsPage(this.name, {required this.children, this.trailing = const BalancePill(), super.key});

  final String name;
  final Widget trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => MolyPage(heading: name, trailing: trailing, children: children);
}
