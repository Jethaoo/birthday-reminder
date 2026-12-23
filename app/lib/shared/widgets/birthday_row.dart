import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/utils/date_utils.dart';
import '../models/birthday.dart';
import 'calendar_page.dart';
import 'person_avatar.dart';

/// One person in a list, led by the date of their next birthday.
class BirthdayRow extends StatelessWidget {
  const BirthdayRow({
    super.key,
    required this.birthday,
    this.onTap,
    this.showMonth = false,
    this.showRelationship = true,
    this.showDate = true,
    this.divider = true,
  });

  final BirthdaySummary birthday;
  final VoidCallback? onTap;

  /// For lists that are not already under a month heading.
  final bool showMonth;
  final bool showRelationship;

  /// False where the date is in the heading; the avatar leads instead.
  final bool showDate;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    final date = birthday.nextOccurrence;
    final isToday = birthday.daysUntil == 0;
    final details = [
      if (showMonth) monthName(date.month),
      if (showRelationship) ?birthday.relationship,
      if (birthday.turningAge != null) 'turns ${birthday.turningAge}',
    ].join(' · ');
    final avatar = PersonAvatar(
      initials: birthday.initials,
      photoUrl: birthday.photoUrl,
      size: showDate ? 38 : 44,
    );

    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: divider
              ? BoxDecoration(border: Border(bottom: BorderSide(color: palette.border)))
              : null,
          child: Row(
            children: [
              if (showDate)
                SizedBox(
                  width: 50,
                  child: Column(
                    children: [
                      BigDate('${date.day}', size: 36),
                      const SizedBox(height: 3),
                      Text(
                        shortWeekday(date),
                        style: text.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                )
              else
                avatar,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(birthday.name, style: text.titleSmall?.copyWith(fontSize: 16)),
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        details,
                        style: text.bodyMedium?.copyWith(color: palette.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              // Only a real photo earns a place here; initials would repeat the name.
              if (showDate && (birthday.photoUrl ?? '').isNotEmpty) ...[
                const SizedBox(width: 10),
                avatar,
              ],
              const SizedBox(width: 12),
              if (isToday)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: palette.celebration,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    countdownLabel(0),
                    style: text.labelLarge?.copyWith(color: palette.onCelebration),
                  ),
                )
              else
                Text(
                  countdownLabel(birthday.daysUntil),
                  style: text.labelLarge?.copyWith(color: palette.primary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
