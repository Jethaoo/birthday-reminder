import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/reminder.dart';

/// One reminder with its switch, shared by the form and the detail screen.
class ReminderRow extends StatelessWidget {
  const ReminderRow({
    super.key,
    required this.reminder,
    required this.onToggle,
    required this.onDelete,
    this.onTap,
  });

  final Reminder reminder;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: palette.border))),
        child: Row(
          children: [
            Icon(Icons.notifications_none, color: palette.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reminder.label, style: text.titleSmall),
                  Text(
                    formatReminderTime(reminder.reminderTime),
                    style: text.bodyMedium?.copyWith(color: palette.textSecondary),
                  ),
                ],
              ),
            ),
            Switch(value: reminder.enabled, onChanged: onToggle),
            IconButton(
              tooltip: 'Delete reminder',
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
