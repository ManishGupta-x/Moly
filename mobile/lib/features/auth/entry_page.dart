import 'dart:math';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/swipe_back.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import 'progress_track.dart';

/// What the pages of the way in are painted with, whatever theme was used last on this phone.
abstract final class EntryColors {
  static const ink = Color(0xFF2E2324);
  static const quiet = Color(0xFF6A5359);
  static const edge = Color(0xFFEFCDD7);
}

const _ink = EntryColors.ink;
const _quiet = EntryColors.quiet;
const _edge = 24.0;

/// Brings up the keyboard for a field once its page is there. Both at the same time would stutter.
void typeWhenArrived(BuildContext context, FocusNode field, {bool Function()? unless}) {
  void type() {
    if (context.mounted && !(unless?.call() ?? false)) field.requestFocus();
  }

  // In its very first frame a page is measured out of sight and claims to have arrived already.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    final arriving = ModalRoute.of(context)?.animation;
    if (arriving == null || arriving.isCompleted) return type();
    late final AnimationStatusListener listener;
    listener = (status) {
      if (!status.isCompleted) return;
      arriving.removeStatusListener(listener);
      type();
    };
    arriving.addStatusListener(listener);
  });
}

/// The way in, after the owner's design. Like the first screen it keeps its own colours, whatever theme was used last
/// on this phone. While the keyboard is open everything moves closer together and the couple becomes small.
class EntryPage extends StatelessWidget {
  const EntryPage({
    required this.step,
    required this.of,
    required this.from,
    required this.title,
    required this.body,
    required this.field,
    required this.below,
    required this.button,
    this.footer,
    this.more,
    this.strong,
    this.onBack,
    super.key,
  });

  /// See [ProgressTrack].
  final int step;
  final int of;
  final int from;

  /// Where the arrow leads. Without it, to the page before.
  final VoidCallback? onBack;
  final String title;
  final String body;

  /// A second line for when there is room.
  final String? more;

  /// A second line that matters, such as an address.
  final String? strong;
  final Widget field;

  /// What belongs to the field.
  final Widget below;
  final Widget button;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final back = onBack;
    if (back == null || Theme.of(context).platform != TargetPlatform.iOS) return _page(context);
    return SwipeBack.to(back, child: _page(context));
  }

  Widget _page(BuildContext context) {
    final media = MediaQuery.of(context);
    final typing = media.viewInsets.bottom > 0;
    final room =
        media.size.height - media.viewPadding.top - max(media.viewInsets.bottom, media.viewPadding.bottom) - 50;
    final large = media.textScaler.scale(1) > 1.3;
    final theme = molyTheme(molyPalettes['blush']!);
    final motion = context.feedback;
    Widget gap(double normal, double tight) =>
        AnimatedContainer(duration: motion, curve: Curves.easeOut, height: typing ? tight : normal);
    TextStyle words(double size, double height, FontWeight weight, Color color) =>
        phoneFont(TextStyle(fontSize: size, height: height / size, fontWeight: weight, color: color));

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Theme(
        data: theme.copyWith(
          colorScheme: theme.colorScheme.copyWith(onSurface: _ink),
          textTheme: theme.textTheme.apply(bodyColor: const Color(0xFF4A393E)),
        ),
        child: Stack(
          children: [
            // Outside of what the keyboard makes shorter, so the colours stay where they are.
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, 0.5, 0.7, 1],
                    colors: [Color(0xFFFFC5DB), Color(0xFFFFE8EF), Color(0xFFFFF6F9), Colors.white],
                  ),
                ),
              ),
            ),
            Scaffold(
              body: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: _edge),
                      child: Row(
                        children: [
                          RoundButton(
                            Icons.arrow_back_ios_new_rounded,
                            size: 20,
                            tooltip: Strings.of(context).back,
                            onPressed: onBack ?? () => context.canPop() ? context.pop() : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ProgressTrack(step: step, of: of, from: from),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: CustomScrollView(
                        slivers: [
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 480),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // Takes the room that the rest leaves.
                                    Expanded(
                                      flex: 9,
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(minHeight: !typing && room > 560 ? 130 : 0),
                                        child: AnimatedOpacity(
                                          opacity: room > 390 && !(typing && large) ? 1 : 0,
                                          duration: motion,
                                          child: const _Couple(),
                                        ),
                                      ),
                                    ),
                                    gap(10, 6),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: _edge),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          Semantics(
                                            header: true,
                                            child: AnimatedDefaultTextStyle(
                                              duration: motion,
                                              style: typing
                                                  ? words(28, 34, FontWeight.w700, _ink)
                                                  : words(32, 39, FontWeight.w700, _ink),
                                              textAlign: TextAlign.center,
                                              child: Text(title),
                                            ),
                                          ),
                                          gap(10, 4),
                                          Text(
                                            body,
                                            style: words(16, 23, FontWeight.w400, _quiet),
                                            textAlign: TextAlign.center,
                                          ),
                                          if (more case final more?)
                                            AnimatedSize(
                                              duration: motion,
                                              curve: Curves.easeOut,
                                              alignment: Alignment.topCenter,
                                              child: typing
                                                  ? const SizedBox(width: double.infinity)
                                                  : Text(
                                                      more,
                                                      style: words(16, 23, FontWeight.w400, _quiet),
                                                      textAlign: TextAlign.center,
                                                    ),
                                            ),
                                          if (strong case final strong?)
                                            Text(
                                              strong,
                                              style: words(16, 23, FontWeight.w600, _quiet),
                                              textAlign: TextAlign.center,
                                            ),
                                          gap(28, 10),
                                          field,
                                          gap(16, 6),
                                          below,
                                          gap(32, 12),
                                          button,
                                          gap(10, 0),
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(minHeight: MolyTokens.minTapSize),
                                            child: Center(child: footer),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (!typing) const Spacer(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The one thing to fill in: its name above, a sign at its start and a way to empty it at its end.
class EntryField extends StatelessWidget {
  const EntryField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.sign,
    required this.focus,
    this.error,
    this.keyboard,
    this.capitals = TextCapitalization.none,
    this.action,
    this.autofill,
    this.most,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final Widget Function(Color color) sign;
  final String? error;
  final FocusNode focus;
  final TextInputType? keyboard;
  final TextCapitalization capitals;
  final TextInputAction? action;
  final List<String>? autofill;

  /// The longest it may be.
  final int? most;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final berry = context.colors.primary;
    OutlineInputBorder edge(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
    final typed = phoneFont(const TextStyle(fontSize: 17, height: 22 / 17, fontWeight: FontWeight.w400, color: _ink));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EntryLabel(label),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            focusNode: focus,
            cursorColor: berry, // an iPhone would take it from the theme of the whole app
            keyboardType: keyboard,
            textInputAction: action,
            autofillHints: autofill,
            autocorrect: false,
            textCapitalization: capitals,
            inputFormatters: [if (most case final most?) LengthLimitingTextInputFormatter(most)],
            onSubmitted: onSubmitted,
            style: typed,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: typed.copyWith(color: const Color(0xFF857579)),
              errorText: error,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              prefixIconConstraints: const BoxConstraints(minWidth: 52, minHeight: 56),
              prefixIcon: ListenableBuilder(
                listenable: focus,
                builder: (context, _) => sign(focus.hasFocus ? berry : _quiet),
              ),
              suffixIcon: ValueListenableBuilder(
                valueListenable: controller,
                builder: (context, value, _) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: Strings.of(context).clear,
                        icon: const Icon(Icons.cancel_rounded, size: 20, color: Color(0xFFB3A3A8)),
                        onPressed: () {
                          controller.clear();
                          focus.requestFocus();
                        },
                      ),
              ),
              enabledBorder: edge(EntryColors.edge, 1),
              focusedBorder: edge(berry, 1.8),
              errorBorder: edge(context.colors.error, 1.4),
              focusedErrorBorder: edge(context.colors.error, 1.8),
            ),
          ),
        ),
      ],
    );
  }
}

/// The name of a field, above it. Screen readers hear it from the field itself.
class EntryLabel extends StatelessWidget {
  const EntryLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 8),
      child: Text(
        text,
        style: phoneFont(const TextStyle(fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w600, color: _ink)),
      ),
    ),
  );
}

/// A quiet line that belongs to a field.
class EntryNote extends StatelessWidget {
  const EntryNote(this.text, {this.align = TextAlign.start, super.key});

  final String text;
  final TextAlign align;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Text(
      text,
      textAlign: align,
      style: phoneFont(const TextStyle(fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w400, color: _quiet)),
    ),
  );
}

/// The couple on a stage as wide as the page. It shrinks as a whole and never asks for height itself.
class _Couple extends StatelessWidget {
  const _Couple();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Stack(
      children: [
        Positioned.fill(
          child: FittedBox(
            alignment: const Alignment(0, 0.1),
            child: SizedBox(
              width: 402,
              height: 230,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned(
                    left: 31,
                    top: -50,
                    width: 340,
                    height: 340,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(colors: [Color(0x70FFFFFF), Color(0x38FFFFFF), Color(0x00FFFFFF)]),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 94,
                    top: 10,
                    width: 216,
                    height: 212,
                    child: Image.asset('assets/images/couple.webp', fit: BoxFit.contain),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// An envelope with round corners and a soft flap, drawn like the signs of the bottom bar.
class MailSign extends StatelessWidget {
  const MailSign(this.color, {this.size = 24, super.key});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Center(
    widthFactor: 1,
    heightFactor: 1,
    child: CustomPaint(size: Size.square(size), painter: _Mail(color)),
  );
}

class _Mail extends CustomPainter {
  const _Mail(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(2.2, 4.4, 19.6, 15.2), const Radius.circular(5)), line)
      ..drawPath(
        Path()
          ..moveTo(5.4, 8.3)
          ..lineTo(10, 12)
          ..quadraticBezierTo(12, 13.6, 14, 12)
          ..lineTo(18.6, 8.3),
        line,
      );
  }

  @override
  bool shouldRepaint(_Mail old) => old.color != color;
}

/// Head and shoulders, drawn like the envelope.
class PersonSign extends StatelessWidget {
  const PersonSign(this.color, {this.size = 24, super.key});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Center(
    widthFactor: 1,
    heightFactor: 1,
    child: CustomPaint(size: Size.square(size), painter: _Person(color)),
  );
}

class _Person extends CustomPainter {
  const _Person(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas
      ..drawCircle(const Offset(12, 7.8), 3.9, line)
      ..drawPath(
        Path()
          ..moveTo(4.4, 18.6)
          ..cubicTo(4.4, 15.6, 7.8, 14.4, 12, 14.4)
          ..cubicTo(16.2, 14.4, 19.6, 15.6, 19.6, 18.6)
          ..quadraticBezierTo(19.6, 20.4, 17.8, 20.4)
          ..lineTo(6.2, 20.4)
          ..quadraticBezierTo(4.4, 20.4, 4.4, 18.6)
          ..close(),
        line,
      );
  }

  @override
  bool shouldRepaint(_Person old) => old.color != color;
}
