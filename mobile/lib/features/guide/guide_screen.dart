import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/guide.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/liveliness.dart';
import '../../shared/components/couple_scene.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/sections.dart';
import 'guide_steps.dart';

/// How much of the guide someone wants to see.
enum GuidePart {
  /// All of it, for someone new.
  all,

  /// Only the widget: how it looks, and how it gets onto the home screen.
  widget,

  /// Only how it gets there.
  steps;

  static GuidePart byName(String? name) => values.asNameMap()[name] ?? all;
}

/// Moly in a few pictures. Opens by itself once, before home, and later when asked for. It can be left at any time.
class GuideScreen extends ConsumerStatefulWidget {
  const GuideScreen({this.part = GuidePart.all, this.at = 0, super.key});

  final GuidePart part;

  /// The page to begin with, counted from 0.
  final int at;

  @override
  ConsumerState<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends ConsumerState<GuideScreen> with SingleTickerProviderStateMixin {
  late int _page = widget.at;
  late final _pages = PageController(initialPage: widget.at);
  late final _shown = AnimationController(vsync: this, duration: const Duration(milliseconds: 220), value: 1);
  late final _soft = CurvedAnimation(parent: _shown, curve: Curves.easeInOut);

  @override
  void dispose() {
    _pages.dispose();
    _soft.dispose();
    _shown.dispose();
    super.dispose();
  }

  /// Only a finger moves the pages sideways. With a button they fade, like everywhere in Moly.
  Future<void> _go(int page) async {
    setState(() => _page = page);
    if (!MediaQuery.disableAnimationsOf(context)) await _shown.reverse();
    if (!mounted) return;
    _pages.jumpToPage(_page);
    if (_shown.value < 1) unawaited(_shown.forward());
  }

  /// Back to where it was opened, or home after the first time.
  void _leave({String? to}) {
    ref.read(guideProvider.notifier).finish();
    to == null && context.canPop() ? context.pop() : context.go(to ?? '/home');
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final (:pair, :previewing) = ref.watch(molyProvider.select((m) => (pair: m.pair, previewing: m.previewing)));
    if (pair == null) return const Scaffold();
    final iPhone = Theme.of(context).platform == TargetPlatform.iOS;
    final steps = GuideStep.of(s, iPhone: iPhone);
    final pages = [
      if (widget.part == GuidePart.all) ...[
        _GuidePage(picture: _Sharing(pair.kinds), title: s.shareMoment, body: s.guideShareBody),
        _GuidePage(picture: const _Love(), title: s.guideLove, body: s.guideLoveBody),
      ],
      if (widget.part != GuidePart.steps)
        _GuidePage(
          picture: iPhone ? const GuideCouple() : const GuidePhone('android_home'),
          title: s.widgetOnHome,
          body: s.widgetHint(pair.partner.nickname),
        ),
      for (final (i, step) in steps.indexed)
        _GuidePage(picture: GuidePhone.step(step), number: i + 1, title: step.title, body: step.body),
    ];
    final last = _page >= pages.length - 1;
    // Android's widgets are added on the Widgets page. Without a partner there is nothing to add yet.
    final onward = !iPhone && !previewing;
    final look = pages.length - steps.length - 1;
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (popped, _) => popped ? null : _go(_page - 1),
      child: Scaffold(
        body: Stack(
          children: [
            if (iPhone && !context.moly.palette.dark)
              Positioned.fill(
                child: AnimatedOpacity(
                  key: const ValueKey('bright'),
                  opacity: _page >= look ? 1 : 0,
                  duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PageFade.duration,
                  child: const _Bright(),
                ),
              ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 50,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceSm),
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            // The last page has its own way out.
                            child: IgnorePointer(
                              ignoring: last,
                              child: ExcludeSemantics(
                                excluding: last,
                                child: AnimatedOpacity(
                                  opacity: last ? 0 : 1,
                                  duration: context.feedback,
                                  child: MediaQuery.withClampedTextScaling(
                                    maxScaleFactor: 1.4,
                                    child: TextButton(
                                      key: const ValueKey('skip'),
                                      onPressed: _leave,
                                      child: Text(s.guideSkip),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: FadeTransition(
                          opacity: _soft,
                          child: PageView(
                            controller: _pages,
                            onPageChanged: (page) => setState(() => _page = page),
                            children: pages,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          MolyTokens.spaceLg,
                          14,
                          MolyTokens.spaceLg,
                          MolyTokens.spaceMd,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: MolyTokens.spaceMd,
                          children: [
                            _Dots(at: _page, of: pages.length),
                            MolyButton(
                              last
                                  ? (onward ? s.guideOpen : s.done)
                                  : _page == look
                                  ? s.guideHow
                                  : s.guideNext,
                              key: const ValueKey('next'),
                              onPressed: () async =>
                                  last ? _leave(to: onward ? '/widgets' : null) : unawaited(_go(_page + 1)),
                            ),
                          ],
                        ),
                      ),
                    ],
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

/// Behind the phones. Their screens are pink, and would disappear on the strong ground of the other pages.
class _Bright extends StatelessWidget {
  const _Bright();

  @override
  Widget build(BuildContext context) {
    final surface = context.colors.surface;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(surface, Colors.white, 0.55)!, surface],
        ),
      ),
    );
  }
}

/// A picture with a few words below. The picture takes the room that the words leave. Large words make the page scroll.
class _GuidePage extends StatelessWidget {
  const _GuidePage({required this.picture, required this.title, this.body, this.number});

  final Widget picture;
  final String title;
  final String? body;
  final int? number;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Column(
          children: [
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 220),
                // Has no height of its own, so that only the words decide whether the page has to scroll.
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [Positioned.fill(child: picture)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(MolyTokens.spaceLg, 18, MolyTokens.spaceLg, 0),
              child: Column(
                spacing: 6,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 10,
                    children: [
                      if (number case final number?) StepNumber(number, size: 30),
                      Flexible(
                        child: Semantics(
                          header: true,
                          child: Text(title, style: context.text.headlineMedium, textAlign: TextAlign.center),
                        ),
                      ),
                    ],
                  ),
                  if (body case final body?) Text(body, textAlign: TextAlign.center),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// What sharing looks like: the moments take turns, and a girl shows each one to her boyfriend. The same two as in every
/// other picture here, whoever is looking.
class _Sharing extends StatefulWidget {
  const _Sharing(this.kinds);

  /// What can be shared on this server.
  final List<StatusKind> kinds;

  static final _mia = Look(const {'base': 'bun', 'skin': 'honey', 'hairColor': 'chestnut', 'outfitColor': 'pink'});
  static final _leo = Look(const {'base': 'kit', 'skin': 'peach', 'hairColor': 'espresso', 'outfitColor': 'charcoal'});

  @override
  State<_Sharing> createState() => _SharingState();
}

class _SharingState extends State<_Sharing> {
  /// The first four that can be shared here.
  late final _kinds = const [
    StatusKind.loveYou,
    StatusKind.freeForCall,
    StatusKind.eating,
    StatusKind.sleeping,
    StatusKind.missingYou,
    StatusKind.awake,
  ].where(widget.kinds.contains).take(4).toList();
  int _at = 0;
  Timer? _turns;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _turns?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) return;
    _turns = Timer.periodic(const Duration(milliseconds: 2400), (_) => setState(() => _at = (_at + 1) % _kinds.length));
  }

  @override
  void dispose() {
    _turns?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _kinds[_at];
    final now = DateTime.now();
    final couple = Pair(
      id: 'guide',
      revision: 0,
      serverTime: now,
      me: Person(
        nickname: 'Mia',
        look: _Sharing._mia,
        status: Status(kind: shown, createdAt: now, expiresAt: now.add(shown.usual), version: 0),
      ),
      partner: Person(nickname: 'Leo', look: _Sharing._leo),
      myStatusVersion: 0,
      paused: false,
      gesture: null,
      raw: const {},
    );
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceLg),
        child: Column(
          spacing: 14,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: CoupleScene(pair: couple),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6), // the chosen one is larger
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final kind in _kinds)
                    AnimatedScale(
                      scale: kind == shown ? 1.12 : 1,
                      duration: context.feedback * 2,
                      curve: Curves.easeOutBack,
                      child: AnimatedContainer(
                        duration: context.feedback,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: context.colors.secondary,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: kind == shown ? context.moly.fill : context.colors.secondary,
                            width: 2.5,
                          ),
                        ),
                        child: MomentPicture(kind, size: 46),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The two of you, and what can be sent with one tap. The four drawings pop up one after another.
class _Love extends StatelessWidget {
  const _Love();

  static const _around = [
    ('hug', Alignment(-1, -0.72)),
    ('kiss', Alignment(1, -0.86)),
    ('misstoo', Alignment(-0.94, 0.5)),
    ('hi', Alignment(1, 0.34)),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side = min(box.maxWidth - 2 * MolyTokens.spaceLg, box.maxHeight);
      final sign = side * 0.21;
      return Center(
        child: SizedBox.square(
          dimension: side,
          child: TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: 1),
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 1300),
            builder: (context, t, couple) => Stack(
              children: [
                couple!,
                for (final (i, (name, place)) in _around.indexed)
                  Align(
                    alignment: place,
                    child: Transform.scale(
                      scale: Interval(0.16 + 0.14 * i, 0.55 + 0.14 * i, curve: Curves.easeOutBack).transform(t),
                      child: Container(
                        width: sign,
                        height: sign,
                        decoration: BoxDecoration(
                          color: Color.lerp(context.colors.secondary, Colors.white, 0.6),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 16,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Center(child: MomentIcon(name, size: sign * 0.66)),
                      ),
                    ),
                  ),
              ],
            ),
            child: Center(
              child: SizedBox.square(dimension: side * 0.8, child: const LivelyAsset('assets/images/couple.webp')),
            ),
          ),
        ),
      );
    },
  );
}

/// How far the guide is.
class _Dots extends StatelessWidget {
  const _Dots({required this.at, required this.of});

  final int at;
  final int of;

  @override
  Widget build(BuildContext context) => Semantics(
    label: Strings.of(context).stepOf(at + 1, of),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 7,
      children: [
        for (var i = 0; i < of; i++)
          AnimatedContainer(
            duration: context.feedback,
            width: i == at ? 22 : 8,
            height: 8,
            decoration: ShapeDecoration(
              color: i == at ? context.moly.fill : context.colors.primary.withValues(alpha: 0.22),
              shape: const StadiumBorder(),
            ),
          ),
      ],
    ),
  );
}
