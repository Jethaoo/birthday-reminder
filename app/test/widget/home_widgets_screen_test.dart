import 'package:birthday_reminder/core/widgets/widget_bridge.dart';
import 'package:birthday_reminder/features/settings/presentation/home_widgets_screen.dart';
import 'package:birthday_reminder/features/settings/presentation/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';
import '../support/fake_widgets.dart';
import '../support/harness.dart';

void main() {
  late FakeWidgetBridge bridge;

  setUp(() {
    setUpPrefs();
    bridge = FakeWidgetBridge();
  });
  tearDown(() => bridge.dispose());

  Future<void> show(WidgetTester tester, Widget screen) async {
    await useTallSurface(tester);
    await tester.pumpWidget(
      wrapWithRouter(screen, api: FakeApi(), auth: signedInState, widgetBridge: bridge),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Settings opens the widgets page', (tester) async {
    await show(tester, const SettingsScreen());

    await tester.tap(find.text('Home screen widgets'));
    await tester.pumpAndSettle();

    expect(find.text('STUB /settings/widgets'), findsOneWidget);
  });

  testWidgets('Settings hides the row when the launcher cannot place widgets', (tester) async {
    bridge.canAdd = false;
    await show(tester, const SettingsScreen());

    expect(find.text('Home screen widgets'), findsNothing);
    expect(find.text('Theme'), findsOneWidget);
  });

  testWidgets('each Add button asks for its own widget', (tester) async {
    await show(tester, const HomeWidgetsScreen());

    for (var index = 0; index < HomeWidgetKind.values.length; index++) {
      await tester.tap(find.text('Add').at(index));
    }

    expect(bridge.addRequests, HomeWidgetKind.values);
  });

  testWidgets('marks a widget as added after returning to the app', (tester) async {
    await show(tester, const HomeWidgetsScreen());
    expect(find.text('On your home screen'), findsNothing);

    bridge.installedKinds.add(HomeWidgetKind.nextBirthdays);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('On your home screen'), findsOneWidget);
    expect(find.text('Add another'), findsOneWidget);
    expect(find.text('Add'), findsNWidgets(2));
  });

  // The test font draws every letter as a full square, about twice as wide as
  // the real one, so this is stricter than 1.3 sounds.
  testWidgets('fits a small phone with large text', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    bridge.installedKinds.addAll(HomeWidgetKind.values);

    await tester.pumpWidget(
      wrapWithRouter(
        const HomeWidgetsScreen(),
        api: FakeApi(),
        auth: signedInState,
        widgetBridge: bridge,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
