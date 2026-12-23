import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/widget_bridge.dart';

/// A drawing of a home screen widget with sample people, scaled to fit.
///
/// The real widgets are drawn natively (`CountdownWidgets.kt`), so a change to
/// their design needs repeating here.
class HomeWidgetPreview extends StatelessWidget {
  const HomeWidgetPreview({super.key, required this.kind});

  final HomeWidgetKind kind;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final isSquare = kind == HomeWidgetKind.nextBirthday;

    return ExcludeSemantics(
      // A picture of a widget, so its text keeps to the picture's scale.
      child: MediaQuery.withNoTextScaling(
        child: FittedBox(
          child: Container(
            width: isSquare ? 160 : 330,
            height: 160,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(22),
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: palette.border),
            ),
            child: DefaultTextStyle(
              // The widgets use the phone's own font rather than the app's.
              style: TextStyle(fontFamily: 'Roboto', color: palette.textPrimary, height: 1.2),
              child: switch (kind) {
                HomeWidgetKind.nextBirthday => const _Page(
                    strip: 'Mon 28 Dec',
                    days: 5,
                    name: 'Mary Jane',
                    detail: 'Turns 28',
                  ),
                HomeWidgetKind.nextBirthdays => const Row(
                    children: [
                      SizedBox(
                        width: 134,
                        child: _Page(
                          strip: 'Mon 28 Dec',
                          days: 5,
                          name: 'Mary Jane',
                          detail: 'Turns 28',
                        ),
                      ),
                      VerticalDivider(width: 1),
                      Expanded(child: _ComingUp()),
                    ],
                  ),
                HomeWidgetKind.todayAndNext => const Row(
                    children: [
                      SizedBox(
                        width: 134,
                        child: _Page(strip: 'Today', name: 'John Doe', detail: 'Turns 30'),
                      ),
                      VerticalDivider(width: 1),
                      Expanded(child: _NextUp()),
                    ],
                  ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The calendar page: a count, or a cake under the birthday colour when [days]
/// is null.
class _Page extends StatelessWidget {
  const _Page({required this.strip, required this.name, required this.detail, this.days});

  final String strip;
  final String name;
  final String detail;
  final int? days;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final isToday = days == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: isToday ? palette.celebration : palette.primary,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            strip,
            style: TextStyle(
              color: isToday ? palette.onCelebration : palette.onPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 2, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: isToday
                        ? const Text('🎂', style: TextStyle(fontSize: 34))
                        : Text.rich(
                            TextSpan(
                              text: '$days',
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w900,
                                height: 1,
                              ),
                              children: const [
                                TextSpan(
                                  text: ' days',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
                Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                Text(detail, style: TextStyle(fontSize: 12, color: palette.textSecondary)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ComingUp extends StatelessWidget {
  const _ComingUp();

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Expanded(
            child: _Person(
              initials: 'SH',
              tint: palette.tint,
              name: 'Siti Hassan',
              highlight: '12 days',
              detail: ' · 4 Jan',
            ),
          ),
          Divider(color: palette.border),
          Expanded(
            child: _Person(
              initials: 'RK',
              tint: palette.tint,
              name: 'Raj Kumar',
              highlight: '35 days',
              detail: ' · 27 Jan',
            ),
          ),
        ],
      ),
    );
  }
}

class _NextUp extends StatelessWidget {
  const _NextUp();

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Next up',
            style: TextStyle(
              color: palette.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: _Person(
              initials: 'MJ',
              tint: palette.tint,
              name: 'Mary Jane',
              detail: '28 Dec · turns 28',
              footer: 'In 5 days',
            ),
          ),
        ],
      ),
    );
  }
}

class _Person extends StatelessWidget {
  const _Person({
    required this.initials,
    required this.tint,
    required this.name,
    required this.detail,
    this.highlight,
    this.footer,
  });

  final String initials;
  final Color tint;
  final String name;
  final String detail;
  final String? highlight;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);

    return Row(
      children: [
        CircleAvatar(
          radius: 17,
          backgroundColor: tint,
          child: Text(
            initials,
            style: TextStyle(
              fontFamily: 'Roboto',
              color: palette.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
              Text.rich(
                TextSpan(
                  style: TextStyle(color: palette.textSecondary, fontSize: 12),
                  children: [
                    if (highlight != null)
                      TextSpan(
                        text: highlight,
                        style: TextStyle(
                          color: palette.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    TextSpan(text: detail),
                  ],
                ),
                maxLines: 1,
              ),
              if (footer != null)
                Text(
                  footer!,
                  style: TextStyle(
                    color: palette.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
