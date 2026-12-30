import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';

const _ink = Color(0xFF2E2324);
const _quiet = Color(0xFF6A5359);
const _edge = 24.0;

/// The way in, after the owner's design. Like the first screen it keeps its own colours, whatever theme was used last
/// on this phone. While the keyboard is open everything moves closer together and the couple becomes small.
class EntryPage extends StatelessWidget {
  const EntryPage({
    required this.title,
    required this.body,
    required this.field,
    required this.button,
    required this.footer,
    this.more,
    this.agree,
    super.key,
  });

  final String title;
  final String body;

  /// A second line for when there is room.
  final String? more;
  final Widget field;
  final Widget? agree;
  final Widget button;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final typing = media.viewInsets.bottom > 0;
    final room =
        media.size.height - media.viewPadding.top - max(media.viewInsets.bottom, media.viewPadding.bottom) - 50;
    final large = media.textScaler.scale(1) > 1.3;
    final theme = molyTheme(molyPalettes['blush']!, accent: const Color(0xFFB52A55));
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
                    colors: [Color(0xFFFFC9DB), Color(0xFFFFE2E8), Color(0xFFFFF6F6)],
                  ),
                ),
              ),
            ),
            Scaffold(
              body: SafeArea(
                child: Column(
                  children: [
                    const MolyTopBar(named: true),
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
                                          child: _Couple(decorated: !typing),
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
                                                  : words(34, 41, FontWeight.w700, _ink),
                                              textAlign: TextAlign.center,
                                              child: Text(title),
                                            ),
                                          ),
                                          gap(10, 4),
                                          Text(
                                            body,
                                            style: words(17, 23, FontWeight.w400, _quiet),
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
                                                      style: words(17, 23, FontWeight.w400, _quiet),
                                                      textAlign: TextAlign.center,
                                                    ),
                                            ),
                                          gap(26, 10),
                                          field,
                                          gap(16, agree == null ? 14 : 6),
                                          ?agree,
                                          if (agree != null) gap(26, 12),
                                          button,
                                          gap(10, 0),
                                          Center(child: footer),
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
class EntryField extends StatefulWidget {
  const EntryField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.sign,
    this.error,
    this.focus,
    this.keyboard,
    this.action,
    this.autofill,
    this.digits,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final Widget Function(Color color) sign;
  final String? error;

  /// Without one the field takes the keyboard by itself.
  final FocusNode? focus;
  final TextInputType? keyboard;
  final TextInputAction? action;
  final List<String>? autofill;

  /// Takes only so many digits.
  final int? digits;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<EntryField> createState() => _EntryFieldState();
}

class _EntryFieldState extends State<EntryField> {
  late final _focus = widget.focus ?? FocusNode();

  @override
  void dispose() {
    if (widget.focus == null) _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final berry = context.colors.primary;
    OutlineInputBorder edge(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: color, width: width),
    );
    final typed = phoneFont(const TextStyle(fontSize: 17, height: 22 / 17, fontWeight: FontWeight.w400, color: _ink));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 8),
            child: Text(
              widget.label,
              style: phoneFont(
                const TextStyle(fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w600, color: _ink),
              ),
            ),
          ),
        ),
        Semantics(
          label: widget.label,
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            autofocus: widget.focus == null,
            keyboardType: widget.keyboard,
            textInputAction: widget.action,
            autofillHints: widget.autofill,
            autocorrect: false,
            inputFormatters: [
              if (widget.digits case final digits?) ...[
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(digits),
              ],
            ],
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            style: typed,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: typed.copyWith(color: const Color(0xFF857579)),
              errorText: widget.error,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              prefixIconConstraints: const BoxConstraints(minWidth: 52, minHeight: 54),
              prefixIcon: ListenableBuilder(
                listenable: _focus,
                builder: (context, _) => widget.sign(_focus.hasFocus ? berry : _quiet),
              ),
              suffixIcon: ValueListenableBuilder(
                valueListenable: widget.controller,
                builder: (context, value, _) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: Strings.of(context).clear,
                        icon: const Icon(Icons.cancel_rounded, size: 20, color: Color(0xFFB3A3A8)),
                        onPressed: () {
                          widget.controller.clear();
                          _focus.requestFocus();
                        },
                      ),
              ),
              enabledBorder: edge(const Color(0xFFF0D9E0), 1),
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

/// The couple on a stage as wide as the page. It shrinks as a whole and never asks for height itself.
class _Couple extends StatelessWidget {
  const _Couple({required this.decorated});

  /// Hearts and sparkles around them.
  final bool decorated;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Stack(
      children: [
        Positioned.fill(
          child: FittedBox(
            alignment: const Alignment(0, 0.1),
            child: SizedBox(
              width: 393,
              height: 226,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned(
                    left: 27,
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
                    left: 95,
                    top: 18,
                    width: 206,
                    height: 202,
                    child: Image.asset('assets/images/couple.webp', fit: BoxFit.contain),
                  ),
                  for (final (i, (x, y, size, turn)) in const [
                    (304.0, 52.0, 17.0, 0.25),
                    (76.0, 103.0, 14.0, -0.3),
                    (85.0, 67.0, 13.0, null),
                    (326.0, 83.0, 11.0, null),
                  ].indexed)
                    Positioned(
                      left: x - size / 2,
                      top: y - size / 2,
                      child: _Appearing(
                        shown: decorated,
                        after: i,
                        child: turn == null
                            ? CustomPaint(size: Size.square(size), painter: const _Sparkle())
                            : Transform.rotate(
                                angle: turn,
                                child: Icon(Icons.favorite_rounded, size: size, color: const Color(0xFFEE8FA8)),
                              ),
                      ),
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

/// Grows out of nothing, one after the other, and goes back when it isn't wanted.
class _Appearing extends StatelessWidget {
  const _Appearing({required this.shown, required this.after, required this.child});

  final bool shown;
  final int after;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(begin: 0, end: shown ? 1 : 0),
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Duration(milliseconds: 500 + 140 * after),
    curve: Interval(shown ? 0.4 : 0, 1, curve: shown ? Curves.easeOutBack : Curves.easeOut),
    builder: (context, size, child) => Transform.scale(scale: max(0, size), child: child),
    child: child,
  );
}

class _Sparkle extends CustomPainter {
  const _Sparkle();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final star = Path()..moveTo(r, 0);
    for (final (x, y) in const [(2.0, 1.0), (1.0, 2.0), (0.0, 1.0), (1.0, 0.0)]) {
      star.quadraticBezierTo(r, r, x * r, y * r);
    }
    canvas.drawPath(star, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_Sparkle old) => false;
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
