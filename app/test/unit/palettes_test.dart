import 'dart:io';
import 'dart:math';

import 'package:birthday_reminder/app/palettes.dart';
import 'package:birthday_reminder/shared/models/palette_choice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  final lighter = max(a.computeLuminance(), b.computeLuminance());
  final darker = min(a.computeLuminance(), b.computeLuminance());
  return (lighter + 0.05) / (darker + 0.05);
}

String _hex(Color color) =>
    '0x${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

void main() {
  test('every choice has a palette', () {
    expect(appPalettes.keys, unorderedEquals(PaletteChoice.values));
  });

  for (final MapEntry(key: choice, value: pair) in appPalettes.entries) {
    for (final (brightness, colors) in [('light', pair.light), ('dark', pair.dark)]) {
      test('${choice.label}, $brightness: small text is readable', () {
        final pairs = {
          'text on background': (colors.textPrimary, colors.background),
          'text on surface': (colors.textPrimary, colors.surface),
          'text on tint': (colors.textPrimary, colors.tint),
          'secondary on background': (colors.textSecondary, colors.background),
          'secondary on surface': (colors.textSecondary, colors.surface),
          'secondary on tint': (colors.textSecondary, colors.tint),
          'link on background': (colors.primary, colors.background),
          'link on surface': (colors.primary, colors.surface),
          'link on tint': (colors.primary, colors.tint),
          'button text': (colors.onPrimary, colors.primary),
          'birthday text': (colors.onCelebration, colors.celebration),
          'error on background': (colors.error, colors.background),
          'error on surface': (colors.error, colors.surface),
        };
        for (final MapEntry(key: name, value: (foreground, background)) in pairs.entries) {
          expect(_contrast(foreground, background), greaterThanOrEqualTo(4.5), reason: name);
        }
      });
    }
  }

  test('the Android widgets use the same colours', () {
    final kotlin = File(
      'android/app/src/main/kotlin/com/birthdayreminder/app/widget/WidgetPalette.kt',
    ).readAsStringSync();
    expect(kotlin, contains('DEFAULT_PALETTE = "${PaletteChoice.fallback.name}"'));

    for (final MapEntry(key: choice, value: pair) in appPalettes.entries) {
      final start = kotlin.indexOf('"${choice.name}" to PalettePair(');
      expect(start, isNonNegative, reason: choice.name);
      final darkStart = kotlin.indexOf('dark = WidgetPalette(', start);
      final end = kotlin.indexOf('" to PalettePair(', darkStart);

      for (final (block, colors) in [
        (kotlin.substring(start, darkStart), pair.light),
        (kotlin.substring(darkStart, end < 0 ? null : end), pair.dark),
      ]) {
        final fields = {
          'surface': colors.surface,
          'tint': colors.tint,
          'textPrimary': colors.textPrimary,
          'textSecondary': colors.textSecondary,
          'border': colors.border,
          'primary': colors.primary,
          'onPrimary': colors.onPrimary,
          'celebration': colors.celebration,
          'onCelebration': colors.onCelebration,
        };
        for (final MapEntry(key: name, value: color) in fields.entries) {
          expect(block, contains(' $name = Color(${_hex(color)})'), reason: '${choice.name} $name');
        }
      }
    }
  });

  test('an unknown saved name falls back to the default', () {
    expect(PaletteChoice.fromName('gone'), PaletteChoice.tealPink);
    expect(PaletteChoice.fromName(null), PaletteChoice.tealPink);
    expect(PaletteChoice.fromName('inkLime'), PaletteChoice.inkLime);
  });
}
