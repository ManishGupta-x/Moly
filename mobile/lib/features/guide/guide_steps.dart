import 'dart:async';
import 'dart:math';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/sections.dart';

/// One step on the way to a widget: a picture of the real phone, where to tap on it, and a few words.
class GuideStep {
  const GuideStep(this.shot, this.tap, this.title, {this.body, this.low = false, this.hold = false});

  /// Name of the picture.
  final String shot;

  /// What to tap, as parts of the screen's width and height.
  final Rect tap;
  final String title;
  final String? body;

  /// It happens at the bottom of the screen. That end stays in sight when there is no room for the whole phone.
  final bool low;

  /// A finger that stays, instead of a tap on something.
  final bool hold;

  static List<GuideStep> of(Strings s, {required bool iPhone}) => iPhone
      ? [
          GuideStep(
            'ios_hold',
            const Rect.fromLTRB(0.41, 0.642, 0.59, 0.725),
            s.guideHold,
            body: s.guideHoldBody,
            hold: true,
          ),
          GuideStep('ios_edit', const Rect.fromLTRB(0.089, 0.0217, 0.255, 0.0536), s.guideEdit, body: s.guideEditBody),
          GuideStep('ios_menu', const Rect.fromLTRB(0.11, 0.084, 0.5, 0.129), s.guideMenu, body: s.guideMenuBody),
          GuideStep('ios_find', const Rect.fromLTRB(0.035, 0.254, 0.965, 0.329), s.guideFind, body: s.guideFindBody),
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
    tile: 116,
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
                GuidePhone.step(step, calm: true),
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

/// A phone with a real picture on its screen. Where it is too high for its place, what doesn't fit fades out.
class GuidePhone extends StatelessWidget {
  const GuidePhone(this.shot, {super.key}) : step = null, calm = false;

  GuidePhone.step(GuideStep this.step, {this.calm = false, super.key}) : shot = step.shot;

  final String shot;
  final GuideStep? step;

  /// Small and whole, in a row with others. Only marks the place, without waves.
  final bool calm;

  static const _case = Color(0xFF1F1518);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final long = (shot.startsWith('ios') ? 1391 : 1422) / 640;
      // For its shadow, which a small one doesn't have.
      final (above, below) = calm ? (0.0, 0.0) : (16.0, 30.0);
      // As large as it can be in one piece. On a small screen it doesn't shrink any more, but loses one end.
      final width = min(
        min(290.0, box.maxWidth * (calm ? 1 : 0.8)),
        calm ? double.infinity : max(225.0, (box.maxHeight - above - below) / long),
      );
      final edge = width * 0.026;
      final screen = Size(width - 2 * edge, (width - 2 * edge) * long);
      final full = above + screen.height + 2 * edge + below;
      final high = min(full, box.maxHeight);
      const fade = 56.0;
      // How much of the top is left out, so that the finger stays in sight.
      final hidden = switch (step) {
        null => 0.0,
        GuideStep(low: true) => full - high,
        GuideStep(:final tap) => (above + tap.bottom * screen.height + width * 0.12 + fade - high).clamp(
          0.0,
          full - high,
        ),
      };
      final phone = Container(
        width: width,
        height: full - above - below,
        padding: EdgeInsets.all(edge),
        decoration: BoxDecoration(
          color: _case,
          borderRadius: BorderRadius.circular(width * 0.15),
          boxShadow: [
            if (!calm)
              BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 22, offset: const Offset(0, 8)),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(width * 0.15 - edge),
              child: Image.asset(
                'assets/images/guide_$shot.webp',
                width: screen.width,
                height: screen.height,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
            ),
            if (step case final step?)
              Positioned.fromRect(
                rect: Rect.fromLTRB(
                  step.tap.left * screen.width,
                  step.tap.top * screen.height,
                  step.tap.right * screen.width,
                  step.tap.bottom * screen.height,
                ).inflate(step.hold ? 0 : width * 0.012),
                child: _TapHere(hold: step.hold, calm: calm),
              ),
          ],
        ),
      );
      if (calm) return Center(heightFactor: 1, child: phone);
      return Center(
        heightFactor: 1,
        child: SizedBox(
          width: min(width + 60, box.maxWidth), // with room for its shadow
          height: high,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (place) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, fade / high, 1 - fade / high, 1],
              colors: [
                hidden > 1 ? const Color(0x00FFFFFF) : Colors.white,
                Colors.white,
                Colors.white,
                full - high - hidden > 1 ? const Color(0x00FFFFFF) : Colors.white,
              ],
            ).createShader(place),
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minWidth: 0,
                minHeight: 0,
                maxHeight: full,
                child: Transform.translate(offset: Offset(0, above - hidden), child: phone),
              ),
            ),
          ),
        ),
      );
    },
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

  static const _pink = Color(0xFFF70868);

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
