import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/providers.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/user_settings.dart';
import '../../../shared/widgets/calendar_page.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/person_avatar.dart';
import '../../../shared/widgets/states.dart';
import '../settings_providers.dart';

String _defaultReminderLabel(int daysBefore) {
  if (daysBefore == 0) return 'On birthday';
  if (daysBefore == 1) return '1 day before';
  return '$daysBefore days before';
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmLogout(context);
    if (!confirmed) return;
    await ref.read(authControllerProvider.notifier).signOut();
    if (context.mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    final user = ref.watch(authControllerProvider).user;
    final settings = ref.watch(settingsProvider);

    Future<void> apply(UserSettings next) async {
      try {
        await ref.read(settingsProvider.notifier).save(next);
      } on ApiException catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
        }
      }
    }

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
          Text('Settings', style: text.displaySmall),
          const SizedBox(height: 16),
          CalendarPage(
            onTap: () => context.push('/settings/account'),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  PersonAvatar(
                    initials: user?.initials ?? '?',
                    photoUrl: user?.photoUrl,
                    size: 52,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.name ?? 'Your account', style: text.titleMedium),
                        Text(
                          user?.email ?? '',
                          style: text.bodyMedium?.copyWith(color: palette.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: palette.textSecondary),
                ],
              ),
            ),
          ),
          const _Heading('Notifications'),
          ...settings.when(
            loading: () => const [LoadingSkeletonList(rows: 2, height: 44)],
            error: (error, _) => [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  error is ApiException ? error.message : 'Could not load preferences.',
                  style: text.bodyMedium?.copyWith(color: palette.error),
                ),
              ),
            ],
            data: (current) => [
              _SwitchRow(
                title: 'Birthday reminders',
                subtitle: 'Advance reminders you configured',
                value: current.remindersEnabled,
                onChanged: (value) => apply(current.copyWith(remindersEnabled: value)),
              ),
              _SwitchRow(
                title: "Today's birthdays",
                value: current.todayEnabled,
                onChanged: (value) => apply(current.copyWith(todayEnabled: value)),
              ),
              _SwitchRow(
                title: 'Tomorrow reminders',
                value: current.tomorrowEnabled,
                onChanged: (value) => apply(current.copyWith(tomorrowEnabled: value)),
              ),
              _SwitchRow(
                title: 'Notification sound',
                value: current.soundEnabled,
                onChanged: (value) => apply(current.copyWith(soundEnabled: value)),
              ),
            ],
          ),
          // Always visible: this is the only route to the reminder and test
          // notification screen, so it must not disappear when the settings
          // request fails (which is exactly when you need it).
          _LinkRow(
            title: 'Reminder & notification settings',
            subtitle: settings.maybeWhen(
              data: (current) =>
                  'Default: ${_defaultReminderLabel(current.defaultDaysBefore)} '
                  'at ${formatReminderTime(current.defaultReminderTime)}',
              orElse: () => 'Default timing, sound and test notification',
            ),
            onTap: () => context.push('/settings/notifications'),
          ),
          const _Heading('App'),
          // Some launchers cannot place a widget for an app, and the screen
          // would be a dead end there.
          if (ref.watch(canAddWidgetsProvider).valueOrNull ?? false)
            _LinkRow(
              icon: Icons.widgets_outlined,
              title: 'Home screen widgets',
              subtitle: 'See the next birthday without opening the app',
              onTap: () => context.push('/settings/widgets'),
            ),
          _LinkRow(
            icon: Icons.palette_outlined,
            title: 'Theme',
            subtitle: [
              switch (ref.watch(themeModeProvider)) {
                AppThemeMode.light => 'Light',
                AppThemeMode.dark => 'Dark',
                AppThemeMode.system => 'System',
              },
              ref.watch(paletteChoiceProvider).label,
            ].join(' · '),
            onTap: () => context.push('/settings/appearance'),
          ),
          _LinkRow(
            icon: Icons.info_outline,
            title: 'About Birthday Reminder',
            onTap: () => context.push('/settings/about'),
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => _logout(context, ref),
            child: const Text('Log out'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => context.push('/settings/account'),
            style: TextButton.styleFrom(foregroundColor: palette.error),
            child: const Text('Delete account'),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: paletteOf(context).textPrimary, width: 2)),
      ),
      child: Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      shape: Border(bottom: BorderSide(color: palette.border)),
      title: Text(title, style: text.titleSmall),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: text.bodyMedium?.copyWith(color: palette.textSecondary)),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.title, required this.onTap, this.subtitle, this.icon});

  final String title;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      shape: Border(bottom: BorderSide(color: palette.border)),
      leading: icon == null ? null : Icon(icon, color: palette.primary),
      title: Text(title, style: text.titleSmall),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: text.bodyMedium?.copyWith(color: palette.textSecondary)),
      trailing: Icon(Icons.chevron_right, color: palette.textSecondary),
      onTap: onTap,
    );
  }
}
