import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/character_art.dart';
import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/appearance.dart';
import '../../core/state/intro.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';

/// How Moly opens. The phone itself shows a still heart first. This starts with the same heart in the same place, lets
/// it beat, and brings the name, a few words and small hearts to it. It keeps its colours in every theme, because the
/// phone's picture can't know which one was chosen.
///
/// Stays longer only when the phone knows nothing yet and there is no connection.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  static const _length = Duration(milliseconds: 2300);

  late final _intro = AnimationController(vsync: this, duration: _length);

  /// Goes on while there is still something to wait for.
  late final _waiting = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void initState() {
    super.initState();
    _intro.addStatusListener((status) {
      if (!status.isCompleted) return;
      // Not while the tree is being built.
      scheduleMicrotask(() {
        if (!mounted) return;
        ref.read(introProvider.notifier).finish();
        if (!MediaQuery.disableAnimationsOf(context) && !ref.read(molyProvider).offline) _waiting.repeat();
      });
    });
    ref.read(introProvider) ? _intro.forward() : _intro.value = 1;
  }

  bool _fetching = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_fetching) return;
    _fetching = true;
    ref.listenManual(molyProvider, (_, moly) => _fetch(moly), fireImmediately: true);
  }

  /// Gets the pictures of the page that comes next while the opening plays. Otherwise they would pop up one by one.
  void _fetch(MolyState moly) {
    void picture(String name) => unawaited(precacheImage(AssetImage('assets/images/$name.webp'), context));
    if (moly.phase == Phase.signedOut) picture('couple');
    final pair = moly.pair;
    if (pair == null || _fetchedFor == pair) return;
    _fetchedFor = pair;
    picture('room_${ref.read(styleProvider).roomAt(MediaQuery.platformBrightnessOf(context), DateTime.now())}');
    for (final kind in pair.kinds) {
      picture('moment_${kind.icon}');
    }
    for (final person in [pair.me, pair.partner]) {
      // Listening keeps the drawn character until the next page asks for it.
      ref.listenManual(characterImageProvider((person.look, Pose.of(person.status))), (_, _) {});
    }
  }

  Pair? _fetchedFor;

  @override
  void dispose() {
    _intro.dispose();
    _waiting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playing = ref.watch(introProvider);
    final offline = ref.watch(molyProvider.select((m) => m.offline));
    if (offline) _waiting.stop();
    final theme = molyTheme(molyPalettes['blush']!);
    return Theme(
      data: theme,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: playing ? ref.read(introProvider.notifier).finish : null, // for whoever is in a hurry
        child: AnimatedBuilder(
          animation: Listenable.merge([_intro, _waiting]),
          builder: (context, child) => DecoratedBox(
            decoration: BoxDecoration(gradient: _sky(theme, Curves.easeInOut.transform(_part(0, 1100)))),
            child: child,
          ),
          child: Scaffold(
            body: AnimatedSwitcher(
              duration: context.feedback,
              child: offline && !playing ? const _Offline() : _opening(),
            ),
          ),
        ),
      ),
    );
  }

  /// How far something is that lasts from one moment of the intro to another, in milliseconds.
  double _part(int from, int to) => ((_intro.value * _length.inMilliseconds - from) / (to - from)).clamp(0, 1);

  /// From the flat colour of the phone's own picture to the gradient of the pages that follow.
  static LinearGradient _sky(ThemeData theme, double t) {
    final flat = theme.colorScheme.surface;
    final glow = Color.lerp(flat, theme.extension<MolyStyle>()!.glow, t)!;
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const [0, 0.42, 1],
      colors: [glow, glow, flat],
    );
  }

  /// Two beats, the second one softer.
  static double _beat(double seconds) {
    double bump(double at, double width) => exp(-pow((seconds - at) / width, 2));
    return bump(0.2, 0.085) + 0.6 * bump(0.47, 0.1);
  }

  Widget _opening() {
    final s = Strings.of(context);
    final ink = context.colors.onSurface;
    return Semantics(
      label: '${s.appName}. ${s.tagline}',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: Listenable.merge([_intro, _waiting]),
          builder: (context, _) {
            final seconds = _intro.value * _length.inMilliseconds / 1000;
            final beat = _intro.isCompleted
                ? 0.6 * _beat(_waiting.value * 1.5)
                : _beat(seconds - 0.1) + _beat(seconds - 1.25) * 0.7;
            // Only an iPhone has shown the heart already.
            final there = defaultTargetPlatform == TargetPlatform.iOS ? 1.0 : Curves.easeOut.transform(_part(0, 260));
            return Stack(
              fit: StackFit.expand,
              children: [
                // The heart's middle is 46 above the middle of the screen, as in LaunchScreen.storyboard.
                Center(
                  child: Transform.translate(
                    offset: const Offset(0, -46),
                    child: SizedBox.square(
                      dimension: 96,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          for (final (from, size) in const [(280, 1.5), (560, 1.15), (1440, 1.35)])
                            _Echo(_part(from, from + 850), size),
                          for (final heart in _Rising.all) _Rising(heart, _part(heart.from, heart.from + 1500)),
                          Opacity(
                            opacity: there,
                            child: Transform.scale(
                              scale: (0.85 + 0.15 * there) * (1 + 0.15 * beat),
                              child: const MomentIcon('moly', size: 96),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: FractionalTranslation(
                    translation: const Offset(0, 0.5),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(MolyTokens.spaceLg, 14, MolyTokens.spaceLg, 0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            textDirection: TextDirection.ltr, // a name
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final (i, letter) in s.appName.characters.indexed)
                                _Letter(letter, _part(620 + 95 * i, 1080 + 95 * i), ink),
                            ],
                          ),
                          _words(s.tagline, _part(1200, 1700)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _words(String words, double t) => Opacity(
    opacity: Curves.easeOut.transform(t),
    child: Transform.translate(
      offset: Offset(0, 8 * (1 - Curves.easeOutCubic.transform(t))),
      child: Text(words, textAlign: TextAlign.center, style: context.text.bodyLarge),
    ),
  );
}

/// One letter of the name. It jumps up into its place.
class _Letter extends StatelessWidget {
  const _Letter(this.letter, this.t, this.color);

  final String letter;
  final double t;
  final Color color;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: min(1, t * 2.2),
    child: Transform.translate(
      offset: Offset(0, 22 * (1 - Curves.easeOutBack.transform(t))),
      child: Transform.scale(
        scale: 0.6 + 0.4 * Curves.easeOutBack.transform(t),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3, // a picture more than a word, like the name elsewhere
          child: Text(
            letter,
            style: MolyTokens.heading.copyWith(
              fontSize: 50,
              height: 1.25,
              fontWeight: FontWeight.w700,
              letterSpacing: -2.4,
              color: color,
            ),
          ),
        ),
      ),
    ),
  );
}

/// What a beat sends out: the heart's shape, growing and fading.
class _Echo extends StatelessWidget {
  const _Echo(this.t, this.size);

  final double t;
  final double size;

  @override
  Widget build(BuildContext context) => t <= 0 || t >= 1
      ? const SizedBox.shrink()
      : Transform.scale(
          scale: 0.9 + size * Curves.easeOutCubic.transform(t),
          child: VividIcon(
            Icons.favorite_rounded,
            size: 100,
            color: const Vivid(0xFFFF3087).withValues(alpha: 0.3 * (1 - Curves.easeOut.transform(t))),
          ),
        );
}

typedef _Path = ({double x, double y, double size, int from, Color color});

/// A small heart that sets off behind the large one, sways upwards and is gone.
class _Rising extends StatelessWidget {
  const _Rising(this.path, this.t);

  final _Path path;
  final double t;

  static const List<_Path> all = [
    (x: -58, y: 150, size: 20, from: 420, color: Vivid(0xFFFF5095)),
    (x: 66, y: 175, size: 24, from: 560, color: Vivid(0xFFFF0A62)),
    (x: -14, y: 205, size: 15, from: 700, color: Vivid(0xFFFF83B2)),
    (x: -96, y: 120, size: 14, from: 820, color: Vivid(0xFFFF0A62)),
    (x: 104, y: 118, size: 16, from: 760, color: Vivid(0xFFFF83B2)),
    (x: 30, y: 228, size: 13, from: 800, color: Vivid(0xFFFF5095)),
  ];

  @override
  Widget build(BuildContext context) {
    if (t <= 0 || t >= 1) return const SizedBox.shrink();
    final way = Curves.easeOutCubic.transform(t);
    return Transform.translate(
      offset: Offset(path.x * way + 7 * sin(t * 2 * pi), -path.y * way),
      child: Transform.rotate(
        angle: path.x / 260 + 0.18 * sin(t * 2 * pi),
        child: VividIcon(
          Icons.favorite_rounded,
          size: path.size * (0.5 + 0.5 * way),
          color: path.color.withValues(alpha: min(1, t * 6) * (1 - Curves.easeInQuad.transform(t))),
        ),
      ),
    );
  }
}

class _Offline extends ConsumerWidget {
  const _Offline();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(MolyTokens.spaceGutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: MolyTokens.spaceMd,
          children: [
            const MomentIcon('moly', size: 96),
            const MolyWordmark(size: 40),
            Text(s.errorOffline, textAlign: TextAlign.center),
            MolyButton(s.retry, onPressed: ref.read(molyProvider.notifier).refresh),
          ],
        ),
      ),
    );
  }
}
