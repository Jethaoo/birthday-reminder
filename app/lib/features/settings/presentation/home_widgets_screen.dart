import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/widget_bridge.dart';
import 'home_widget_preview.dart';

/// Shows each home screen widget and asks Android to place the chosen one.
class HomeWidgetsScreen extends ConsumerStatefulWidget {
  const HomeWidgetsScreen({super.key});

  @override
  ConsumerState<HomeWidgetsScreen> createState() => _HomeWidgetsScreenState();
}

class _HomeWidgetsScreenState extends ConsumerState<HomeWidgetsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Android does not report whether the user accepted, so look again each time
  /// they come back from its dialog or from the home screen.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.invalidate(installedWidgetsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    final installed = ref.watch(installedWidgetsProvider).valueOrNull ?? const {};

    return Scaffold(
      appBar: AppBar(title: const Text('Home screen widgets')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          for (final kind in HomeWidgetKind.values) ...[
            _WidgetOption(
              kind: kind,
              isInstalled: installed.contains(kind),
              onAdd: () => ref.read(widgetBridgeProvider).requestAdd(kind),
            ),
            const SizedBox(height: 24),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 18, color: palette.textSecondary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Nothing happened? Hold an empty spot on your home screen, tap Widgets, '
                  'then find Birthday Reminder.',
                  style: text.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WidgetOption extends StatelessWidget {
  const _WidgetOption({
    required this.kind,
    required this.isInstalled,
    required this.onAdd,
  });

  final HomeWidgetKind kind;
  final bool isInstalled;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    final (title, description) = switch (kind) {
      HomeWidgetKind.nextBirthday => ('Next birthday', 'Small square, one person'),
      HomeWidgetKind.nextBirthdays => ('Next 3 birthdays', 'Wide, the three nearest'),
      HomeWidgetKind.todayAndNext => ('Today & next', 'Wide, today and who follows'),
    };
    // The theme's buttons fill the width; these sit at the end of a row.
    const buttonSize = Size(0, AppSpacing.minTouchTarget);

    return Column(
      children: [
        SizedBox(height: 136, child: HomeWidgetPreview(kind: kind)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleSmall),
                  if (isInstalled)
                    Row(
                      children: [
                        Icon(Icons.check_circle, size: 14, color: palette.accentText),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'On your home screen',
                            style: text.bodySmall?.copyWith(
                              color: palette.accentText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Text(description, style: text.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (isInstalled)
              OutlinedButton(
                onPressed: onAdd,
                style: OutlinedButton.styleFrom(minimumSize: buttonSize),
                child: Text('Add another', semanticsLabel: 'Add another $title widget'),
              )
            else
              FilledButton.icon(
                onPressed: onAdd,
                style: FilledButton.styleFrom(minimumSize: buttonSize),
                icon: const Icon(Icons.add, size: 18),
                label: Text('Add', semanticsLabel: 'Add $title widget'),
              ),
          ],
        ),
      ],
    );
  }
}
