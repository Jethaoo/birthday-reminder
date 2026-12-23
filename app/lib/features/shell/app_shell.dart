import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../shared/widgets/dialogs.dart';
import '../../shared/widgets/offline_banner.dart';

/// Bottom-navigation shell: four tabs around the Add button.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const _tabLocations = {
    '/home',
    '/birthdays',
    '/calendar',
    '/settings',
  };
  static const _tabIndexByLocation = {
    '/home': 0,
    '/birthdays': 1,
    '/calendar': 2,
    '/settings': 3,
  };

  /// Tabs are switched without route changes on Android's back stack, so keep
  /// their visit order here and unwind it before allowing the app to close.
  late final List<int> _tabHistory = [widget.navigationShell.currentIndex];
  GoRouter? _router;
  bool _handlingBack = false;
  bool _confirmingExit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.of(context);
    if (identical(router, _router)) return;
    _router?.routerDelegate.removeListener(_recordTabChange);
    _router = router;
    router.routerDelegate.addListener(_recordTabChange);
    _recordTabChange();
  }

  void _recordTabChange() {
    final index = _tabIndexByLocation[_router?.state.matchedLocation];
    if (index != null && _tabHistory.last != index) _tabHistory.add(index);
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_recordTabChange);
    super.dispose();
  }

  void _goBranch(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  Future<bool> _handleBack() async {
    // Let full-screen routes above the shell handle their own back action.
    if (!_tabLocations.contains(GoRouter.of(context).state.matchedLocation)) {
      return false;
    }
    if (_confirmingExit) {
      Navigator.of(context, rootNavigator: true).maybePop(false);
      return true;
    }
    if (_handlingBack) return true;
    _handlingBack = true;

    try {
      if (_tabHistory.length > 1) {
        _tabHistory.removeLast();
        widget.navigationShell.goBranch(_tabHistory.last);
        return true;
      }

      _confirmingExit = true;
      final shouldExit = await confirmExitApp(context);
      if (mounted && shouldExit) SystemNavigator.pop();
      return true;
    } finally {
      _handlingBack = false;
      _confirmingExit = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackButtonListener(
      onBackButtonPressed: _handleBack,
      child: Scaffold(
        body: Column(
          children: [
            // The banner sits above the screen content, so it owns the top inset.
            const SafeArea(bottom: false, child: OfflineBanner()),
            // SafeArea clears the inset only for its own child, so clear it here
            // too or every tab would pad for the status bar a second time.
            Expanded(
              child: Builder(
                builder: (context) => MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: widget.navigationShell,
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _TabBar(
          currentIndex: widget.navigationShell.currentIndex,
          onSelected: _goBranch,
          onAdd: () => context.push('/birthdays/new'),
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.currentIndex, required this.onSelected, required this.onAdd});

  final int currentIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;

  static const _tabs = [
    (icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: 'Home'),
    (icon: Icons.celebration_outlined, selectedIcon: Icons.celebration_rounded, label: 'Birthdays'),
    (
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month_rounded,
      label: 'Calendar',
    ),
    (icon: Icons.settings_outlined, selectedIcon: Icons.settings_rounded, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);

    Widget tab(int index) {
      final selected = index == currentIndex;
      final color = selected ? palette.primary : palette.textSecondary;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          child: InkResponse(
            onTap: () => onSelected(index),
            radius: 44,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(selected ? _tabs[index].selectedIcon : _tabs[index].icon, color: color),
                const SizedBox(height: 3),
                Text(
                  _tabs[index].label,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: color,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      color: palette.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: palette.border))),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 70,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  tab(0),
                  tab(1),
                  SizedBox(
                    width: 66,
                    child: Center(
                      child: IconButton.filled(
                        onPressed: onAdd,
                        tooltip: 'Add birthday',
                        icon: const Icon(Icons.add, size: 28),
                        style: IconButton.styleFrom(
                          backgroundColor: palette.primary,
                          foregroundColor: palette.onPrimary,
                          fixedSize: const Size.square(50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ),
                  tab(2),
                  tab(3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
