import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/palettes.dart';
import '../../../app/theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/providers.dart';
import '../../../shared/models/palette_choice.dart';
import '../../../shared/models/user_settings.dart';
import '../settings_providers.dart';

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    final mode = ref.watch(themeModeProvider);
    final choice = ref.watch(paletteChoiceProvider);

    Future<void> selectMode(AppThemeMode next) async {
      await ref.read(themeModeProvider.notifier).setMode(next);
      final settings = ref.read(settingsProvider).valueOrNull;
      if (settings == null) return;
      try {
        await ref.read(settingsProvider.notifier).save(settings.copyWith(themeMode: next));
      } on ApiException {
        // The local preference still applies; the server syncs on the next change.
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text('Mode', style: text.titleMedium),
          const SizedBox(height: 10),
          SegmentedButton<AppThemeMode>(
            segments: const [
              ButtonSegment(value: AppThemeMode.system, label: Text('System')),
              ButtonSegment(value: AppThemeMode.light, label: Text('Light')),
              ButtonSegment(value: AppThemeMode.dark, label: Text('Dark')),
            ],
            selected: {mode},
            showSelectedIcon: false,
            onSelectionChanged: (selection) => selectMode(selection.first),
          ),
          const SizedBox(height: 28),
          Text('Colours', style: text.titleMedium),
          const SizedBox(height: 2),
          for (final option in PaletteChoice.values)
            _PaletteOption(
              option: option,
              selected: option == choice,
              onTap: () => ref.read(paletteChoiceProvider.notifier).choose(option),
            ),
          const SizedBox(height: 16),
          Text(
            'Your home screen widgets change too. The app icon stays the same.',
            style: text.bodyMedium?.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _PaletteOption extends StatelessWidget {
  const _PaletteOption({required this.option, required this.selected, required this.onTap});

  final PaletteChoice option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);

    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: palette.border))),
            child: Row(
              children: [
                ExcludeSemantics(child: _PaletteSwatch(appPalettes[option]!.light)),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(option.label, style: Theme.of(context).textTheme.titleSmall),
                ),
                Icon(
                  selected ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: selected ? palette.primary : palette.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small calendar page in the palette's own colours, whatever theme is active.
class _PaletteSwatch extends StatelessWidget {
  const _PaletteSwatch(this.colors);

  final AppPalette colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 50,
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: paletteOf(context).border),
      ),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(7)),
      child: Column(
        children: [
          Container(height: 14, color: colors.primary),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  Text(
                    '23',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontFamily: AppFonts.numeral,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      height: 1,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: colors.celebration,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
