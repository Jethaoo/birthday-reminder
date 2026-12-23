import 'package:birthday_reminder/app/palettes.dart';
import 'package:birthday_reminder/app/theme.dart';
import 'package:birthday_reminder/core/providers.dart';
import 'package:birthday_reminder/features/settings/presentation/appearance_screen.dart';
import 'package:birthday_reminder/shared/models/palette_choice.dart';
import 'package:birthday_reminder/shared/models/user_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_api.dart';
import '../support/fake_widgets.dart';
import '../support/harness.dart';

/// The Appearance screen under the same theme wiring as the real app.
Widget _app(FakeWidgetBridge bridge) => ProviderScope(
      overrides: [
        apiProvider.overrideWithValue(FakeApi()),
        sessionStoreProvider.overrideWithValue(FakeSessionStore()),
        widgetBridgeProvider.overrideWithValue(bridge),
        authControllerProvider.overrideWith(() => FakeAuthController(testUser)),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp(
          theme: AppTheme.light(ref.watch(paletteChoiceProvider)),
          darkTheme: AppTheme.dark(ref.watch(paletteChoiceProvider)),
          themeMode: switch (ref.watch(themeModeProvider)) {
            AppThemeMode.light => ThemeMode.light,
            AppThemeMode.dark => ThemeMode.dark,
            AppThemeMode.system => ThemeMode.system,
          },
          home: const AppearanceScreen(),
        ),
      ),
    );

AppPalette _palette(WidgetTester tester) =>
    paletteOf(tester.element(find.text('Colours')));

void main() {
  late FakeWidgetBridge bridge;

  setUp(() {
    setUpPrefs();
    bridge = FakeWidgetBridge();
    addTearDown(bridge.dispose);
  });

  testWidgets('starts on the default and recolours the app when another is tapped', (tester) async {
    await tester.pumpWidget(_app(bridge));
    await tester.pumpAndSettle();
    expect(_palette(tester).primary, appPalettes[PaletteChoice.tealPink]!.light.primary);

    await tester.tap(find.text('Red and black'));
    await tester.pumpAndSettle();

    expect(_palette(tester).primary, appPalettes[PaletteChoice.redBlack]!.light.primary);
  });

  testWidgets('keeps the chosen colours in dark mode', (tester) async {
    await tester.pumpWidget(_app(bridge));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ink and lime'));
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(_palette(tester).background, appPalettes[PaletteChoice.inkLime]!.dark.background);
  });

  testWidgets('restores the saved choice on the next start', (tester) async {
    SharedPreferences.setMockInitialValues({'pref_palette': 'plumApricot'});
    await tester.pumpWidget(_app(bridge));
    await tester.pumpAndSettle();

    expect(_palette(tester).primary, appPalettes[PaletteChoice.plumApricot]!.light.primary);
  });

  testWidgets('says which colours are selected and fits large text on a small phone', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(bridge));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Teal and pink'));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.text('Teal and pink')),
      isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true, label: 'Teal and pink'),
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  test('a look read before launch is there from the first frame', () {
    final container = ProviderContainer(
      overrides: [
        savedLookProvider.overrideWithValue(
          (mode: AppThemeMode.dark, palette: PaletteChoice.redBlack),
        ),
      ],
    );
    addTearDown(container.dispose);

    // Synchronously, so the launch sequence never shows the default first.
    expect(container.read(themeModeProvider), AppThemeMode.dark);
    expect(container.read(paletteChoiceProvider), PaletteChoice.redBlack);
  });
}
