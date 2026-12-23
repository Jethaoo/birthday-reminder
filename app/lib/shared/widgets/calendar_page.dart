import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// A page from a tear-off calendar: a coloured strip on top, the content below
/// and the edges of the next pages showing underneath.
class CalendarPage extends StatelessWidget {
  const CalendarPage({
    super.key,
    required this.child,
    this.header,
    this.celebrating = false,
    this.onTap,
  });

  /// Sits in the coloured strip. Text and icons take the strip's own colour.
  final Widget? header;
  final Widget child;

  /// Uses the birthday colour. Only for a birthday that is today.
  final bool celebrating;
  final VoidCallback? onTap;

  static const _radius = BorderRadius.all(Radius.circular(AppSpacing.cardRadius));

  /// How far the pages underneath show, so the next widget clears them.
  static const _stackHeight = 6.0;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final onStrip = celebrating ? palette.onCelebration : palette.onPrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: _stackHeight),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: _radius,
          boxShadow: [
            BoxShadow(color: palette.border, offset: const Offset(0, 5), spreadRadius: -1),
            BoxShadow(color: palette.border, offset: const Offset(0, 9), spreadRadius: -3),
          ],
        ),
        child: Material(
          color: palette.surface,
          borderRadius: _radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (header != null)
                  Ink(
                    color: celebrating ? palette.celebration : palette.primary,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 42),
                      child: IconTheme.merge(
                        data: IconThemeData(color: onStrip),
                        child: DefaultTextStyle.merge(
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(color: onStrip),
                          child: Center(child: header),
                        ),
                      ),
                    ),
                  ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The usual strip: one label at each end.
class CalendarPageLabels extends StatelessWidget {
  const CalendarPageLabels(this.start, this.end, {super.key});

  final String start;
  final String end;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(start)),
          const SizedBox(width: 12),
          Flexible(child: Text(end, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

/// A date in the condensed calendar numerals.
///
/// The size is fixed: these are already large, and the layouts around them give
/// the room that text scaling needs to the names and labels instead.
class BigDate extends StatelessWidget {
  const BigDate(this.text, {super.key, required this.size, this.color});

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textScaler: TextScaler.noScaling,
      maxLines: 1,
      softWrap: false,
      style: TextStyle(
        fontFamily: AppFonts.numeral,
        fontWeight: FontWeight.w800,
        fontSize: size,
        height: 0.9,
        letterSpacing: size * -0.02,
        color: color ?? paletteOf(context).textPrimary,
      ),
    );
  }
}
