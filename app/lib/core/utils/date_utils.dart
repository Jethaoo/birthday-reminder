import 'package:intl/intl.dart';

const _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String monthName(int month) => _monthNames[(month - 1).clamp(0, 11)];

/// `30 September`
String longDate(DateTime date) => '${date.day} ${monthName(date.month)}';

/// `30 Sep`
String shortDate(DateTime date) => '${date.day} ${monthName(date.month).substring(0, 3)}';

/// `Tuesday, 23 September`
String weekdayDate(DateTime date) => '${weekdayName(date)}, ${longDate(date)}';

const _weekdays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// `Tue`
String shortWeekday(DateTime date) => _weekdays[date.weekday - 1];

/// `Tuesday`
String weekdayName(DateTime date) => DateFormat('EEEE').format(date);

/// `2026-09-30`, matching the API date format.
String isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// `Today`, `Tomorrow`, `7 days`.
String countdownLabel(int daysUntil) {
  if (daysUntil == 0) return 'Today';
  if (daysUntil == 1) return 'Tomorrow';
  if (daysUntil > 1) return '$daysUntil days';
  return '${daysUntil.abs()} days ago';
}

/// `09:00` rendered as `9:00 AM`.
String formatReminderTime(String hhmm) {
  final parts = hhmm.split(':');
  if (parts.length != 2) return hhmm;
  final hour = int.tryParse(parts[0]);
  if (hour == null) return hhmm;
  final period = hour >= 12 ? 'PM' : 'AM';
  final displayHour = hour % 12 == 0 ? 12 : hour % 12;
  return '$displayHour:${parts[1]} $period';
}

/// Converts an hour/minute pair into the API's `HH:mm` value.
String toReminderTimeValue(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

/// The days of a month in weeks starting on Monday, with null where the first
/// and last weeks reach into another month.
List<List<DateTime?>> monthWeeks(int year, int month) {
  final leading = DateTime(year, month).weekday - DateTime.monday;
  final days = DateTime(year, month + 1, 0).day;
  return [
    for (var start = -leading; start < days; start += 7)
      [
        for (var day = start + 1; day <= start + 7; day += 1)
          day < 1 || day > days ? null : DateTime(year, month, day),
      ],
  ];
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// `September 2026`
String monthTitle(int month, int year) => '${monthName(month)} $year';
