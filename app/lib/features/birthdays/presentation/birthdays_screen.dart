import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/birthday.dart';
import '../../../shared/widgets/birthday_row.dart';
import '../../../shared/widgets/states.dart';
import '../birthday_providers.dart';

const _filters = <({String value, String label})>[
  (value: 'all', label: 'All'),
  (value: 'today', label: 'Today'),
  (value: 'this_week', label: 'This week'),
  (value: 'this_month', label: 'This month'),
  (value: 'family', label: 'Family'),
  (value: 'friend', label: 'Friend'),
  (value: 'colleague', label: 'Colleague'),
  (value: 'other', label: 'Other'),
];

const _sorts = <({String value, String label})>[
  (value: 'upcoming', label: 'Upcoming'),
  (value: 'name', label: 'Name'),
  (value: 'recently_added', label: 'Recently added'),
];

class BirthdaysScreen extends ConsumerStatefulWidget {
  const BirthdaysScreen({super.key});

  @override
  ConsumerState<BirthdaysScreen> createState() => _BirthdaysScreenState();
}

class _BirthdaysScreenState extends ConsumerState<BirthdaysScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.extentAfter < 320) {
        ref.read(birthdayListProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(birthdayListProvider.notifier).setSearch(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;
    final state = ref.watch(birthdayListProvider);
    final current = state.valueOrNull;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding, 12, AppSpacing.screenPadding, 0),
            child: Row(
              children: [
                Expanded(child: Text('Birthdays', style: text.displaySmall)),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  tooltip: 'Sort birthdays',
                  initialValue: current?.sort ?? 'upcoming',
                  onSelected: (value) => ref.read(birthdayListProvider.notifier).setSort(value),
                  itemBuilder: (context) => [
                    for (final sort in _sorts)
                      PopupMenuItem(value: sort.value, child: Text(sort.label)),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        const Icon(Icons.sort_rounded, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          _sorts.firstWhere((sort) => sort.value == (current?.sort ?? 'upcoming')).label,
                          style: text.labelLarge,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding, 8, AppSpacing.screenPadding, 0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search birthdays...',
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final selected = (current?.filter ?? 'all') == filter.value;
                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) => ref.read(birthdayListProvider.notifier).setFilter(filter.value),
                  label: Text(
                    filter.label,
                    style: text.bodyMedium?.copyWith(
                      color: selected ? palette.background : palette.textPrimary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  showCheckmark: false,
                  side: BorderSide(color: selected ? palette.textPrimary : palette.border),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: state.when(
              loading: () => ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: const [LoadingSkeletonList(rows: 5)],
              ),
              error: (error, _) => ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  const SizedBox(height: 60),
                  ErrorView(
                    title: 'We could not load birthdays',
                    message: error is ApiException ? error.message : 'Please try again.',
                    onRetry: () => ref.read(birthdayListProvider.notifier).refresh(),
                  ),
                ],
              ),
              data: (list) {
                if (list.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () => ref.read(birthdayListProvider.notifier).refresh(),
                    child: ListView(
                      controller: _scrollController,
                      children: [
                        const SizedBox(height: 40),
                        EmptyState(
                          title: (list.search.isEmpty && list.filter == 'all')
                              ? 'No birthdays yet'
                              : 'No birthdays found',
                          message: (list.search.isEmpty && list.filter == 'all')
                              ? 'Add your first birthday and never forget an important date.'
                              : 'Try another search or filter.',
                          action: (list.search.isEmpty && list.filter == 'all')
                              ? FilledButton(
                                  onPressed: () => context.push('/birthdays/new'),
                                  child: const Text('Add birthday'),
                                )
                              : null,
                        ),
                      ],
                    ),
                  );
                }

                final rows = _rows(list);
                return RefreshIndicator(
                  onRefresh: () => ref.read(birthdayListProvider.notifier).refresh(),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenPadding,
                      0,
                      AppSpacing.screenPadding,
                      16,
                    ),
                    itemCount: rows.length + 1,
                    itemBuilder: (context, index) {
                      if (index == rows.length) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: list.loadingMore
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Text(
                                    list.hasMore
                                        ? 'Scroll for more'
                                        : '${list.total} in total',
                                    style: text.bodySmall,
                                  ),
                          ),
                        );
                      }

                      return switch (rows[index]) {
                        _MonthRow(:final title, :final count) => _MonthHeading(title, count),
                        _PersonRow(:final birthday, :final last) => BirthdayRow(
                            birthday: birthday.toSummary(),
                            showMonth: list.sort != 'upcoming',
                            divider: !last,
                            onTap: () => context.push('/birthdays/${birthday.id}'),
                          ),
                      };
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

sealed class _Row {}

class _MonthRow extends _Row {
  _MonthRow(this.title, this.count);

  final String title;

  /// Null while more people of this month may still be loading.
  final int? count;
}

class _PersonRow extends _Row {
  _PersonRow(this.birthday, {required this.last});

  final Birthday birthday;

  /// The last one before a heading or the end, which needs no divider.
  final bool last;
}

/// Upcoming birthdays come in date order, so they can sit under their months.
/// The other sorts mix the months, and stay one list.
List<_Row> _rows(BirthdayListState list) {
  final items = list.items;
  if (list.sort != 'upcoming') {
    return [for (final item in items) _PersonRow(item, last: item == items.last)];
  }

  final now = DateTime.now();
  final rows = <_Row>[];
  for (var start = 0; start < items.length;) {
    final date = items[start].nextOccurrence;
    var end = start + 1;
    while (end < items.length &&
        items[end].nextOccurrence.month == date.month &&
        items[end].nextOccurrence.year == date.year) {
      end += 1;
    }
    // This month returns at the end of the list for birthdays already past.
    final nextYear = date.month == now.month && date.year > now.year;
    rows.add(
      _MonthRow(
        nextYear ? monthTitle(date.month, date.year) : monthName(date.month),
        end == items.length && list.hasMore ? null : end - start,
      ),
    );
    for (var index = start; index < end; index += 1) {
      rows.add(_PersonRow(items[index], last: index == end - 1));
    }
    start = end;
  }
  return rows;
}

class _MonthHeading extends StatelessWidget {
  const _MonthHeading(this.title, this.count);

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final text = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.textPrimary, width: 2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: Text(title, style: text.titleMedium)),
          ),
          if (count != null)
            Text(
              '$count birthday${count == 1 ? '' : 's'}',
              style: text.bodyMedium?.copyWith(color: palette.textSecondary),
            ),
        ],
      ),
    );
  }
}
