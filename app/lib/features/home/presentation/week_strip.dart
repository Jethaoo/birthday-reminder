import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/birthday.dart';
import '../../../shared/widgets/person_avatar.dart';

/// The next seven days, with whoever has a birthday sitting on their day.
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.today, required this.birthdays, required this.onTap});

  final DateTime today;
  final List<BirthdaySummary> birthdays;
  final void Function(List<BirthdaySummary> people) onTap;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var offset = 0; offset < 7; offset += 1)
            Expanded(
              child: Builder(
                builder: (context) {
                  final date = DateTime(today.year, today.month, today.day + offset);
                  final people = [
                    for (final person in birthdays)
                      if (isSameDay(person.nextOccurrence, date)) person,
                  ];
                  final celebrating = offset == 0 && people.isNotEmpty;
                  final color = celebrating ? palette.onCelebration : palette.textPrimary;

                  return Semantics(
                    label: [
                      weekdayDate(date),
                      if (people.isNotEmpty) people.map((person) => person.name).join(', '),
                    ].join(', '),
                    button: people.isNotEmpty,
                    excludeSemantics: true,
                    onTap: people.isEmpty ? null : () => onTap(people),
                    child: Material(
                      color: celebrating
                          ? palette.celebration
                          : offset == 0
                          ? palette.tint
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: people.isEmpty ? null : () => onTap(people),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Column(
                            children: [
                              Text(
                                shortWeekday(date),
                                style: text.bodySmall?.copyWith(
                                  color: celebrating
                                      ? palette.onCelebration
                                      : palette.textSecondary,
                                ),
                              ),
                              Text(
                                '${date.day}',
                                style: text.headlineSmall?.copyWith(fontSize: 20, color: color),
                              ),
                              const SizedBox(height: 4),
                              SizedBox(
                                height: 28,
                                child: people.isEmpty
                                    ? null
                                    : PersonAvatar(
                                        // More than one person: how many, not who.
                                        initials: people.length == 1
                                            ? people.first.initials
                                            : '${people.length}',
                                        photoUrl: people.length == 1
                                            ? people.first.photoUrl
                                            : null,
                                        size: 28,
                                        background: palette.textPrimary,
                                        foreground: palette.background,
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
