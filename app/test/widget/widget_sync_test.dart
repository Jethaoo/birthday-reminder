import 'dart:async';

import 'package:birthday_reminder/app/theme.dart';
import 'package:birthday_reminder/app/widget_coordinator.dart';
import 'package:birthday_reminder/app/router.dart';
import 'package:birthday_reminder/core/api/api_exception.dart';
import 'package:birthday_reminder/core/api/birthday_reminder_api.dart';
import 'package:birthday_reminder/core/providers.dart';
import 'package:birthday_reminder/core/widgets/widget_bridge.dart';
import 'package:birthday_reminder/features/home/home_providers.dart';
import 'package:birthday_reminder/shared/models/birthday.dart';
import 'package:birthday_reminder/shared/models/home_summary.dart';
import 'package:birthday_reminder/shared/models/user_settings.dart';
import 'package:birthday_reminder/shared/models/palette_choice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_api.dart';
import '../support/fake_widgets.dart';
import '../support/harness.dart';

BirthdaySummary person({
  required String id,
  required String name,
  int daysUntil = 7,
  int day = 30,
}) =>
    BirthdaySummary(
      id: id,
      name: name,
      birthdayMonth: 9,
      birthdayDay: day,
      birthYear: 2000,
      nextOccurrence: DateTime(2026, 9, day),
      daysUntil: daysUntil,
      turningAge: 26,
    );

HomeSummary homeWith({required String nextUp}) => HomeSummary(
      today: [person(id: 'birthday-1', name: 'Sarah Tan', daysUntil: 0)],
      upcoming: [person(id: 'birthday-2', name: nextUp, daysUntil: 12)],
      monthlySummary: const MonthlySummary(
        month: 9,
        monthName: 'September',
        year: 2026,
        total: 2,
        upcoming: 1,
        today: 1,
      ),
    );

/// Loads Home but fails the longer list the widgets also ask for.
class NoListApi extends FakeApi {
  NoListApi({super.home});

  @override
  Future<BirthdayPage> birthdays(BirthdayQuery query) async =>
      throw ApiException(ApiErrorCode.network, 'No internet connection.');
}

/// Holds the Home response back until [release], like a slow connection.
class SlowHomeApi extends FakeApi {
  SlowHomeApi({super.home});

  final _gate = Completer<void>();

  void release() => _gate.complete();

  @override
  Future<HomeSummary> home() async {
    await _gate.future;
    return super.home();
  }
}

ProviderContainer containerWith(FakeWidgetBridge bridge, {FakeApi? api}) {
  return ProviderContainer(
    overrides: [
      apiProvider.overrideWithValue(api ?? FakeApi(home: homeWith(nextUp: 'Alex Lim'))),
      sessionStoreProvider.overrideWithValue(FakeSessionStore()),
      deviceTimezoneProvider.overrideWith((ref) => 'Asia/Kuala_Lumpur'),
      widgetBridgeProvider.overrideWithValue(bridge),
      authControllerProvider.overrideWith(() => FakeAuthController(testUser)),
    ],
  );
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    setUpPrefs();
  });

  test('publishes the Home snapshot to the widgets', () async {
    final bridge = FakeWidgetBridge();
    addTearDown(bridge.dispose);
    final container = containerWith(bridge);
    addTearDown(container.dispose);

    await container.read(homeProvider.future);
    await pumpEventQueue();

    final published = bridge.snapshots.single;
    expect(published.birthdays.map((birthday) => birthday.name).toList(), [
      'Sarah Tan',
      'Alex Lim',
    ]);
    expect(published.timezone, 'Asia/Kuala_Lumpur');
    expect(bridge.updates, 1);
  });

  test('publishes the people after the ones Home lists', () async {
    final bridge = FakeWidgetBridge();
    addTearDown(bridge.dispose);
    final api = FakeApi(
      home: homeWith(nextUp: 'Mary Jane'),
      birthdays: [
        sampleBirthday(id: 'birthday-2', name: 'Mary Jane', daysUntil: 12),
        for (var index = 0; index < 40; index++)
          sampleBirthday(id: 'later-$index', name: 'Later $index', daysUntil: 20 + index),
      ],
    );
    final container = containerWith(bridge, api: api);
    addTearDown(container.dispose);

    await container.read(homeProvider.future);
    await pumpEventQueue();

    final names = bridge.snapshots.single.birthdays.map((birthday) => birthday.name).toList();
    expect(names, hasLength(30));
    expect(names.take(3), ['Sarah Tan', 'Mary Jane', 'Later 0']);
  });

  test('falls back to Home when the longer list fails', () async {
    final bridge = FakeWidgetBridge();
    addTearDown(bridge.dispose);
    final container = containerWith(bridge, api: NoListApi(home: homeWith(nextUp: 'Mary Jane')));
    addTearDown(container.dispose);

    await container.read(homeProvider.future);
    await pumpEventQueue();

    expect(bridge.snapshots.single.birthdays, hasLength(2));
  });

  test('arms a refresh just after each of the next local midnights', () async {
    final bridge = FakeWidgetBridge();
    addTearDown(bridge.dispose);
    final container = containerWith(bridge);
    addTearDown(container.dispose);

    await container.read(homeProvider.future);
    await pumpEventQueue();

    expect(bridge.scheduledTimes, hasLength(refreshNights));
    expect(
      bridge.scheduledTimes.map((time) => '${time.hour}:${time.minute}').toSet(),
      {'0:5'},
    );
    final now = DateTime.now();
    expect(bridge.scheduledTimes.first, DateTime(now.year, now.month, now.day + 1, 0, 5));
  });

  test('a failed widget write never breaks the Home screen', () async {
    final bridge = FakeWidgetBridge()..failWrites = true;
    addTearDown(bridge.dispose);
    final container = containerWith(bridge);
    addTearDown(container.dispose);

    final summary = await container.read(homeProvider.future);

    expect(summary.today.single.name, 'Sarah Tan');
  });

  test('signing out takes the names back off the home screen', () async {
    final bridge = FakeWidgetBridge();
    addTearDown(bridge.dispose);
    final container = containerWith(bridge);
    addTearDown(container.dispose);

    await container.read(homeProvider.future);
    await pumpEventQueue();
    await container.read(authControllerProvider.notifier).signOut(notifyServer: false);
    await pumpEventQueue();

    expect(bridge.cleared, isTrue);
    expect(bridge.snapshots, isEmpty);
    expect(bridge.cancels, 1);
    expect(bridge.updates, 2);
  });

  test('Home finishing after sign-out does not put the names back', () async {
    final bridge = FakeWidgetBridge();
    addTearDown(bridge.dispose);
    final api = SlowHomeApi(home: homeWith(nextUp: 'Alex Lim'));
    final container = containerWith(bridge, api: api);
    addTearDown(container.dispose);

    container.listen(homeProvider, (_, _) {});
    await pumpEventQueue();
    await container.read(authControllerProvider.notifier).signOut(notifyServer: false);
    api.release();
    await pumpEventQueue();

    expect(bridge.cleared, isTrue);
    expect(bridge.snapshots, isEmpty);
  });

  test('changing the appearance redraws the widgets', () async {
    final bridge = FakeWidgetBridge();
    addTearDown(bridge.dispose);
    final container = containerWith(bridge);
    addTearDown(container.dispose);

    await container.read(themeModeProvider.notifier).setMode(AppThemeMode.dark);
    await pumpEventQueue();

    expect(bridge.updates, 1);
    expect(bridge.snapshots, isEmpty);
  });

  test('choosing a palette saves it for the widgets, then redraws them', () async {
    final bridge = FakeWidgetBridge();
    addTearDown(bridge.dispose);
    final container = containerWith(bridge);
    addTearDown(container.dispose);

    await container.read(paletteChoiceProvider.notifier).choose(PaletteChoice.inkLime);
    await pumpEventQueue();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('pref_palette'), 'inkLime');
    expect(container.read(paletteChoiceProvider), PaletteChoice.inkLime);
    expect(bridge.updates, 1);
  });

  testWidgets('resuming re-arms the widgets without replacing their people', (tester) async {
    final bridge = FakeWidgetBridge();
    addTearDown(bridge.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          widgetBridgeProvider.overrideWithValue(bridge),
          authControllerProvider.overrideWith(() => FakeAuthController(testUser)),
        ],
        child: const WidgetCoordinator(child: SizedBox.shrink()),
      ),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(bridge.schedules, 1);
    expect(bridge.updates, 1);
    expect(bridge.snapshots, isEmpty);
  });

  testWidgets('a widget tap opens the person it points at', (tester) async {
    final bridge = FakeWidgetBridge();
    addTearDown(bridge.dispose);

    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
        GoRoute(
          path: '/birthdays/:id',
          builder: (_, state) =>
              Scaffold(body: Text('BIRTHDAY ${state.pathParameters['id']}')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiProvider.overrideWithValue(FakeApi()),
          sessionStoreProvider.overrideWithValue(FakeSessionStore()),
          deviceTimezoneProvider.overrideWith((ref) => 'Asia/Kuala_Lumpur'),
          widgetBridgeProvider.overrideWithValue(bridge),
          authControllerProvider.overrideWith(() => FakeAuthController(testUser)),
          routerProvider.overrideWithValue(router),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
          builder: (context, child) =>
              WidgetCoordinator(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);

    bridge.emit(Uri.parse('birthdayreminder://birthdays/birthday-9'));
    await tester.pumpAndSettle();

    expect(find.text('BIRTHDAY birthday-9'), findsOneWidget);
  });
}
