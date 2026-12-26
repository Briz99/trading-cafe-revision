import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/core/calendar.dart';
import 'package:trading_cafe_revision/core/session/session_planner.dart';

@immutable
class HomeSummary {
  const new({
    required this.dueCount,
    required this.newCount,
    required this.seenCount,
    required this.totalCount,
    required this.nextSessionSize,
    required this.answersToday,
    required this.dailyGoal,
    required this.countdownDays,
  });

  /// Seen items whose review is due now.
  final int dueCount;

  /// Items never reviewed yet.
  final int newCount;

  final int seenCount;
  final int totalCount;

  /// Items the next session would contain (0: nothing to do now).
  final int nextSessionSize;

  final int answersToday;
  final int dailyGoal;

  /// Days left before the countdown date, or null when it is hidden or
  /// already past.
  final int? countdownDays;
}

/// What the home screen shows; recomputed whenever progress changes.
final homeSummaryProvider = FutureProvider<HomeSummary>((ref) async {
  final items = await ref.watch(studyItemsProvider.future);
  final snapshot = await ref.watch(progressProvider.future);
  final settings = await ref.watch(settingsProvider.future);
  final now = ref.read(clockProvider).now();
  final states = snapshot.states;
  final daysLeft = daysUntil(now, settings.countdownDate);
  return HomeSummary(
    dueCount: dueItems(items: items, states: states, now: now).length,
    newCount: newItems(items: items, states: states).length,
    seenCount: items.where((item) => states.containsKey(item.id)).length,
    totalCount: items.length,
    nextSessionSize: planSession(items: items, states: states, now: now).length,
    answersToday: snapshot.answersOn(now),
    dailyGoal: settings.dailyGoal,
    countdownDays: settings.countdownEnabled && daysLeft >= 0 ? daysLeft : null,
  );
});
