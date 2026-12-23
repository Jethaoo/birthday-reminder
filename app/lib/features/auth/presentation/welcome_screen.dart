import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../shared/widgets/calendar_page.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        // Scrolls only when large text or a small screen needs it.
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(),
                    const ExcludeSemantics(child: _SamplePage()),
                    const SizedBox(height: 32),
                    Text('Remember every birthday', style: text.displayMedium),
                    const SizedBox(height: 10),
                    Text(
                      'Save the dates, get a reminder before the day and keep gift ideas in one place.',
                      style: text.bodyLarge?.copyWith(color: palette.textSecondary),
                    ),
                    const Spacer(),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => context.push('/register'),
                      child: const Text('Get started'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => context.push('/login'),
                      child: const Text('Sign in'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What a birthday looks like in the app, before there is one to show.
class _SamplePage extends StatelessWidget {
  const _SamplePage();

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    return CalendarPage(
      celebrating: true,
      header: const CalendarPageLabels('Someone you love', 'Today'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const BigDate('23', size: 150),
            Icon(Icons.cake_rounded, size: 92, color: palette.primary),
          ],
        ),
      ),
    );
  }
}
