import 'package:flutter/material.dart';

import '../shared/models/palette_choice.dart';

/// The colours of one palette in one brightness.
///
/// A [ThemeExtension], so the active palette travels with the theme: read it
/// with `paletteOf(context)`. The Android widgets keep a copy in
/// `WidgetPalette.kt`; `palettes_test.dart` fails if the two differ.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.tint,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.primary,
    required this.onPrimary,
    required this.celebration,
    required this.onCelebration,
    required this.error,
  });

  final Color background;

  /// Cards, sheets and fields.
  final Color surface;

  /// Quiet emphasis: avatars, days with a birthday, notices.
  final Color tint;

  final Color textPrimary;
  final Color textSecondary;
  final Color border;

  /// Buttons, links and the header of a calendar page.
  final Color primary;
  final Color onPrimary;

  /// Only for a birthday that is today.
  final Color celebration;
  final Color onCelebration;

  final Color error;

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? tint,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? primary,
    Color? onPrimary,
    Color? celebration,
    Color? onCelebration,
    Color? error,
  }) =>
      AppPalette(
        background: background ?? this.background,
        surface: surface ?? this.surface,
        tint: tint ?? this.tint,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        border: border ?? this.border,
        primary: primary ?? this.primary,
        onPrimary: onPrimary ?? this.onPrimary,
        celebration: celebration ?? this.celebration,
        onCelebration: onCelebration ?? this.onCelebration,
        error: error ?? this.error,
      );

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      tint: Color.lerp(tint, other.tint, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      celebration: Color.lerp(celebration, other.celebration, t)!,
      onCelebration: Color.lerp(onCelebration, other.onCelebration, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}

/// Every palette in both brightnesses.
const appPalettes = <PaletteChoice, ({AppPalette light, AppPalette dark})>{
  PaletteChoice.forestCoral: (
    light: AppPalette(
      background: Color(0xFFEFF4EF),
      surface: Color(0xFFFFFFFF),
      tint: Color(0xFFDCE9DD),
      textPrimary: Color(0xFF17291F),
      textSecondary: Color(0xFF4C6154),
      border: Color(0xFFCDDACF),
      primary: Color(0xFF245C40),
      onPrimary: Color(0xFFFFFFFF),
      celebration: Color(0xFFFF8F76),
      onCelebration: Color(0xFF17291F),
      error: Color(0xFFA8281E),
    ),
    dark: AppPalette(
      background: Color(0xFF0C1511),
      surface: Color(0xFF16231C),
      tint: Color(0xFF23392D),
      textPrimary: Color(0xFFEDF5EF),
      textSecondary: Color(0xFFA5B9AC),
      border: Color(0xFF2C4336),
      primary: Color(0xFF8FD0A8),
      onPrimary: Color(0xFF0C1511),
      celebration: Color(0xFFFF9C86),
      onCelebration: Color(0xFF2A120C),
      error: Color(0xFFFFA198),
    ),
  ),
  PaletteChoice.redBlack: (
    light: AppPalette(
      background: Color(0xFFF3F3F5),
      surface: Color(0xFFFFFFFF),
      tint: Color(0xFFF9DFDD),
      textPrimary: Color(0xFF1B1B1F),
      textSecondary: Color(0xFF5A5A62),
      border: Color(0xFFDADAE0),
      primary: Color(0xFFBE1622),
      onPrimary: Color(0xFFFFFFFF),
      celebration: Color(0xFFFFD040),
      onCelebration: Color(0xFF1B1B1F),
      error: Color(0xFF8F1018),
    ),
    dark: AppPalette(
      background: Color(0xFF121214),
      surface: Color(0xFF1E1E22),
      tint: Color(0xFF432024),
      textPrimary: Color(0xFFF6F6F8),
      textSecondary: Color(0xFFB2B2BC),
      border: Color(0xFF37373E),
      primary: Color(0xFFFF8A85),
      onPrimary: Color(0xFF2B0507),
      celebration: Color(0xFFFFD040),
      onCelebration: Color(0xFF1B1B1F),
      error: Color(0xFFFFB3AC),
    ),
  ),
  PaletteChoice.plumApricot: (
    light: AppPalette(
      background: Color(0xFFF7F1F6),
      surface: Color(0xFFFFFFFF),
      tint: Color(0xFFF0DCEB),
      textPrimary: Color(0xFF2E1229),
      textSecondary: Color(0xFF6A4F64),
      border: Color(0xFFE3D3DF),
      primary: Color(0xFF7A2464),
      onPrimary: Color(0xFFFFFFFF),
      celebration: Color(0xFFFFB45E),
      onCelebration: Color(0xFF2E1229),
      error: Color(0xFFA8281E),
    ),
    dark: AppPalette(
      background: Color(0xFF180C16),
      surface: Color(0xFF281726),
      tint: Color(0xFF45243F),
      textPrimary: Color(0xFFFCF0F9),
      textSecondary: Color(0xFFCBAFC4),
      border: Color(0xFF432C3F),
      primary: Color(0xFFF2A0DA),
      onPrimary: Color(0xFF2E0C26),
      celebration: Color(0xFFFFB45E),
      onCelebration: Color(0xFF2E1229),
      error: Color(0xFFFFA198),
    ),
  ),
  PaletteChoice.tealPink: (
    light: AppPalette(
      background: Color(0xFFEBF5F5),
      surface: Color(0xFFFFFFFF),
      tint: Color(0xFFD0E9E9),
      textPrimary: Color(0xFF0D2C30),
      textSecondary: Color(0xFF44636A),
      border: Color(0xFFC7DCDD),
      primary: Color(0xFF0A6870),
      onPrimary: Color(0xFFFFFFFF),
      celebration: Color(0xFFFF9DBB),
      onCelebration: Color(0xFF3A0A1C),
      error: Color(0xFFA8281E),
    ),
    dark: AppPalette(
      background: Color(0xFF08191C),
      surface: Color(0xFF10282C),
      tint: Color(0xFF1A3F45),
      textPrimary: Color(0xFFE9F8F8),
      textSecondary: Color(0xFF9FBFC3),
      border: Color(0xFF24474C),
      primary: Color(0xFF6FD3D8),
      onPrimary: Color(0xFF06201F),
      celebration: Color(0xFFFF9DBB),
      onCelebration: Color(0xFF3A0A1C),
      error: Color(0xFFFFA198),
    ),
  ),
  PaletteChoice.inkLime: (
    light: AppPalette(
      background: Color(0xFFF2F3EF),
      surface: Color(0xFFFFFFFF),
      tint: Color(0xFFE1E4DA),
      textPrimary: Color(0xFF181A15),
      textSecondary: Color(0xFF56594F),
      border: Color(0xFFD7DACF),
      primary: Color(0xFF24271F),
      onPrimary: Color(0xFFFFFFFF),
      celebration: Color(0xFFC4EE4B),
      onCelebration: Color(0xFF181A15),
      error: Color(0xFFA8281E),
    ),
    dark: AppPalette(
      background: Color(0xFF10110E),
      surface: Color(0xFF1C1E19),
      tint: Color(0xFF33372B),
      textPrimary: Color(0xFFF4F6EF),
      textSecondary: Color(0xFFB2B6A8),
      border: Color(0xFF363A30),
      primary: Color(0xFFE4E8DA),
      onPrimary: Color(0xFF181A15),
      celebration: Color(0xFFC4EE4B),
      onCelebration: Color(0xFF181A15),
      error: Color(0xFFFFA198),
    ),
  ),
};
