import 'package:material_ui/material_ui.dart';

import 'tokens.g.dart';

/// Moly-specific roles that Material has no slot for. Screens read them with `context.moly`.
@immutable
class MolyStyle extends ThemeExtension<MolyStyle> {
  const MolyStyle({required this.postcard, required this.onPostcard, required this.signature});

  final Color postcard;
  final Color onPostcard;
  final TextStyle signature;

  @override
  MolyStyle copyWith({Color? postcard, Color? onPostcard, TextStyle? signature}) => MolyStyle(
    postcard: postcard ?? this.postcard,
    onPostcard: onPostcard ?? this.onPostcard,
    signature: signature ?? this.signature,
  );

  @override
  MolyStyle lerp(MolyStyle? other, double t) => other == null
      ? this
      : MolyStyle(
          postcard: Color.lerp(postcard, other.postcard, t)!,
          onPostcard: Color.lerp(onPostcard, other.onPostcard, t)!,
          signature: TextStyle.lerp(signature, other.signature, t)!,
        );
}

extension MolyContext on BuildContext {
  MolyStyle get moly => Theme.of(this).extension<MolyStyle>()!;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;

  /// Zero when the person asked their phone for less motion.
  Duration get feedback => MediaQuery.disableAnimationsOf(this) ? Duration.zero : MolyTokens.feedback;
}

/// The approved light theme. A dark or seasonal theme passes another [ColorScheme] and [MolyStyle].
ThemeData molyTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: MolyTokens.primary,
    onPrimary: MolyTokens.onPrimary,
    secondary: MolyTokens.secondary,
    onSecondary: MolyTokens.onSecondary,
    secondaryContainer: MolyTokens.secondary,
    onSecondaryContainer: MolyTokens.onSecondary,
    // The palette has one strong colour. Errors use it together with an icon and words.
    error: MolyTokens.primary,
    onError: MolyTokens.onPrimary,
    surface: MolyTokens.surface,
    onSurface: MolyTokens.onSurface,
    onSurfaceVariant: MolyTokens.onSurface,
    surfaceContainerHighest: MolyTokens.secondary,
    outline: MolyTokens.onSurface,
    outlineVariant: MolyTokens.secondary,
    surfaceTint: Colors.transparent,
  );
  final text = const TextTheme(
    headlineMedium: MolyTokens.heading,
    titleMedium: MolyTokens.signature,
    bodyLarge: MolyTokens.body,
    bodyMedium: MolyTokens.body,
    labelLarge: MolyTokens.button,
    bodySmall: MolyTokens.metadata,
    labelMedium: MolyTokens.metadata,
  ).apply(bodyColor: MolyTokens.onSurface, displayColor: MolyTokens.onSurface);
  final pill = RoundedRectangleBorder(borderRadius: BorderRadius.circular(MolyTokens.radiusButton));
  ButtonStyle button({required Color back, required Color front}) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(MolyTokens.minTapSize, MolyTokens.minTapSize)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: MolyTokens.spaceSm),
    ),
    shape: WidgetStatePropertyAll(pill),
    elevation: const WidgetStatePropertyAll(0),
    textStyle: const WidgetStatePropertyAll(MolyTokens.button),
    backgroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.disabled) ? back.withValues(alpha: 0.45) : back,
    ),
    foregroundColor: WidgetStatePropertyAll(front),
    overlayColor: WidgetStatePropertyAll(front.withValues(alpha: 0.08)),
    side: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.focused) ? const BorderSide(color: MolyTokens.onSurface, width: 2) : null,
    ),
  );
  OutlineInputBorder field([Color? line]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(MolyTokens.radiusButton),
    borderSide: line == null ? BorderSide.none : BorderSide(color: line, width: 2),
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: MolyTokens.fontFamily,
    textTheme: text,
    scaffoldBackgroundColor: scheme.surface,
    splashFactory: InkSparkle.splashFactory,
    filledButtonTheme: FilledButtonThemeData(
      style: button(back: scheme.primary, front: scheme.onPrimary),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: button(back: scheme.secondary, front: scheme.onSecondary),
    ),
    textButtonTheme: TextButtonThemeData(
      style: button(back: Colors.transparent, front: scheme.primary),
    ),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: scheme.onSurface)),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.secondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter, vertical: MolyTokens.spaceMd),
      labelStyle: MolyTokens.body.copyWith(color: scheme.onSecondary),
      errorStyle: MolyTokens.metadata.copyWith(color: scheme.error),
      errorMaxLines: 3,
      border: field(),
      enabledBorder: field(),
      focusedBorder: field(scheme.primary),
      errorBorder: field(scheme.error),
      focusedErrorBorder: field(scheme.error),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      showDragHandle: true,
      dragHandleColor: scheme.secondary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(MolyTokens.radiusPanel)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surface,
      titleTextStyle: MolyTokens.signature.copyWith(color: scheme.onSurface),
      contentTextStyle: MolyTokens.body.copyWith(color: scheme.onSurface),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MolyTokens.radiusPanel)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.onSurface,
      contentTextStyle: MolyTokens.body.copyWith(color: scheme.surface),
      shape: pill,
    ),
    extensions: [
      MolyStyle(
        postcard: MolyTokens.postcard,
        onPostcard: MolyTokens.onPostcard,
        signature: MolyTokens.signature.copyWith(color: MolyTokens.onPostcard, fontStyle: FontStyle.italic),
      ),
    ],
  );
}
