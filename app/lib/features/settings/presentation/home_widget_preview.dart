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
                HomeWidgetKind.nextBirthday => const _Block(
                    heading: 'Next birthday',
                    days: 5,
                    name: 'Mary Jane',
                    detail: '28 Dec · turns 28',
                    numberSize: 56,
                  ),
                HomeWidgetKind.nextBirthdays => const Row(
                    children: [
                      SizedBox(
                        width: 128,
                        child: _Block(
                          heading: 'Next',
                          days: 5,
                          name: 'Mary Jane',
                          detail: 'Mon 28 Dec',
                        ),
                      ),
                      Expanded(child: _ComingUp()),
                    ],
                  ),
                HomeWidgetKind.todayAndNext => const Row(
                    children: [
                      SizedBox(
                        width: 128,
                        child: _Block(heading: 'Today', name: 'John Doe', detail: 'Turns 30'),
                      ),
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

/// The solid block: green with a count, or coral with a cake when [days] is null.
class _Block extends StatelessWidget {
  const _Block({
    required this.heading,
    required this.name,
    required this.detail,
    this.days,
    this.numberSize = 44,
  });

  final String heading;
  final String name;
  final String detail;
  final int? days;
  final double numberSize;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final isToday = days == null;

    return Container(
      color: isToday ? palette.accent : palette.primary,
      padding: const EdgeInsets.all(14),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: isToday ? lightPalette.textPrimary : palette.onPrimary,
          fontSize: 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(heading, style: const TextStyle(fontWeight: FontWeight.w500)),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: isToday
                    ? const Text('🎂', style: TextStyle(fontSize: 35))
                    : Text.rich(
                        TextSpan(
                          text: '$days',
                          style: TextStyle(
                            fontSize: numberSize,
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
            Text(detail),
          ],
        ),
      ),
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
              tint: palette.avatarTints[3],
              name: 'Siti Hassan',
              highlight: '12 days',
              detail: ' · Mon 4 Jan',
            ),
          ),
          Divider(color: palette.border),
          Expanded(
            child: _Person(
              initials: 'RK',
              tint: palette.avatarTints[1],
              name: 'Raj Kumar',
              highlight: '35 days',
              detail: ' · Wed 27 Jan',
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
              tint: palette.avatarTints[0],
              name: 'Mary Jane',
              detail: '28 Dec · turns 28',
            ),
          ),
          Text(
            'In 5 days',
            style: TextStyle(
              color: palette.accentText,
              fontSize: 15,
              fontWeight: FontWeight.w900,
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
  });

  final String initials;
  final Color tint;
  final String name;
  final String detail;
  final String? highlight;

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
                          color: palette.accentText,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    TextSpan(text: detail),
                  ],
                ),
                maxLines: 1,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
