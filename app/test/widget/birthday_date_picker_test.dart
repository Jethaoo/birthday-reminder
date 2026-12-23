import 'package:birthday_reminder/app/theme.dart';
import 'package:birthday_reminder/features/birthdays/presentation/birthday_date_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<List<BirthDate>> open(WidgetTester tester, BirthDate? value) async {
    final picked = <BirthDate>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: BirthDateField(value: value, onChanged: picked.add)),
      ),
    );
    await tester.tap(find.byType(BirthDateField));
    await tester.pumpAndSettle();
    return picked;
  }

  Finder wheel(int index) => find.byType(CupertinoPicker).at(index);

  testWidgets('keeps the year unknown unless one is chosen', (tester) async {
    final picked = await open(tester, null);

    await tester.drag(wheel(0), const Offset(0, -88));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set'));
    await tester.pumpAndSettle();

    expect(picked.single.year, isNull);
    expect(picked.single.month, 1);
    expect(picked.single.day, greaterThan(1));
  });

  testWidgets('opens on the saved date and returns it unchanged', (tester) async {
    final picked = await open(tester, (month: 9, day: 30, year: 1996));

    await tester.tap(find.text('Set'));
    await tester.pumpAndSettle();

    expect(picked.single, (month: 9, day: 30, year: 1996));
  });

  testWidgets('pulls the day back when the month is shorter', (tester) async {
    final picked = await open(tester, (month: 3, day: 31, year: 2001));

    // One step up the wheel, from March to February.
    await tester.drag(wheel(1), const Offset(0, 44));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set'));
    await tester.pumpAndSettle();

    expect(picked.single, (month: 2, day: 28, year: 2001));
  });

  testWidgets('cancel changes nothing', (tester) async {
    final picked = await open(tester, (month: 9, day: 30, year: null));

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(picked, isEmpty);
  });
}
