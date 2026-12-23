import 'package:flutter/foundation.dart';

import '../../shared/models/birthday.dart';
import '../../shared/models/home_summary.dart';
import 'widget_bridge.dart';
import 'widget_snapshot.dart';

/// Keeps the home screen widgets fed from the Home data the app already has.
///
/// The backend stays the source of truth: this only ever publishes a snapshot of
/// what the app most recently fetched, and the widgets recompute the countdown
/// from those facts themselves.
class WidgetSync {
  const WidgetSync(this._bridge);

  final WidgetBridge _bridge;

  /// Publishes Home and the [others] after it, refreshes the widgets and re-arms
  /// the midnight refreshes.
  Future<void> publish(
    HomeSummary summary, {
    List<BirthdaySummary> others = const [],
    required String timezone,
    DateTime? now,
  }) async {
    final publishedAt = now ?? DateTime.now();
    try {
      await _bridge.saveSnapshot(
        WidgetSnapshot.fromHome(
          summary,
          others: others,
          timezone: timezone,
          syncedAt: publishedAt,
        ),
      );
      await _bridge.updateAll();
      await _bridge.scheduleRefreshes(publishedAt);
    } catch (error) {
      // A widget is never worth failing a screen over.
      debugPrint('Home screen widget sync skipped: $error');
    }
  }

  /// Redraws the widgets and re-arms the midnight refreshes, leaving the people
  /// they already have alone.
  Future<void> rearm({DateTime? now}) async {
    try {
      await _bridge.updateAll();
      await _bridge.scheduleRefreshes(now ?? DateTime.now());
    } catch (error) {
      debugPrint('Home screen widget re-arm skipped: $error');
    }
  }

  /// Redraws the widgets from what they already have, for a change that is not
  /// about the birthdays, such as the appearance.
  Future<void> redraw() async {
    try {
      await _bridge.updateAll();
    } catch (error) {
      debugPrint('Home screen widget redraw skipped: $error');
    }
  }

  /// Forgets the snapshot, so a signed-out phone never shows names on the home
  /// screen.
  Future<void> clear() async {
    try {
      await _bridge.clear();
      await _bridge.cancelRefreshes();
      await _bridge.updateAll();
    } catch (error) {
      debugPrint('Home screen widget clear skipped: $error');
    }
  }
}
