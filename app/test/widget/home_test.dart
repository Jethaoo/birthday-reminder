import 'package:birthday_reminder/features/home/presentation/home_screen.dart';
import 'package:birthday_reminder/core/api/api_exception.dart';
import 'package:birthday_reminder/shared/models/birthday.dart';
import 'package:birthday_reminder/shared/models/home_summary.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';
import '../support/harness.dart';

HomeSummary summaryWith({
  required List<BirthdaySummary> today,
  required List<BirthdaySummary> upcoming,
}) => HomeSummary(
  today: today,
  upcoming: upcoming,
  monthlySummary: MonthlySummary(
    month: 9,
    monthName: 'September',
    year: 2026,
    total: today.length + upcoming.length,
    upcoming: upcoming.length,
    today: today.length,
  ),
);

BirthdaySummary summary({
  required String id,
  required String name,
  int daysUntil = 5,
  int? turningAge,
}) => BirthdaySummary(
  id: id,
  name: name,
  birthdayMonth: 9,
  birthdayDay: 30,
  relationship: 'Friend',
  nextOccurrence: DateTime(2026, 9, 30),
  daysUntil: daysUntil,
  turningAge: turningAge,
);

void main() {
  setUp(() {
    setUpPrefs();
  });

  testWidgets('leads with a birthday today and lists who is next', (tester) async {
    await useTallSurface(tester);
    final api = FakeApi(
      home: summaryWith(
        today: [
          summary(id: 'a', name: 'Sarah Tan', daysUntil: 0, turningAge: 26),
        ],
        upcoming: [
          summary(id: 'b', name: 'Alex Lim', daysUntil: 12),
          summary(id: 'c', name: 'Jason Lee', daysUntil: 19),
        ],
      ),
    );

    await tester.pumpWidget(
      wrapWithRouter(const HomeScreen(), api: api, auth: signedInState),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Sarah Tan'), findsOneWidget);
    expect(find.text('Birthday today'), findsOneWidget);
    expect(find.text('Turns 26'), findsOneWidget);
    expect(find.text('Alex Lim'), findsOneWidget);
    expect(find.text('12 days'), findsOneWidget);
    expect(find.text('Jason Lee'), findsOneWidget);
  });

  testWidgets('leads with the next birthday when nobody has theirs today', (tester) async {
    await useTallSurface(tester);
    final api = FakeApi(
      home: summaryWith(
        today: const [],
        upcoming: [
          summary(id: 'b', name: 'Alex Lim', daysUntil: 12, turningAge: 28),
          summary(id: 'c', name: 'Jason Lee', daysUntil: 19),
        ],
      ),
    );

    await tester.pumpWidget(wrapWithRouter(const HomeScreen(), api: api, auth: signedInState));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Next birthday'), findsOneWidget);
    expect(find.text('12 days · turns 28'), findsOneWidget);
    // Shown on the page, so not repeated in the list under it.
    expect(find.text('Alex Lim'), findsOneWidget);

    await tester.tap(find.text('View details'));
    await tester.pumpAndSettle();
    expect(find.text('STUB /birthdays/:id'), findsOneWidget);
  });

  testWidgets('lists everyone who shares today', (tester) async {
    await useTallSurface(tester);
    final api = FakeApi(
      home: summaryWith(
        today: [
          summary(id: 'a', name: 'Sarah Tan', daysUntil: 0),
          summary(id: 'b', name: 'Alex Lim', daysUntil: 0),
        ],
        upcoming: const [],
      ),
    );

    await tester.pumpWidget(wrapWithRouter(const HomeScreen(), api: api, auth: signedInState));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Sarah Tan'), findsOneWidget);
    expect(find.text('Alex Lim'), findsOneWidget);
    expect(find.text('Nobody else is coming up.'), findsOneWidget);
  });

  testWidgets('shows the empty state when there is nothing saved', (
    tester,
  ) async {
    final api = FakeApi(
      home: summaryWith(today: const [], upcoming: const []),
    );

    await tester.pumpWidget(
      wrapWithRouter(const HomeScreen(), api: api, auth: signedInState),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('No birthdays today'), findsOneWidget);
    expect(find.text('No birthdays yet'), findsOneWidget);
  });

  testWidgets('renders the error state with a retry action', (tester) async {
    final api = FakeApi()
      ..nextError = ApiException(
        ApiErrorCode.network,
        'No internet connection.',
      );

    await tester.pumpWidget(
      wrapWithRouter(const HomeScreen(), api: api, auth: signedInState),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('No internet connection.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('opens the account page from the profile avatar', (tester) async {
    final api = FakeApi(
      home: summaryWith(today: const [], upcoming: const []),
    );

    await tester.pumpWidget(
      wrapWithRouter(const HomeScreen(), api: api, auth: signedInState),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('JD'));
    await tester.pumpAndSettle();

    expect(find.text('STUB /settings/account'), findsOneWidget);
  });
}
