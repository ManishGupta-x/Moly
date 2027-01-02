import 'dart:async';
import 'dart:math';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';
import '../../shared/components/sections.dart';

/// One step on the way to a widget: a picture of the real phone, where to tap on it, and a few words.
class GuideStep {
  const GuideStep(this.shot, this.tap, this.title, {this.body, this.low = false, this.hold = false, this.zoom = 1});

  /// Name of the picture.
  final String shot;

  /// What to tap, as parts of the screen's width and height.
  final Rect tap;
  final String title;
  final String? body;

  /// It happens in the lower half of the screen. Only that half is shown then, and otherwise only the upper one.
  final bool low;

  /// A finger that stays, instead of a tap on something.
  final bool hold;

  /// How much closer to look, for something small in the upper left corner.
  final double zoom;

  /// Where on the screen it is.
  Rect on(Size screen) => Rect.fromLTRB(
    tap.left * screen.width,
    tap.top * screen.height,
    tap.right * screen.width,
    tap.bottom * screen.height,
  );

  static List<GuideStep> of(Strings s, {required bool iPhone}) => iPhone
      ? [
          GuideStep(
            'ios_hold',
            const Rect.fromLTRB(0.41, 0.642, 0.59, 0.725),
            s.guideHold,
            body: s.guideHoldBody,
            low: true,
            hold: true,
          ),
          GuideStep(
            'ios_edit',
            const Rect.fromLTRB(0.089, 0.0217, 0.255, 0.0536),
            s.guideEdit,
            body: s.guideEditBody,
            zoom: 1.4,
          ),
          GuideStep(
            'ios_menu',
            const Rect.fromLTRB(0.11, 0.084, 0.5, 0.129),
            s.guideMenu,
            body: s.guideMenuBody,
            zoom: 1.4,
          ),
          GuideStep('ios_find', const Rect.fromLTRB(0.05, 0.255, 0.95, 0.328), s.guideFind, body: s.guideFindBody),
          GuideStep(
            'ios_size',
            const Rect.fromLTRB(0.058, 0.8756, 0.942, 0.9344),
            s.guideSize,
            body: s.guideSizeBody,
            low: true,
          ),
        ]
      : [
          GuideStep(
            'android_add',
            const Rect.fromLTRB(0.049, 0.7025, 0.952, 0.7596),
            s.guideAdd,
            body: s.guideAddBody,
            low: true,
          ),
          GuideStep(
            'android_ask',
            const Rect.fromLTRB(0.59, 0.9125, 0.973, 0.965),
            s.guideAsk,
            body: s.guideAskBody,
            low: true,
          ),
        ];
}

/// All steps next to each other, for the Widgets page. A tap opens the one it is about.
class GuideShelf extends StatelessWidget {
  const GuideShelf(this.steps, {super.key});

  final List<GuideStep> steps;

  @override
  Widget build(BuildContext context) => Shelf(
    name: 'guide',
    selected: 0,
    tile: 132,
    children: [
      for (final (i, step) in steps.indexed)
        Semantics(
          button: true,
          label: '${i + 1}. ${step.title}',
          excludeSemantics: true,
          onTap: () => _open(context, i),
          child: GestureDetector(
            key: ValueKey('step-${i + 1}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _open(context, i),
            child: Column(
              spacing: MolyTokens.spaceSm,
              children: [
                _Tile(step),
                StepNumber(i + 1),
                Text(step.title, textAlign: TextAlign.center, style: context.text.labelSmall),
              ],
            ),
          ),
        ),
    ],
  );

  static void _open(BuildContext context, int at) => unawaited(context.push('/guide?part=steps&at=$at'));
}

/// The part of the screen that a step is about, as a small picture.
class _Tile extends StatelessWidget {
  const _Tile(this.step);

  final GuideStep step;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
    child: AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (_, box) => OverflowBox(
          // Down to the edge for a finger on an empty spot, a little higher for a button below its widget.
          alignment: step.low ? Alignment(0, step.hold ? 1 : 0.83) : Alignment.topLeft,
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          child: _Screen(step.shot, width: box.maxWidth * step.zoom, step: step, calm: true),
        ),
      ),
    ),
  );
}

/// A real picture of a phone's screen, with its camera, which no screenshot has. A step also shows where to tap.
class _Screen extends StatelessWidget {
  const _Screen(this.shot, {required this.width, this.step, this.calm = false});

  final String shot;
  final double width;
  final GuideStep? step;

  /// Only marks the place, without waves.
  final bool calm;

  static double heightOf(String shot, double width) => width * (shot.startsWith('ios') ? 1391 : 1422) / 640;

  @override
  Widget build(BuildContext context) {
    final size = Size(width, heightOf(shot, width));
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Image.asset(
            'assets/images/guide_$shot.webp',
            width: size.width,
            height: size.height,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
          Positioned.fromRect(
            rect: shot.startsWith('ios')
                ? Rect.fromLTWH(width * 0.344, width * 0.0345, width * 0.312, width * 0.0915)
                : Rect.fromCircle(center: Offset(width / 2, width * 0.034), radius: width * 0.02),
            child: const DecoratedBox(
              decoration: ShapeDecoration(color: Colors.black, shape: StadiumBorder()),
            ),
          ),
          if (step case final step?)
            Positioned.fromRect(
              rect: step.on(size).inflate(step.hold ? 0 : 3),
              child: _TapHere(hold: step.hold, calm: calm),
            ),
        ],
      ),
    );
  }
}

/// A phone with a real picture on its screen: the whole one, or for a step only the end where the finger goes, and
/// closer. What is cut off fades out.
class GuidePhone extends StatelessWidget {
  const GuidePhone(this.shot, {super.key}) : step = null;

  GuidePhone.step(GuideStep this.step, {super.key}) : shot = step.shot;

  final String shot;
  final GuideStep? step;

  static const _above = 16.0, _below = 30.0, _fade = 60.0; // the first two for its shadow

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final step = this.step;
      final shown = step == null
          // In one piece. On a small screen it doesn't shrink any more, but loses its lower end.
          ? min(
              min(290.0, box.maxWidth * 0.8),
              max(225.0, (box.maxHeight - _above - _below) / _Phone.heightOf(shot, 1)),
            )
          : min(360.0, box.maxWidth * 0.88);
      final width = shown * (step?.zoom ?? 1);
      final long = _Phone.heightOf(shot, width);
      final full = _above + long + _below;
      final high = min(min(full, box.maxHeight), step == null ? double.infinity : _above + shown * 1.25);
      final left = (box.maxWidth - shown) / 2;
      return Center(
        child: SizedBox(
          height: high,
          child: _FadeOut(
            top: _hidden(width, full, high) > 1,
            right: left + width > box.maxWidth,
            bottom: full - high - _hidden(width, full, high) > 1,
            child: ClipRect(
              child: Stack(
                children: [
                  Positioned(
                    left: left,
                    top: _above - _hidden(width, full, high),
                    width: width,
                    height: long,
                    child: _Phone(shot, width: width, step: step),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  /// How much of the top is left out. The finger is always in sight, clear of what fades.
  double _hidden(double width, double full, double high) {
    final step = this.step;
    if (step == null || full <= high) return 0;
    final inner = width * (1 - 2 * _Phone.edge);
    final tap = step.on(Size(inner, _Screen.heightOf(shot, inner))).shift(Offset(0, _above + _Phone.edge * width));
    final most = full - high;
    final wanted = step.low ? min(most, tap.top - _fade - 12) : max(0.0, tap.bottom + _fade + 12 - high);
    return wanted.clamp(0.0, most);
  }
}

/// Two phones of one couple. Each has the other one on it, so that it is clear at a glance who sees whom.
class GuideCouple extends StatelessWidget {
  const GuideCouple({super.key});

  /// As parts of a phone's width: how far the front one stands aside and below, so that both widgets are in sight, and how
  /// much of the two is shown.
  static const _aside = 0.33, _down = 0.69, _least = 1.66, _most = 2.05;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = min(
        min(290.0, (box.maxWidth - 2 * MolyTokens.spaceGutter) / (1 + _aside)),
        max(150.0, (box.maxHeight - GuidePhone._above) / _least),
      );
      final high = min(box.maxHeight, GuidePhone._above + width * _most);
      Widget sticker(String name, double size, {double? left, double? right, required double top, double turn = 0}) =>
          Positioned(
            left: left,
            right: right,
            top: GuidePhone._above + width * top,
            child: Transform.rotate(
              angle: turn,
              child: Image.asset('assets/images/$name.webp', width: width * size, excludeFromSemantics: true),
            ),
          );
      final side = (box.maxWidth - width * (1 + _aside)) / 2;
      return Center(
        child: SizedBox(
          width: box.maxWidth, // with the shadows at the sides, so that they fade out as well
          height: high,
          child: _FadeOut(
            top: false,
            right: false,
            bottom: true,
            child: ClipRect(
              child: Stack(
                children: [
                  Positioned(
                    right: side,
                    top: GuidePhone._above,
                    child: _Phone('ios_his', width: width),
                  ),
                  Positioned(
                    left: side,
                    top: GuidePhone._above + width * _down,
                    child: _Phone('ios_home', width: width),
                  ),
                  sticker('moment_love', 0.27, left: side, top: 0.2, turn: -0.16),
                  sticker('icon_hug', 0.3, right: side, top: 1.16, turn: 0.12),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// The phone around a picture of its screen.
class _Phone extends StatelessWidget {
  const _Phone(this.shot, {required this.width, this.step});

  final String shot;
  final double width;
  final GuideStep? step;

  static const _case = Color(0xFF17100F);
  static const _metal = Color(0xFF6F6469);

  /// Around the screen, as a part of the phone's width.
  static const edge = 0.028;

  static double heightOf(String shot, double width) =>
      _Screen.heightOf(shot, width * (1 - 2 * edge)) + 2 * edge * width;

  @override
  Widget build(BuildContext context) {
    final edge = width * _Phone.edge;
    final iPhone = shot.startsWith('ios');
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Its buttons, on both sides.
        for (final (onLeft, top, long) in [
          if (iPhone) ...[
            (true, 0.33, 0.075),
            (true, 0.46, 0.13),
            (true, 0.62, 0.13),
            (false, 0.5, 0.21),
          ] else ...[
            (false, 0.42, 0.11),
            (false, 0.6, 0.21),
          ],
        ])
          Positioned(
            left: onLeft ? -width * 0.009 : null,
            right: onLeft ? null : -width * 0.009,
            top: width * top,
            width: width * 0.02,
            height: width * long,
            child: DecoratedBox(
              decoration: BoxDecoration(color: _metal, borderRadius: BorderRadius.circular(width * 0.006)),
            ),
          ),
        Container(
          width: width,
          height: heightOf(shot, width),
          padding: EdgeInsets.all(edge),
          decoration: BoxDecoration(
            color: _case,
            border: Border.all(color: _metal, width: width * 0.007),
            borderRadius: BorderRadius.circular(width * 0.165),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 22, offset: const Offset(0, 8)),
            ],
          ),
          child: const SizedBox.expand(),
        ),
        Positioned(
          left: edge,
          top: edge,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(width * 0.165 - edge),
            child: _Screen(shot, width: width - 2 * edge, step: step),
          ),
        ),
      ],
    );
  }
}

/// Lets those of its sides fade out where something is cut off.
class _FadeOut extends StatelessWidget {
  const _FadeOut({required this.top, required this.right, required this.bottom, required this.child});

  final bool top;
  final bool right;
  final bool bottom;
  final Widget child;

  @override
  Widget build(BuildContext context) => _along(
    Alignment.topCenter,
    Alignment.bottomCenter,
    top,
    bottom,
    _along(Alignment.centerLeft, Alignment.centerRight, false, right, child),
  );

  static Widget _along(Alignment from, Alignment to, bool first, bool last, Widget child) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (place) {
      final part = GuidePhone._fade / (from == Alignment.topCenter ? place.height : place.width);
      return LinearGradient(
        begin: from,
        end: to,
        stops: [0, part, 1 - part, 1],
        colors: [
          first ? const Color(0x00FFFFFF) : Colors.white,
          Colors.white,
          Colors.white,
          last ? const Color(0x00FFFFFF) : Colors.white,
        ],
      ).createShader(place);
    },
    child: child,
  );
}

/// Shows where the finger goes: a frame that sends out a few soft waves and then stays.
class _TapHere extends StatefulWidget {
  const _TapHere({required this.hold, required this.calm});

  final bool hold;
  final bool calm;

  @override
  State<_TapHere> createState() => _TapHereState();
}

class _TapHereState extends State<_TapHere> with SingleTickerProviderStateMixin {
  late final _wave = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  bool _begun = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_begun || widget.calm || MediaQuery.disableAnimationsOf(context)) return;
    _begun = true;
    unawaited(_wave.repeat(count: 5).orCancel.catchError((_) {}));
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Waves(_wave, hold: widget.hold, fine: widget.calm),
    child: widget.hold
        ? LayoutBuilder(
            builder: (_, box) => Icon(Icons.touch_app_rounded, color: Colors.white, size: box.maxWidth * 0.56),
          )
        : null,
  );
}

class _Waves extends CustomPainter {
  _Waves(this.wave, {required this.hold, required this.fine}) : super(repaint: wave);

  final Animation<double> wave;
  final bool hold;

  /// For a small picture.
  final bool fine;

  static const _pink = Vivid(0xFFFF0054);

  @override
  void paint(Canvas canvas, Size size) {
    final place = Offset.zero & size;
    RRect shape(double wider) {
      final area = hold
          ? Rect.fromCircle(center: place.center, radius: size.shortestSide / 2 + wider)
          : place.inflate(wider);
      return RRect.fromRectAndRadius(
        area,
        Radius.circular(hold ? area.height / 2 : min(area.height / 2, (fine ? 7 : 16) + wider)),
      );
    }

    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    if (wave.value > 0 && wave.value < 1) {
      final far = Curves.easeOutCubic.transform(wave.value);
      canvas.drawRRect(shape(2 + 16 * far), line(_pink.withValues(alpha: 0.75 * (1 - far)), 5));
    }
    if (hold) canvas.drawRRect(shape(0), Paint()..color = _pink);
    // White around the pink, so that it can be seen on any picture.
    canvas
      ..drawRRect(shape(1), line(Colors.white, fine ? 3.4 : 5))
      ..drawRRect(shape(1), line(_pink, fine ? 1.8 : 2.6));
  }

  @override
  bool shouldRepaint(_Waves old) => old.wave != wave || old.hold != hold || old.fine != fine;
}
