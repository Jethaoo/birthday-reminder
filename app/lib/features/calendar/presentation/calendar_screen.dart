import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/birthday.dart';
import '../../../shared/models/calendar_month.dart';
import '../../../shared/widgets/birthday_row.dart';
import '../../../shared/widgets/calendar_page.dart';
import '../../../shared/widgets/states.dart';
import '../calendar_providers.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late int _year = DateTime.now().year;
  late int _month = DateTime.now().month;
  late DateTime _selected = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  void _move(int months) {
    setState(() {
      final next = DateTime(_year, _month + months, 1);
      _year = next.year;
      _month = next.month;
    });
  }

  void _today() {
    final now = DateTime.now();
    setState(() {
      _year = now.year;
      _month = now.month;
      _selected = DateTime(now.year, now.month, now.day);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    final state = ref.watch(calendarProvider(calendarKey(_year, _month)));

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          12,
          AppSpacing.screenPadding,
          24,
        ),
        children: [
          Row(
            children: [
              Expanded(child: Text('Calendar', style: text.displaySmall)),
              OutlinedButton(
                onPressed: _today,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  backgroundColor: palette.surface,
                ),
                child: const Text('Today'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CalendarPage(
            header: Row(
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: () => _move(-1),
                  color: palette.onPrimary,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    monthTitle(_month, _year),
                    textAlign: TextAlign.center,
                    style: text.titleMedium?.copyWith(color: palette.onPrimary),
                  ),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: () => _move(1),
                  color: palette.onPrimary,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
              child: Column(
                children: [
                  MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.2,
                    child: Row(
                      children: [
                        for (final label in const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'])
                          Expanded(
                            child: Center(child: Text(label, style: text.labelMedium)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  state.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 100),
                      child: CircularProgressIndicator(),
                    ),
                    error: (error, _) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: ErrorView(
                        title: 'Calendar unavailable',
                        message: error is ApiException ? error.message : 'Please try again.',
                        onRetry: () => ref.invalidate(calendarProvider(calendarKey(_year, _month))),
                      ),
                    ),
                    data: (month) => _Grid(
                      month: month,
                      weeks: monthWeeks(_year, _month),
                      selected: _selected,
                      onSelect: (date) => setState(() => _selected = date),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(weekdayDate(_selected), style: text.titleMedium),
          state.maybeWhen(
            data: (month) {
              final people = month.dayFor(_selected)?.birthdays ?? const [];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (people.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        'No birthdays on this day.',
                        style: text.bodyMedium?.copyWith(color: palette.textSecondary),
                      ),
                    ),
                  for (final birthday in people)
                    BirthdayRow(
                      birthday: birthday,
                      showDate: false,
                      onTap: () => context.push('/birthdays/${birthday.id}'),
                    ),
                  const SizedBox(height: 14),
                  _MonthSummary(month),
                ],
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// How many birthdays the month has, and how many are left of the current one.
class _MonthSummary extends StatelessWidget {
  const _MonthSummary(this.month);

  final CalendarMonth month;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final now = DateTime.now();
    final isCurrent = month.year == now.year && month.month == now.month;
    final total = month.days.fold<int>(0, (sum, day) => sum + day.count);
    final left = month.days
        .where((day) => day.date.day > now.day)
        .fold<int>(0, (sum, day) => sum + day.count);

    return Text(
      [
        '$total birthday${total == 1 ? '' : 's'} in ${monthName(month.month)}',
        if (isCurrent) '$left still to come',
      ].join(' · '),
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: palette.textSecondary),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({
    required this.month,
    required this.weeks,
    required this.selected,
    required this.onSelect,
  });

  final CalendarMonth month;
  final List<List<DateTime?>> weeks;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    return Column(
      children: [
        for (final week in weeks)
          Row(
            children: [
              for (final date in week)
                Expanded(
                  child: date == null
                      ? const SizedBox(height: 54)
                      : _DayCell(
                          date: date,
                          people: month.dayFor(date)?.birthdays ?? const [],
                          isToday: isSameDay(date, today),
                          isSelected: isSameDay(date, selected),
                          onTap: () => onSelect(date),
                        ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.people,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime date;
  final List<BirthdaySummary> people;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    final hasBirthday = people.isNotEmpty;
    final celebrating = isToday && hasBirthday;
    final color = celebrating
        ? palette.onCelebration
        : isToday
        ? palette.primary
        : palette.textPrimary;

    return Semantics(
      label: [
        longDate(date),
        if (isToday) 'today',
        if (hasBirthday) people.map((person) => person.name).join(', '),
      ].join(', '),
      button: true,
      selected: isSelected,
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: Material(
          color: celebrating
              ? palette.celebration
              : hasBirthday
              ? palette.tint
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: isSelected ? BorderSide(color: palette.primary, width: 2) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 52,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BigDate('${date.day}', size: 21, color: color),
                  const SizedBox(height: 3),
                  SizedBox(
                    height: 14,
                    child: hasBirthday
                        ? Text(
                            // One person by initials, more by how many.
                            people.length == 1 ? people.first.initials : '${people.length}',
                            textScaler: TextScaler.noScaling,
                            style: text.labelSmall?.copyWith(color: color, letterSpacing: 0),
                          )
                        : isToday
                        ? Center(
                            child: Container(
                              width: 14,
                              height: 3,
                              decoration: BoxDecoration(
                                color: palette.primary,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
