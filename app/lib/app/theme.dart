import 'package:flutter/material.dart';

import '../shared/models/palette_choice.dart';
import 'palettes.dart';

export 'palettes.dart' show AppPalette;

/// Bundled font families, declared in pubspec.yaml. They are shipped with the
/// app so typography never depends on a runtime download.
///
/// All three are Archivo; Flutter cannot vary a font's width, so the narrower
/// cuts are separate families.
class AppFonts {
  static const body = 'Archivo';
  static const title = 'ArchivoTitle';

  /// The large condensed dates. One weight only: 800.
  static const numeral = 'ArchivoNumeral';
}

/// Shared sizing tokens so every screen uses the same rhythm.
class AppSpacing {
  static const double screenPadding = 20;
  static const double cardRadius = 10;
  static const double sheetRadius = 20;
  static const double fieldRadius = 10;
  static const double minTouchTarget = 48;
}

/// Convenience accessor for the active palette inside widgets.
AppPalette paletteOf(BuildContext context) =>
    Theme.of(context).extension<AppPalette>() ??
    (Theme.of(context).brightness == Brightness.dark
        ? appPalettes[PaletteChoice.fallback]!.dark
        : appPalettes[PaletteChoice.fallback]!.light);

class AppTheme {
  static ThemeData light([PaletteChoice choice = PaletteChoice.fallback]) =>
      _build(appPalettes[choice]!.light, Brightness.light);

  static ThemeData dark([PaletteChoice choice = PaletteChoice.fallback]) =>
      _build(appPalettes[choice]!.dark, Brightness.dark);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final base = ThemeData(brightness: brightness, useMaterial3: true);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: brightness,
    ).copyWith(
      primary: palette.primary,
      onPrimary: palette.onPrimary,
      secondary: palette.celebration,
      onSecondary: palette.onCelebration,
      surface: palette.surface,
      onSurface: palette.textPrimary,
      error: palette.error,
      outline: palette.border,
    );

    TextStyle body({
      required double size,
      FontWeight weight = FontWeight.w400,
      Color? color,
      double? spacing,
      double height = 1.3,
    }) =>
        TextStyle(
          fontFamily: AppFonts.body,
          fontSize: size,
          fontWeight: weight,
          color: color ?? palette.textPrimary,
          letterSpacing: spacing,
          height: height,
        );

    TextStyle display({
      required double size,
      FontWeight weight = FontWeight.w700,
      double? spacing,
    }) =>
        TextStyle(
          fontFamily: AppFonts.title,
          fontSize: size,
          fontWeight: weight,
          color: palette.textPrimary,
          letterSpacing: spacing,
          height: 1.15,
        );

    // Every Material text role is defined so no widget falls back to Roboto.
    final textTheme = TextTheme(
      displayLarge: display(size: 46, spacing: -0.5),
      displayMedium: display(size: 38, spacing: -0.4),
      displaySmall: display(size: 30, spacing: -0.3),
      headlineLarge: display(size: 28, spacing: -0.3),
      headlineMedium: display(size: 24, spacing: -0.2),
      headlineSmall: display(size: 22, spacing: -0.2),
      titleLarge: body(size: 20, weight: FontWeight.w700, spacing: -0.2),
      titleMedium: body(size: 18, weight: FontWeight.w700, spacing: -0.2),
      titleSmall: body(size: 15, weight: FontWeight.w700),
      bodyLarge: body(size: 16),
      bodyMedium: body(size: 14),
      bodySmall: body(size: 12, color: palette.textSecondary),
      labelLarge: body(size: 14, weight: FontWeight.w700),
      labelMedium: body(size: 12, weight: FontWeight.w500, color: palette.textSecondary),
      labelSmall: body(
        size: 11,
        weight: FontWeight.w700,
        color: palette.textSecondary,
        spacing: 1.2,
      ),
    );

    return base.copyWith(
      colorScheme: colorScheme,
      extensions: [palette],
      scaffoldBackgroundColor: palette.background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleMedium,
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          side: BorderSide(color: palette.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: palette.border, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: textTheme.bodyMedium?.copyWith(color: palette.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          borderSide: BorderSide(color: palette.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          borderSide: BorderSide(color: palette.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: palette.onPrimary,
          minimumSize: const Size.fromHeight(52),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.primary,
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          textStyle: textTheme.labelLarge?.copyWith(color: palette.primary),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.textPrimary,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: palette.border),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.surface,
        selectedColor: palette.textPrimary,
        side: BorderSide(color: palette.border),
        labelStyle: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: palette.surface,
          foregroundColor: palette.textPrimary,
          selectedBackgroundColor: palette.primary,
          selectedForegroundColor: palette.onPrimary,
          side: BorderSide(color: palette.border),
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? palette.primary : palette.background,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? palette.onPrimary : palette.textSecondary,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? palette.primary : palette.textSecondary,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        side: BorderSide(color: palette.textSecondary, width: 2),
        checkColor: WidgetStatePropertyAll(palette.onPrimary),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.sheetRadius)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.cardRadius)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.primary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: palette.onPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.fieldRadius)),
      ),
    );
  }
}
