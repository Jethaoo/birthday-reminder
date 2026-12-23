import 'package:birthday_reminder/core/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('countdown labels', () {
    test('describes today, tomorrow and later dates', () {
      expect(countdownLabel(0), 'Today');
      expect(countdownLabel(1), 'Tomorrow');
      expect(countdownLabel(7), '7 days');
      expect(countdownLabel(-3), '3 days ago');
    });
  });

  group('date formatting', () {
    test('uses the documented short and long forms', () {
      final date = DateTime(2026, 9, 30);
      expect(longDate(date), '30 September');
      expect(shortDate(date), '30 Sep');
      expect(monthTitle(9, 2026), 'September 2026');
      expect(isoDate(date), '2026-09-30');
    });

    test('formats 24-hour reminder times as 12-hour labels', () {
      expect(formatReminderTime('09:00'), '9:00 AM');
      expect(formatReminderTime('00:30'), '12:30 AM');
      expect(formatReminderTime('13:45'), '1:45 PM');
      expect(formatReminderTime('not-a-time'), 'not-a-time');
    });

    test('converts picker values back to HH:mm', () {
      expect(toReminderTimeValue(9, 5), '09:05');
      expect(toReminderTimeValue(0, 0), '00:00');
    });
  });

  group('month weeks', () {
    test('start on Monday and leave out the neighbouring months', () {
      final weeks = monthWeeks(2026, 9);
      expect(weeks, hasLength(5));
      expect(weeks.every((week) => week.length == 7), isTrue);
      expect(weeks.first, [null, for (var day = 1; day <= 6; day += 1) DateTime(2026, 9, day)]);
      expect(weeks.last[2], DateTime(2026, 9, 30));
      expect(weeks.last[3], isNull);
    });

    test('take only the weeks the month needs', () {
      // 1 February 2027 is a Monday, and the month has exactly four weeks.
      expect(monthWeeks(2027, 2), hasLength(4));
      expect(monthWeeks(2026, 8), hasLength(6));
    });
  });

  test('isSameDay ignores the time component', () {
    expect(isSameDay(DateTime(2026, 9, 30, 8), DateTime(2026, 9, 30, 22)), isTrue);
    expect(isSameDay(DateTime(2026, 9, 30), DateTime(2026, 10, 1)), isFalse);
  });
}
