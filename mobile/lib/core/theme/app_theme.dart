import 'dart:async';
import 'dart:math';
import 'dart:ui' show ColorSpace;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'swipe_back.dart';
import 'tokens.g.dart';
import 'vivid.dart';

/// Moly-specific roles that Material has no slot for. Screens read them with `context.moly`.
@immutable
class MolyStyle extends ThemeExtension<MolyStyle> {
  const MolyStyle({
    required this.palette,
    required this.postcard,
    required this.onPostcard,
    required this.signature,
    required this.glow,
    required this.fill,
    required this.button,
  });

  final MolyPalette palette;

  /// The strong end of the gradient behind every page. The other end is the surface.
  final Color glow;
  final Color postcard;
  final Color onPostcard;
  final TextStyle signature;

  /// Behind small words and signs in [ColorScheme.onPrimary]: a chosen chip, a switch, a badge.
  final Color fill;

  /// A main button from top to bottom. Only for large, bold words, which can be read on a lighter colour.
  final (Color, Color) button;

  /// The main colour, a little brighter. For signs, not for words.
  Color get heart => molyHeart(palette);

  /// Darker than [heart], for a thin sign on a pale ground. Rosy themes have it from the owner's drawing.
  Color get berry => fill == _roseFill ? _berry : fill;

  @override
  MolyStyle copyWith({
    MolyPalette? palette,
    Color? postcard,
    Color? onPostcard,
    TextStyle? signature,
    Color? glow,
    Color? fill,
    (Color, Color)? button,
  }) => MolyStyle(
    fill: fill ?? this.fill,
    button: button ?? this.button,
    palette: palette ?? this.palette,
    postcard: postcard ?? this.postcard,
    onPostcard: onPostcard ?? this.onPostcard,
    signature: signature ?? this.signature,
    glow: glow ?? this.glow,
  );

  @override
  MolyStyle lerp(MolyStyle? other, double t) => other == null
      ? this
      : MolyStyle(
          palette: t < 0.5 ? palette : other.palette,
          postcard: Color.lerp(postcard, other.postcard, t)!,
          onPostcard: Color.lerp(onPostcard, other.onPostcard, t)!,
          signature: TextStyle.lerp(signature, other.signature, t)!,
          glow: Color.lerp(glow, other.glow, t)!,
          fill: Color.lerp(fill, other.fill, t)!,
          button: (Color.lerp(button.$1, other.button.$1, t)!, Color.lerp(button.$2, other.button.$2, t)!),
        );
}

extension MolyContext on BuildContext {
  MolyStyle get moly => Theme.of(this).extension<MolyStyle>()!;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;

  /// Zero when the person asked their phone for less motion.
  Duration get feedback => MediaQuery.disableAnimationsOf(this) ? Duration.zero : MolyTokens.feedback;
}

double contrast(Color a, Color b) {
  // Flutter itself weighs every colour like an ordinary one. In the full range red counts more, and green less.
  double light(Color c) {
    if (c.colorSpace != ColorSpace.displayP3) return c.computeLuminance();
    final [r, g, b] = [
      for (final v in [c.r, c.g, c.b]) v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4),
    ];
    return 0.2290 * r + 0.6917 * g + 0.0793 * b;
  }

  final (x, y) = (light(a), light(b));
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

/// Whether an own accent colour stays readable on this palette, as text and behind text.
bool accentFits(MolyPalette palette, Color accent) =>
    contrast(accent, palette.surface) >= 4.5 && contrast(accent, palette.secondary) >= 4.5;

/// The rounded font of the name Moly, for everything that is a button. Its letters are small for their size and sit high
/// in their line. So this is set a little larger, to look like [size] in the phone's font, and in the middle.
TextStyle buttonFont([double size = 17]) => MolyTokens.button.copyWith(
  fontWeight: FontWeight.w700,
  fontSize: size * 1.12,
  height: MolyTokens.button.height! / 1.12,
  letterSpacing: 0,
  leadingDistribution: TextLeadingDistribution.even,
);

/// The same words in the phone's own font. Only the name Moly, the buttons and the widgets keep the rounded one from
/// the tokens.
TextStyle phoneFont(TextStyle style) {
  if (defaultTargetPlatform != TargetPlatform.iOS) return style.copyWith(fontFamily: 'Roboto', letterSpacing: 0);
  final size = style.fontSize!;
  // Apple has two cuts of its font. The one for up to 20 points is made to be set a little tighter.
  return style.copyWith(
    fontFamily: size < 20 ? 'CupertinoSystemText' : 'CupertinoSystemDisplay',
    letterSpacing: switch (size) {
      >= 20 => 0,
      >= 16 => -0.43,
      _ => -0.15,
    },
  );
}

/// The palette's panel colour, only livelier, and in the full range. In the dark it is calm enough as it is.
Color molyGlow(MolyPalette palette) {
  if (palette.dark) return palette.secondary;
  if (palette.id == 'blush') return _blushGlow;
  final color = HSLColor.fromColor(palette.secondary);
  return Vivid.like(
    color.withSaturation(min(1, color.saturation * 1.4)).withLightness(color.lightness - 0.01).toColor(),
  );
}

/// The top of a main button: as much lighter than its bottom as its words allow.
Color _lifted(Color color, Color words) {
  final from = HSLColor.fromColor(color);
  for (final step in const [0.1, 0.07, 0.04]) {
    final lighter = from.withLightness(min(1, from.lightness + step)).toColor();
    if (contrast(lighter, words) >= 4.5) return lighter;
  }
  return color;
}

/// Themes that are red by day have rosy buttons, in the owner's colours. An own accent stays as it was chosen.
bool _isRosy(MolyPalette palette) {
  final hue = HSLColor.fromColor(palette.primary).hue;
  return !palette.dark && hue > 325 && hue < 350;
}

const _roseTop = Vivid(0xFFFF126E);
const _roseBottom = Vivid(0xFFF6005C);

/// Deep enough for small words on it.
const _roseFill = Vivid(0xFFDF005C);

const _berry = Vivid(0xFFC40043);

/// Blush's red, for words and lines on a light ground.
const _raspberry = Color(0xFFA2003E);

/// Behind everything in Blush. As strong as the red words on it allow.
const _blushGlow = Vivid(0xFFFFAAC6);

/// The palette's main colour, for words and lines. Blush has it from the owner's later design.
Color molyPrimary(MolyPalette palette) => palette.id == 'blush' ? _raspberry : palette.primary;

/// The same, a little brighter. For signs, not for words.
Color molyHeart(MolyPalette palette) {
  if (_isRosy(palette)) return _roseBottom;
  final color = HSLColor.fromColor(palette.primary);
  return palette.dark ? palette.primary : Vivid.like(color.withLightness(min(1, color.lightness + 0.14)).toColor());
}

/// The theme for one palette. Blush is the approved look, all others follow the same rules.
ThemeData molyTheme(MolyPalette palette, {Color? accent}) {
  final own = accent != null && accentFits(palette, accent) ? accent : null;
  final rosy = own == null && _isRosy(palette);
  final primary = own ?? molyPrimary(palette);
  final onPrimary = own == null
      ? palette.onPrimary
      : contrast(own, Colors.white) >= 4.5
      ? Colors.white
      : palette.surface;
  // Panels, fields and quiet buttons lie on a gradient. They are lighter than all of it, by day almost white.
  final soft = palette.dark
      ? Color.lerp(palette.secondary, Colors.white, 0.1)!
      : Color.lerp(palette.surface, Colors.white, 0.7)!;
  final glow = molyGlow(palette);
  final scheme = ColorScheme(
    brightness: palette.dark ? Brightness.dark : Brightness.light,
    primary: primary,
    onPrimary: onPrimary,
    secondary: soft,
    onSecondary: palette.onSecondary,
    secondaryContainer: soft,
    onSecondaryContainer: palette.onSecondary,
    error: palette.id == 'blush' ? _raspberry : palette.error,
    onError: palette.dark ? palette.surface : Colors.white,
    surface: palette.surface,
    onSurface: palette.onSurface,
    onSurfaceVariant: palette.onSurface,
    surfaceContainerHighest: soft,
    outline: palette.onSurface,
    outlineVariant: palette.secondary,
    surfaceTint: Colors.transparent,
    scrim: const Color(0xFF1A0F16),
  );
  final fill = rosy ? _roseFill : primary;
  final (Color, Color) main = rosy ? (_roseTop, _roseBottom) : (_lifted(primary, onPrimary), primary);
  // It is lighter than the rounded font, so titles are a step bolder.
  final heading = phoneFont(MolyTokens.heading).copyWith(fontWeight: FontWeight.w700);
  final signature = phoneFont(MolyTokens.signature).copyWith(fontWeight: FontWeight.w700);
  final body = phoneFont(MolyTokens.body);
  final label = phoneFont(MolyTokens.button);
  final metadata = phoneFont(MolyTokens.metadata);
  final text = TextTheme(
    headlineMedium: heading,
    titleMedium: signature,
    bodyLarge: body,
    bodyMedium: body,
    labelLarge: label,
    bodySmall: metadata.copyWith(fontWeight: FontWeight.w400),
    labelMedium: metadata,
    // Names under pictures, and other words that should stay in the background.
    labelSmall: metadata.copyWith(fontSize: 13, height: 17 / 13),
  ).apply(bodyColor: palette.onSurface, displayColor: palette.onSurface);
  const pill = StadiumBorder();
  ButtonStyle button({required Color back, required Color front}) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(MolyTokens.minTapSize, 52)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: MolyTokens.spaceSm),
    ),
    shape: const WidgetStatePropertyAll(StadiumBorder()),
    elevation: const WidgetStatePropertyAll(0),
    textStyle: WidgetStatePropertyAll(buttonFont()),
    backgroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.disabled) ? back.withValues(alpha: 0.45) : back,
    ),
    foregroundColor: WidgetStatePropertyAll(front),
    overlayColor: WidgetStatePropertyAll(front.withValues(alpha: 0.08)),
    side: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.focused) ? BorderSide(color: palette.onSurface, width: 2) : null,
    ),
  );
  OutlineInputBorder field([Color? line]) => _FieldBorder(
    borderRadius: BorderRadius.circular(MolyTokens.radiusButton),
    borderSide: line == null ? BorderSide.none : BorderSide(color: line, width: 2),
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: body.fontFamily,
    textTheme: text,
    scaffoldBackgroundColor: Colors.transparent, // the gradient lies behind, see MolyBackdrop
    splashFactory: InkSparkle.splashFactory,
    filledButtonTheme: FilledButtonThemeData(
      style: button(back: main.$2, front: scheme.onPrimary).copyWith(
        backgroundBuilder: (context, states, child) => DecoratedBox(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            gradient: states.contains(WidgetState.disabled)
                ? null
                : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [main.$1, main.$2]),
          ),
          child: child,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: button(back: scheme.secondary, front: scheme.primary),
    ),
    textButtonTheme: TextButtonThemeData(
      style: button(back: Colors.transparent, front: scheme.primary),
    ),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: scheme.onSurface)),
    // AM or PM is marked like the chosen hour. By itself the two would look alike here.
    timePickerTheme: TimePickerThemeData(
      dayPeriodColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? scheme.primary : Colors.transparent,
      ),
      dayPeriodTextColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : scheme.onSurface,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.secondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter, vertical: MolyTokens.spaceMd),
      floatingLabelBehavior: FloatingLabelBehavior.always, // it would slide up otherwise
      labelStyle: body.copyWith(color: scheme.onSecondary),
      hintStyle: body.copyWith(color: scheme.onSecondary.withValues(alpha: 0.42)),
      errorStyle: metadata.copyWith(color: scheme.error),
      errorMaxLines: 3,
      border: field(),
      enabledBorder: field(),
      focusedBorder: field(scheme.primary),
      errorBorder: field(scheme.error),
      focusedErrorBorder: field(scheme.error),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadePages(),
        TargetPlatform.iOS: FadePages(),
        TargetPlatform.windows: FadePages(),
        TargetPlatform.macOS: FadePages(),
        TargetPlatform.linux: FadePages(),
      },
    ),
    // The usual check mark would push the label aside.
    chipTheme: ChipThemeData(
      showCheckmark: false,
      color: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? fill : scheme.secondary),
      // Chips look at the state of the colour only, not of the whole style.
      labelStyle: body.copyWith(
        color: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : scheme.onSecondary,
        ),
      ),
      side: BorderSide.none,
      shape: pill,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? fill : null),
    ),
    dividerTheme: DividerThemeData(color: scheme.onSurface.withValues(alpha: 0.12), thickness: 1, space: 1),
    dialogTheme: DialogThemeData(
      backgroundColor: Color.lerp(glow, scheme.surface, 0.6),
      titleTextStyle: signature.copyWith(color: scheme.onSurface),
      contentTextStyle: body.copyWith(color: scheme.onSurface),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MolyTokens.radiusPanel)),
    ),
    extensions: [
      MolyStyle(
        palette: palette,
        postcard: palette.postcard,
        onPostcard: palette.onPostcard,
        signature: signature.copyWith(color: palette.onPostcard, fontStyle: FontStyle.italic),
        glow: glow,
        fill: fill,
        button: main,
      ),
    ],
  );
}

/// What lies behind every page: the palette's glow down to the middle of the screen, then fading into its surface.
class MolyBackdrop extends StatelessWidget {
  const MolyBackdrop({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Gradient(context.moly.glow, context.colors.surface, MediaQuery.sizeOf(context).height),
    child: child,
  );
}

class _Gradient extends CustomPainter {
  const _Gradient(this.from, this.to, this.height);

  final Color from;
  final Color to;

  /// Of the whole screen. The keyboard makes a page shorter, but must not squeeze the colours.
  final double height;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0, 0.42, 1],
        colors: [from, from, to],
      ).createShader(Rect.fromLTWH(0, 0, size.width, height)),
  );

  @override
  bool shouldRepaint(_Gradient old) => old.from != from || old.to != to || old.height != height;
}

/// How one page gives way to another: the new one fades in and comes a little closer, the old one moves on the same way.
/// Nothing slides.
class PageFade extends StatelessWidget {
  const PageFade({required this.animation, required this.child, this.next, super.key});

  static const duration = Duration(milliseconds: 380);
  static const back = Duration(milliseconds: 300);

  final Animation<double> animation;

  /// Runs while another page covers this one.
  final Animation<double>? next;
  final Widget child;

  static final _fade = CurveTween(curve: const Interval(0, 0.85, curve: Curves.easeInOut));
  static final _arrive = Tween<double>(begin: 0.95, end: 1).chain(CurveTween(curve: Curves.easeOutCubic));
  static final _leave = Tween<double>(begin: 1, end: 1.04).chain(CurveTween(curve: Curves.easeInOutCubic));

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return MolyBackdrop(child: child);
    var page = child;
    if (next != null) page = ScaleTransition(scale: next!.drive(_leave), child: page);
    return FadeTransition(
      opacity: animation.drive(_fade),
      // Stays where it is. Only what is on the page moves.
      child: MolyBackdrop(
        child: ScaleTransition(scale: animation.drive(_arrive), child: page),
      ),
    );
  }
}

/// Steps that share one page, like the email and then its code. They change the way pages do.
class PageSteps extends StatelessWidget {
  const PageSteps({required this.step, required this.child, super.key});

  /// Something different for every step.
  final Object step;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PageFade.duration,
    transitionBuilder: (child, animation) => PageFade(animation: animation, child: child),
    child: KeyedSubtree(key: ValueKey(step), child: child),
  );
}

/// Pages scroll the same way on every phone: a little past their ends, and softly back. What waits there, like the two
/// hearts at the end of the home page, can't be seen where Android only stretches the page.
class MolyScrolling extends MaterialScrollBehavior {
  const MolyScrolling();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: RangeMaintainingScrollPhysics());

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) => child;
}

/// What the phone itself draws at the edges of a page: its signs and buttons, readable, and nothing behind them. By itself
/// Android lays a veil below its three buttons, which would cover the edge of what floats there.
SystemUiOverlayStyle phoneEdges({required bool dark}) =>
    (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );

/// How far something that floats stays away from the phone's own buttons: Android's three, or two. The thin line for
/// swiping, on Android and on the iPhone, needs less room than this and asks for no distance.
double awayFromButtons(BuildContext context) => MediaQuery.viewPaddingOf(context).bottom >= 40 ? 12 : 0;

/// Every page, back and all, uses [PageFade]. A swipe goes back too, see [SwipeBack].
class FadePages extends PageTransitionsBuilder {
  const FadePages();

  @override
  Duration get transitionDuration => PageFade.duration;

  @override
  Duration get reverseTransitionDuration => PageFade.back;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    Widget page(Animation<double> animation) => PageFade(animation: animation, next: secondaryAnimation, child: child);
    return route.isFirst ? page(animation) : SwipeBack.route(route, builder: page);
  }
}

/// A dialog that only fades, and appears at once when the person asked for less motion.
Future<T?> showFade<T>(BuildContext context, WidgetBuilder builder) => showDialog<T>(
  context: context,
  barrierColor: context.colors.scrim.withValues(alpha: 0.45),
  animationStyle: AnimationStyle(duration: context.feedback, reverseDuration: context.feedback),
  builder: builder,
);

/// A rounded field with its label inside. The normal outline puts the label on the edge, where it is cut in two colours.
class _FieldBorder extends OutlineInputBorder {
  const _FieldBorder({super.borderRadius, super.borderSide});

  @override
  bool get isOutline => false;

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => this;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) => super.paint(canvas, rect, textDirection: textDirection);
}
