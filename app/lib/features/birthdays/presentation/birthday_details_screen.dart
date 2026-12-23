import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/navigation.dart';
import '../../../app/theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/birthday.dart';
import '../../../shared/models/reminder.dart';
import '../../../shared/widgets/calendar_page.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/person_avatar.dart';
import '../../../shared/widgets/states.dart';
import '../../photos/presentation/photo_viewer_screen.dart';
import '../birthday_providers.dart';
import 'reminder_editor.dart';

class BirthdayDetailsScreen extends ConsumerWidget {
  const BirthdayDetailsScreen({super.key, required this.birthdayId});

  final String birthdayId;

  Future<void> _addReminder(
    BuildContext context,
    WidgetRef ref,
    Birthday birthday,
  ) async {
    final reminder = await showAddReminderDialog(
      context,
      existing: birthday.reminders,
    );
    if (reminder == null) return;
    try {
      await ref
          .read(birthdayActionsProvider)
          .addReminder(birthday.id, reminder);
    } on ApiException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Birthday birthday,
  ) async {
    final confirmed = await confirmDeleteBirthday(context, birthday.name);
    if (!confirmed) return;

    try {
      await ref.read(birthdayActionsProvider).delete(birthday.id);
      if (context.mounted) context.go('/birthdays');
    } on ApiException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  /// Back must always land somewhere. A notification can open this screen with
  /// nothing beneath it, and popping the last route closes the app.
  void _leave(BuildContext context) => popOrGo(context, '/birthdays');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    final detail = ref.watch(birthdayDetailProvider(birthdayId));

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(context);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => _leave(context)),
          actions: [
            // In the app bar, so they never depend on how far the user scrolled.
            if (detail.valueOrNull case final birthday?) ...[
              IconButton(
                tooltip: 'Edit birthday',
                onPressed: () => context.push('/birthdays/${birthday.id}/edit'),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete birthday',
                onPressed: () => _delete(context, ref, birthday),
                color: palette.error,
                icon: const Icon(Icons.delete_outline),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
        body: detail.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.screenPadding),
            child: LoadingSkeletonList(rows: 4, height: 64),
          ),
          error: (error, _) => ErrorView(
            message: error is ApiException
                ? error.message
                : 'We could not load this birthday.',
            onRetry: () => ref.invalidate(birthdayDetailProvider(birthdayId)),
          ),
          data: (birthday) => ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              40,
            ),
            children: [
              Row(
                children: [
                  GestureDetector(
                    // Photos are private, so the viewer loads them with the
                    // same bearer token the avatar uses.
                    onTap: birthday.photoUrl == null
                        ? null
                        : () => PhotoViewerScreen.show(
                            context,
                            birthday.photoUrl!,
                            label: birthday.name,
                          ),
                    child: PersonAvatar(
                      initials: birthday.initials,
                      size: 64,
                      photoUrl: birthday.photoUrl,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(birthday.name, style: text.displaySmall),
                        if (birthday.relationship != null)
                          Text(
                            birthday.relationship!,
                            style: text.bodyMedium?.copyWith(color: palette.textSecondary),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _CountdownPage(birthday),
              _Section(
                title: 'Reminders',
                trailing: TextButton(
                  onPressed: () => _addReminder(context, ref, birthday),
                  child: const Text('Add'),
                ),
                child: birthday.reminders.isEmpty
                    ? Text('No reminders yet.', style: text.bodyMedium?.copyWith(color: palette.textSecondary))
                    : Column(
                        children: [
                          for (final reminder in birthday.reminders)
                            _ReminderRow(
                              birthday: birthday,
                              reminder: reminder,
                            ),
                        ],
                      ),
              ),
              _Section(
                title: 'Gift ideas',
                child: birthday.giftIdeas.isEmpty
                    ? Text('No gift ideas yet.', style: text.bodyMedium?.copyWith(color: palette.textSecondary))
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final idea in birthday.giftIdeas)
                            Chip(
                              label: Text(idea),
                              // Nothing to tap, so no need for the tap padding.
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                        ],
                      ),
              ),
              if ((birthday.notes ?? '').isNotEmpty) ...[
                _Section(
                  title: 'Notes',
                  child: Text(birthday.notes!, style: text.bodyMedium),
                ),
              ],
              if ((birthday.phone ?? '').isNotEmpty ||
                  (birthday.email ?? '').isNotEmpty) ...[
                _Section(
                  title: 'Contact',
                  child: Column(
                    children: [
                      if ((birthday.phone ?? '').isNotEmpty)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.phone_outlined, color: palette.primary),
                          title: Text(birthday.phone!),
                          trailing: const Icon(Icons.copy_rounded, size: 18),
                          onTap: () async {
                            await Clipboard.setData(
                              ClipboardData(text: birthday.phone!),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Phone number copied'),
                                ),
                              );
                            }
                          },
                        ),
                      if ((birthday.email ?? '').isNotEmpty)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.mail_outline, color: palette.primary),
                          title: Text(birthday.email!),
                          trailing: const Icon(Icons.copy_rounded, size: 18),
                          onTap: () async {
                            await Clipboard.setData(
                              ClipboardData(text: birthday.email!),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Email copied')),
                              );
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The next birthday as a calendar page, with the countdown beside the date.
class _CountdownPage extends StatelessWidget {
  const _CountdownPage(this.birthday);

  final Birthday birthday;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    final date = birthday.nextOccurrence;
    final isToday = birthday.daysUntil == 0;
    final born = DateTime(2000, birthday.birthdayMonth, birthday.birthdayDay);
    // 29 February is celebrated a day early in most years; say so.
    final moved = date.month != born.month || date.day != born.day;
    final details = [
      if (birthday.turningAge != null) 'Turns ${birthday.turningAge}',
      if (moved)
        ['born', longDate(born), ?birthday.birthYear].join(' ')
      else if (birthday.birthYear != null)
        'born ${birthday.birthYear}',
    ].join(', ');

    return MergeSemantics(
      child: CalendarPage(
        celebrating: isToday,
        header: CalendarPageLabels(weekdayName(date), monthName(date.month)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Row(
            children: [
              BigDate('${date.day}', size: 112),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: BigDate(
                        '${countdownLabel(birthday.daysUntil)}${isToday ? ' 🎂' : ''}',
                        size: 44,
                      ),
                    ),
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        details[0].toUpperCase() + details.substring(1),
                        style: text.bodyMedium?.copyWith(color: palette.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _ReminderRow extends ConsumerWidget {
  const _ReminderRow({required this.birthday, required this.reminder});

  final Birthday birthday;
  final Reminder reminder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = paletteOf(context);
    final actions = ref.read(birthdayActionsProvider);

    final text = Theme.of(context).textTheme;

    return Container(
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
        Switch(
          value: reminder.enabled,
          onChanged: (value) async {
            try {
              await actions.updateReminder(
                birthday.id,
                reminder.copyWith(enabled: value),
              );
            } on ApiException catch (error) {
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(error.message)));
              }
            }
          },
        ),
        IconButton(
          tooltip: 'Delete reminder',
          onPressed: () async {
            try {
              await actions.deleteReminder(birthday.id, reminder.id);
            } on ApiException catch (error) {
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(error.message)));
              }
            }
          },
          icon: Icon(Icons.delete_outline, color: palette.textSecondary),
        ),
      ],
      ),
    );
  }
}
