import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/birthday_reminder_api.dart';
import '../../core/providers.dart';
import '../../core/widgets/widget_snapshot.dart';
import '../../shared/models/birthday.dart';
import '../../shared/models/home_summary.dart';

/// Home data with a cached fallback so the dashboard still renders offline.
class HomeController extends AsyncNotifier<HomeSummary> {
  @override
  Future<HomeSummary> build() async {
    ref.watch(sessionUserIdProvider);
    ref.watch(apiProvider);
    ref.watch(cacheStoreProvider);
    return _load();
  }

  /// Refreshes in place for a foreground or reconnect refresh: the dashboard
  /// keeps what it has until the server answers, so a background refresh never
  /// flashes a skeleton — or an error — over what the user is reading.
  Future<void> revalidate() async {
    final next = await AsyncValue.guard(_load);
    if (next.hasValue) state = next;
  }

  Future<HomeSummary> _load() async {
    final api = ref.read(apiProvider);
    final cache = ref.read(cacheStoreProvider);
    final userId = ref.read(sessionUserIdProvider);
    try {
      final summary = await api.home();
      await cache.saveHome(summary);
      ref.invalidate(lastSyncedProvider);
      // Keep the home screen widgets on the same data the dashboard is showing.
      // Not awaited: the dashboard should never wait on a launcher.
      if (userId != null) unawaited(_publishToWidgets(summary, userId));
      return summary;
    } on ApiException catch (error) {
      // An ended session is not a reason to show the last snapshot.
      if (error.isUnauthorized) rethrow;
      final cached = await cache.readHome();
      if (cached != null) return cached;
      rethrow;
    }
  }

  /// Home lists only the next few people, so the widgets also get the ones after
  /// them. Without that list they still get what Home has.
  Future<void> _publishToWidgets(HomeSummary summary, String userId) async {
    try {
      var others = const <BirthdaySummary>[];
      try {
        final page = await ref
            .read(apiProvider)
            .birthdays(const BirthdayQuery(limit: WidgetSnapshot.maxBirthdays));
        others = [for (final birthday in page.items) birthday.toSummary()];
      } on ApiException catch (error) {
        debugPrint('Home screen widgets get Home only: $error');
      }

      // Skipped when the session ended during the requests, or the names would
      // come back after sign-out had cleared them.
      if (ref.read(sessionUserIdProvider) != userId) return;
      await ref.read(widgetSyncProvider).publish(
            summary,
            others: others,
            timezone: ref.read(authControllerProvider).user?.timezone ?? '',
          );
    } catch (error) {
      debugPrint('Home screen widget sync skipped: $error');
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final homeProvider = AsyncNotifierProvider<HomeController, HomeSummary>(HomeController.new);
