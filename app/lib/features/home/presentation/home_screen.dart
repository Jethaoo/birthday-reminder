import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/providers.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/birthday.dart';
import '../../../shared/models/home_summary.dart';
import '../../../shared/widgets/birthday_row.dart';
import '../../../shared/widgets/calendar_page.dart';
import '../../../shared/widgets/person_avatar.dart';
import '../../../shared/widgets/states.dart';
import '../home_providers.dart';
import 'week_strip.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    final home = ref.watch(homeProvider);
    final user = ref.watch(authControllerProvider).user;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () => ref.read(homeProvider.notifier).refresh(),
        child: home.when(
          loading: () => ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: const [LoadingSkeletonList(rows: 4, height: 88)],
          ),
          error: (error, _) => ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              const SizedBox(height: 80),
              ErrorView(
                message: error is ApiException
                    ? error.message
                    : 'We could not load your birthdays.',
                onRetry: () => ref.invalidate(homeProvider),
              ),
            ],
          ),
          data: (summary) => ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              12,
              AppSpacing.screenPadding,
              24,
            ),
            children: [
              _Header(
                greeting: _greeting(),
                initials: user?.initials ?? '?',
                photoUrl: user?.photoUrl,
                onProfileTap: () => context.push('/settings/account'),
              ),
              const SizedBox(height: 16),
              ..._sections(context, summary),
              if (summary.today.isEmpty && summary.upcoming.isEmpty) ...[
                EmptyState(
                  title: 'No birthdays yet',
                  message:
                      'Add your first birthday and never forget an important date.',
                  action: FilledButton(
                    onPressed: () => context.push('/birthdays/new'),
                    child: const Text('Add birthday'),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'Times shown in ${user?.timezone ?? 'your timezone'}',
                  style: text.bodySmall?.copyWith(color: palette.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the calendar page leads with, and the lists below it.
List<Widget> _sections(BuildContext context, HomeSummary summary) {
  final now = DateTime.now();
  final today = summary.today;
  final upcoming = summary.upcoming;
  void open(BirthdaySummary person) => context.push('/birthdays/${person.id}');

  // The page already shows one person, so the lists carry on after them.
  final lead = today.firstOrNull ?? upcoming.firstOrNull;
  final comingUp = (today.isEmpty ? upcoming.skip(1) : upcoming).take(3).toList();

  return [
    if (lead == null)
      _NobodyPage(date: now)
    else
      _LeadPage(birthday: lead, isToday: today.isNotEmpty, onTap: () => open(lead)),
    for (final person in today.skip(1))
      BirthdayRow(birthday: person, onTap: () => open(person)),
    const SizedBox(height: 14),
    WeekStrip(
      today: now,
      birthdays: [...today, ...upcoming],
      onTap: (people) => people.length == 1 ? open(people.first) : context.go('/calendar'),
    ),
    if (lead != null) ...[
      const SizedBox(height: 14),
      SectionHeader(
        title: 'Coming up',
        trailing: TextButton(
          onPressed: () => context.go('/birthdays'),
          child: const Text('View all'),
        ),
      ),
      if (comingUp.isEmpty)
        Text(
          'Nobody else is coming up.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: paletteOf(context).textSecondary,
              ),
        ),
      for (final person in comingUp)
        BirthdayRow(
          birthday: person,
          showMonth: true,
          showRelationship: false,
          divider: person != comingUp.last,
          onTap: () => open(person),
        ),
    ],
  ];
}

/// Today's birthday, or the next one when nobody has theirs today.
class _LeadPage extends StatelessWidget {
  const _LeadPage({required this.birthday, required this.isToday, required this.onTap});

  final BirthdaySummary birthday;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    final date = birthday.nextOccurrence;

    return MergeSemantics(
      child: CalendarPage(
        celebrating: isToday,
        onTap: onTap,
        header: CalendarPageLabels(weekdayName(date), monthName(date.month)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Row(
            children: [
              BigDate('${date.day}', size: 128),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((birthday.photoUrl ?? '').isNotEmpty) ...[
                      PersonAvatar(
                        initials: birthday.initials,
                        photoUrl: birthday.photoUrl,
                        size: 44,
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      isToday ? 'Birthday today' : 'Next birthday',
                      style: text.bodyMedium?.copyWith(color: palette.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      birthday.name,
                      style: text.titleLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (!isToday || birthday.turningAge != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        [
                          if (!isToday) countdownLabel(birthday.daysUntil),
                          if (birthday.turningAge != null)
                            isToday
                                ? 'Turns ${birthday.turningAge}'
                                : 'turns ${birthday.turningAge}',
                        ].join(' · '),
                        style: text.bodyMedium?.copyWith(fontSize: 15),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            'View details',
                            style: text.labelLarge?.copyWith(color: palette.primary),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.arrow_forward, size: 18, color: palette.primary),
                      ],
                    ),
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

/// Today's page when nothing has been saved yet.
class _NobodyPage extends StatelessWidget {
  const _NobodyPage({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return CalendarPage(
      header: CalendarPageLabels(weekdayName(date), monthName(date.month)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Row(
          children: [
            BigDate('${date.day}', size: 128),
            const SizedBox(width: 18),
            Expanded(
              child: Text('No birthdays today', style: Theme.of(context).textTheme.titleLarge),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.greeting,
    required this.initials,
    required this.onProfileTap,
    this.photoUrl,
  });

  final String greeting;
  final String initials;
  final String? photoUrl;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(greeting, style: Theme.of(context).textTheme.displaySmall)),
        const SizedBox(width: 12),
        Semantics(
          button: true,
          label: 'Open account',
          child: InkWell(
            onTap: onProfileTap,
            customBorder: const CircleBorder(),
            child: PersonAvatar(initials: initials, size: 48, photoUrl: photoUrl),
          ),
        ),
      ],
    );
  }
}
