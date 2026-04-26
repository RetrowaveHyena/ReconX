import 'package:flutter/material.dart';
import 'package:recon/theme/holo_tokens.dart';

/// Holo Material theme. Single source of truth for the wired-up
/// [ThemeData] that Holo screens read via `Theme.of(context)`.
///
/// Surface tint is disabled on every component theme that exposes it.
/// Holo panels do their own translucent layering, and Material 3's
/// elevation tint washes the cyan / magenta accents out of anything
/// surfaced over a non-zero elevation.
///
/// Shapes are kept rectangular here; the chamfer / hex clips live at
/// widget level (`lib/theme/holo_paint.dart`) so individual components
/// can opt in.
class HoloTheme {
  const HoloTheme._();

  /// Holo dark theme. The light variant is its own task; until it
  /// lands, `main.dart` returns this for both Material slots.
  static ThemeData dark() => _buildDark();
}

ThemeData _buildDark() {
  final scheme = _darkScheme();
  final textTheme = _buildTextTheme();
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: HoloColors.bg,
    canvasColor: HoloColors.bg,
    splashColor: HoloColors.cyan.withValues(alpha: 0.08),
    highlightColor: HoloColors.cyan.withValues(alpha: 0.06),
    hoverColor: HoloColors.cyan.withValues(alpha: 0.04),
    focusColor: HoloColors.cyan.withValues(alpha: 0.12),
    iconTheme: const IconThemeData(color: HoloColors.cyan, size: 20),
    primaryIconTheme: const IconThemeData(color: HoloColors.cyan, size: 20),
    appBarTheme: _appBarTheme(),
    navigationBarTheme: _navigationBarTheme(),
    inputDecorationTheme: _inputDecorationTheme(),
    elevatedButtonTheme: _elevatedButtonTheme(),
    filledButtonTheme: _filledButtonTheme(),
    outlinedButtonTheme: _outlinedButtonTheme(),
    textButtonTheme: _textButtonTheme(),
    dividerTheme: _dividerTheme,
    dialogTheme: _dialogTheme(),
    snackBarTheme: _snackBarTheme(),
    chipTheme: _chipTheme(),
  );
}

ColorScheme _darkScheme() {
  final base = ColorScheme.fromSeed(
    seedColor: HoloColors.cyan,
    brightness: Brightness.dark,
  );
  // Holo's translucent panels need to be flattened onto bg so the
  // Material 3 surface-container slots receive opaque colours;
  // otherwise components that paint a fill behind text show whatever
  // sits beneath the scaffold instead of the intended panel tone.
  final panelFlat = Color.alphaBlend(HoloColors.panel, HoloColors.bg);
  final panel2Flat = Color.alphaBlend(HoloColors.panel2, HoloColors.bg);
  return base.copyWith(
    primary: HoloColors.cyan,
    onPrimary: HoloColors.bg,
    secondary: HoloColors.magenta,
    onSecondary: HoloColors.bg,
    surface: HoloColors.bg,
    onSurface: HoloColors.text,
    surfaceContainerLowest: HoloColors.bg,
    surfaceContainerLow: panelFlat,
    surfaceContainer: panelFlat,
    surfaceContainerHigh: panel2Flat,
    surfaceContainerHighest: panel2Flat,
    surfaceDim: HoloColors.bg,
    surfaceBright: HoloColors.bg2,
    outline: HoloColors.line2,
    outlineVariant: HoloColors.line,
    error: HoloColors.red,
    onError: HoloColors.bg,
    surfaceTint: Colors.transparent,
  );
}

TextTheme _buildTextTheme() {
  return const TextTheme(
    displayLarge: TextStyle(
      fontFamily: HoloType.displayFamily,
      fontSize: 57,
      fontWeight: FontWeight.w600,
      letterSpacing: -1.5,
      color: HoloColors.text,
    ),
    displayMedium: TextStyle(
      fontFamily: HoloType.displayFamily,
      fontSize: 45,
      fontWeight: FontWeight.w600,
      letterSpacing: -1.0,
      color: HoloColors.text,
    ),
    displaySmall: TextStyle(
      fontFamily: HoloType.displayFamily,
      fontSize: 36,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.5,
      color: HoloColors.text,
    ),
    headlineLarge: TextStyle(
      fontFamily: HoloType.displayFamily,
      fontSize: 32,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.5,
      color: HoloColors.text,
    ),
    headlineMedium: TextStyle(
      fontFamily: HoloType.displayFamily,
      fontSize: 28,
      fontWeight: FontWeight.w600,
      color: HoloColors.text,
    ),
    headlineSmall: TextStyle(
      fontFamily: HoloType.displayFamily,
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: HoloColors.text,
    ),
    titleLarge: TextStyle(
      fontFamily: HoloType.displayFamily,
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: HoloColors.text,
    ),
    titleMedium: TextStyle(
      fontFamily: HoloType.displayFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: HoloColors.text,
    ),
    titleSmall: TextStyle(
      fontFamily: HoloType.displayFamily,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: HoloColors.text,
    ),
    bodyLarge: TextStyle(
      fontFamily: HoloType.bodyFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: HoloColors.text,
    ),
    bodyMedium: TextStyle(
      fontFamily: HoloType.bodyFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: HoloColors.text,
    ),
    bodySmall: TextStyle(
      fontFamily: HoloType.bodyFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: HoloColors.dim,
    ),
    labelLarge: TextStyle(
      fontFamily: HoloType.monoFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: HoloType.ls2,
      color: HoloColors.text,
    ),
    labelMedium: TextStyle(
      fontFamily: HoloType.monoFamily,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: HoloType.ls2,
      color: HoloColors.text,
    ),
    labelSmall: TextStyle(
      fontFamily: HoloType.monoFamily,
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: HoloType.ls15,
      color: HoloColors.dim,
    ),
  );
}

AppBarTheme _appBarTheme() {
  return const AppBarTheme(
    backgroundColor: Colors.transparent,
    foregroundColor: HoloColors.text,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    iconTheme: IconThemeData(color: HoloColors.cyan),
    actionsIconTheme: IconThemeData(color: HoloColors.cyan),
    titleTextStyle: TextStyle(
      fontFamily: HoloType.bodyFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: HoloColors.text,
    ),
  );
}

NavigationBarThemeData _navigationBarTheme() {
  return NavigationBarThemeData(
    backgroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    indicatorColor: Colors.transparent,
    elevation: 0,
    height: 56,
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) {
        final active = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: HoloType.monoFamily,
          fontSize: 10,
          letterSpacing: HoloType.ls2,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          color: active ? HoloColors.cyan : HoloColors.dim,
        );
      },
    ),
    iconTheme: WidgetStateProperty.resolveWith(
      (states) {
        final active = states.contains(WidgetState.selected);
        return IconThemeData(
          color: active ? HoloColors.cyan : HoloColors.dim,
          size: 20,
        );
      },
    ),
  );
}

InputDecorationTheme _inputDecorationTheme() {
  const enabled = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: HoloColors.line2),
  );
  const focused = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: HoloColors.cyan, width: 1.5),
  );
  const error = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: HoloColors.red),
  );
  const focusedError = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: HoloColors.red, width: 1.5),
  );
  const disabled = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: HoloColors.line),
  );
  const monoHint = TextStyle(
    fontFamily: HoloType.monoFamily,
    fontSize: 11,
    letterSpacing: HoloType.ls15,
    color: HoloColors.dim,
  );
  return const InputDecorationTheme(
    filled: true,
    fillColor: HoloColors.glass,
    border: enabled,
    enabledBorder: enabled,
    focusedBorder: focused,
    disabledBorder: disabled,
    errorBorder: error,
    focusedErrorBorder: focusedError,
    hintStyle: monoHint,
    labelStyle: monoHint,
    floatingLabelStyle: TextStyle(
      fontFamily: HoloType.monoFamily,
      fontSize: 11,
      letterSpacing: HoloType.ls15,
      color: HoloColors.cyan,
    ),
    helperStyle: TextStyle(
      fontFamily: HoloType.monoFamily,
      fontSize: 10,
      letterSpacing: HoloType.ls15,
      color: HoloColors.dim,
    ),
    errorStyle: TextStyle(
      fontFamily: HoloType.monoFamily,
      fontSize: 10,
      letterSpacing: HoloType.ls15,
      color: HoloColors.red,
    ),
  );
}

const _kButtonShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.zero,
);

const _kButtonLabel = TextStyle(
  fontFamily: HoloType.monoFamily,
  fontSize: 12,
  fontWeight: FontWeight.w600,
  letterSpacing: HoloType.ls2,
);

ElevatedButtonThemeData _elevatedButtonTheme() {
  return ElevatedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: const WidgetStatePropertyAll(HoloColors.cyan),
      foregroundColor: const WidgetStatePropertyAll(HoloColors.bg),
      overlayColor:
          WidgetStatePropertyAll(HoloColors.bg.withValues(alpha: 0.12)),
      elevation: const WidgetStatePropertyAll(0),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      textStyle: const WidgetStatePropertyAll(_kButtonLabel),
      shape: const WidgetStatePropertyAll(_kButtonShape),
    ),
  );
}

FilledButtonThemeData _filledButtonTheme() {
  return FilledButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? HoloColors.cyanDim
            : HoloColors.cyan,
      ),
      foregroundColor: const WidgetStatePropertyAll(HoloColors.bg),
      overlayColor:
          WidgetStatePropertyAll(HoloColors.bg.withValues(alpha: 0.12)),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      textStyle: const WidgetStatePropertyAll(_kButtonLabel),
      shape: const WidgetStatePropertyAll(_kButtonShape),
    ),
  );
}

OutlinedButtonThemeData _outlinedButtonTheme() {
  return OutlinedButtonThemeData(
    style: ButtonStyle(
      foregroundColor: const WidgetStatePropertyAll(HoloColors.cyan),
      overlayColor:
          WidgetStatePropertyAll(HoloColors.cyan.withValues(alpha: 0.08)),
      side: const WidgetStatePropertyAll(BorderSide(color: HoloColors.cyan)),
      textStyle: const WidgetStatePropertyAll(_kButtonLabel),
      shape: const WidgetStatePropertyAll(_kButtonShape),
    ),
  );
}

TextButtonThemeData _textButtonTheme() {
  return TextButtonThemeData(
    style: ButtonStyle(
      foregroundColor: const WidgetStatePropertyAll(HoloColors.cyan),
      overlayColor:
          WidgetStatePropertyAll(HoloColors.cyan.withValues(alpha: 0.08)),
      textStyle: const WidgetStatePropertyAll(_kButtonLabel),
      shape: const WidgetStatePropertyAll(_kButtonShape),
    ),
  );
}

const DividerThemeData _dividerTheme = DividerThemeData(
  color: HoloColors.line,
  thickness: 1,
  space: 1,
);

DialogThemeData _dialogTheme() {
  return const DialogThemeData(
    backgroundColor: HoloColors.bg2,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: HoloColors.line2),
      borderRadius: BorderRadius.zero,
    ),
    titleTextStyle: TextStyle(
      fontFamily: HoloType.displayFamily,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: HoloColors.text,
    ),
    contentTextStyle: TextStyle(
      fontFamily: HoloType.bodyFamily,
      fontSize: 14,
      color: HoloColors.text,
    ),
  );
}

SnackBarThemeData _snackBarTheme() {
  return SnackBarThemeData(
    backgroundColor: Color.alphaBlend(HoloColors.panel, HoloColors.bg),
    elevation: 0,
    behavior: SnackBarBehavior.floating,
    contentTextStyle: const TextStyle(
      fontFamily: HoloType.monoFamily,
      fontSize: 12,
      letterSpacing: HoloType.ls15,
      color: HoloColors.text,
    ),
    actionTextColor: HoloColors.cyan,
    shape: const RoundedRectangleBorder(
      side: BorderSide(color: HoloColors.line2),
      borderRadius: BorderRadius.zero,
    ),
  );
}

ChipThemeData _chipTheme() {
  return ChipThemeData(
    backgroundColor: Color.alphaBlend(HoloColors.panel, HoloColors.bg),
    selectedColor: HoloColors.cyan,
    disabledColor: Color.alphaBlend(HoloColors.panel, HoloColors.bg),
    side: const BorderSide(color: HoloColors.line2),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    labelStyle: const TextStyle(
      fontFamily: HoloType.monoFamily,
      fontSize: 10,
      fontWeight: FontWeight.w600,
      letterSpacing: HoloType.ls2,
      color: HoloColors.text,
    ),
    secondaryLabelStyle: const TextStyle(
      fontFamily: HoloType.monoFamily,
      fontSize: 10,
      fontWeight: FontWeight.w600,
      letterSpacing: HoloType.ls2,
      color: HoloColors.bg,
    ),
  );
}
