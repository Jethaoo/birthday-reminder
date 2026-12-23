import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/widgets/calendar_page.dart';

/// A birthday as people know it: the year is often a mystery.
typedef BirthDate = ({int month, int day, int? year});

/// The form's date, shown as the calendar page it will become.
///
/// The wheels open in a sheet rather than sitting in the form, where scrolling
/// past them would quietly change the date.
class BirthDateField extends StatelessWidget {
  const BirthDateField({super.key, required this.value, required this.onChanged});

  final BirthDate? value;
  final ValueChanged<BirthDate> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    final date = value;

    Future<void> pick() async {
      final picked = await showBirthDatePicker(context, initial: date);
      if (picked != null) onChanged(picked);
    }

    return Semantics(
      button: true,
      child: MergeSemantics(
        child: CalendarPage(
          onTap: pick,
          header: CalendarPageLabels('Birthday', date == null ? 'Choose' : 'Change'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
            child: Row(
              children: [
                BigDate(
                  date == null ? '?' : '${date.day}',
                  size: 72,
                  color: date == null ? palette.textSecondary : null,
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        date == null ? 'Select month and day' : monthName(date.month),
                        style: text.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        date?.year == null ? 'Year is optional' : 'Born ${date!.year}',
                        style: text.bodyMedium?.copyWith(color: palette.textSecondary),
                      ),
                      if (date != null && date.month == 2 && date.day == 29)
                        Text(
                          'Celebrated on 28 February when there is no leap day.',
                          style: text.bodyMedium?.copyWith(color: palette.textSecondary),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<BirthDate?> showBirthDatePicker(BuildContext context, {BirthDate? initial}) {
  return showModalBottomSheet<BirthDate>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PickerSheet(initial ?? (month: 1, day: 1, year: null)),
  );
}

class _PickerSheet extends StatefulWidget {
  const _PickerSheet(this.initial);

  final BirthDate initial;

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  static const _firstYear = 1900;

  late int _month = widget.initial.month;
  late int _day = widget.initial.day;
  late int? _year = widget.initial.year;

  /// The newest year first, after a blank for "not known".
  final int _thisYear = DateTime.now().year;

  late final _dayWheel = FixedExtentScrollController(initialItem: _day - 1);
  late final _monthWheel = FixedExtentScrollController(initialItem: _month - 1);
  late final _yearWheel = FixedExtentScrollController(
    initialItem: _year == null ? 0 : _thisYear - _year! + 1,
  );

  /// Without a year, 29 February stays possible.
  int get _daysInMonth => DateTime(_year ?? 2024, _month + 1, 0).day;

  @override
  void dispose() {
    _dayWheel.dispose();
    _monthWheel.dispose();
    _yearWheel.dispose();
    super.dispose();
  }

  void _update(VoidCallback change) {
    setState(change);
    // A shorter month pulls the day back with it.
    if (_day > _daysInMonth) {
      _day = _daysInMonth;
      _dayWheel.jumpToItem(_day - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;

    Widget wheel({
      required String label,
      required FixedExtentScrollController controller,
      required int count,
      required String Function(int index) itemLabel,
      required ValueChanged<int> onSelected,
      int flex = 2,
    }) {
      return Expanded(
        flex: flex,
        child: Column(
          children: [
            Text(label, style: text.labelMedium),
            SizedBox(
              height: 190,
              child: CupertinoPicker.builder(
                scrollController: controller,
                itemExtent: 44,
                childCount: count,
                onSelectedItemChanged: onSelected,
                selectionOverlay: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.symmetric(
                      horizontal: BorderSide(color: palette.primary, width: 2),
                    ),
                  ),
                ),
                itemBuilder: (context, index) => Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(itemLabel(index), style: text.titleLarge),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Birthday', style: text.titleLarge),
            const SizedBox(height: 2),
            Text(
              'Leave the year blank if you do not know it.',
              style: text.bodyMedium?.copyWith(color: palette.textSecondary),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                wheel(
                  label: 'Day',
                  controller: _dayWheel,
                  count: _daysInMonth,
                  itemLabel: (index) => '${index + 1}',
                  onSelected: (index) => _update(() => _day = index + 1),
                ),
                const SizedBox(width: 10),
                wheel(
                  label: 'Month',
                  controller: _monthWheel,
                  count: 12,
                  itemLabel: (index) => monthName(index + 1),
                  onSelected: (index) => _update(() => _month = index + 1),
                  flex: 3,
                ),
                const SizedBox(width: 10),
                wheel(
                  label: 'Year',
                  controller: _yearWheel,
                  count: _thisYear - _firstYear + 2,
                  itemLabel: (index) => index == 0 ? '–' : '${_thisYear - index + 1}',
                  onSelected: (index) =>
                      _update(() => _year = index == 0 ? null : _thisYear - index + 1),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop((month: _month, day: _day, year: _year)),
              child: const Text('Set'),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
