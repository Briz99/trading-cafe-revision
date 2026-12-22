import 'package:trading_cafe_revision/core/session/study_item.dart';
import 'package:trading_cafe_revision/core/srs/review_schedule.dart';

/// Default size of a session: about five minutes on a phone.
const defaultSessionSize = 12;

/// How many never-seen items a session may introduce.
const defaultNewItemsPerSession = 4;

/// Items for the next session: due items first (most overdue first), then a
/// few new ones in lesson order. Pure and total.
List<StudyItem> planSession({
  required List<StudyItem> items,
  required Map<String, ReviewState> states,
  required DateTime now,
  int maxItems = defaultSessionSize,
  int maxNewItems = defaultNewItemsPerSession,
}) {
  final due = dueItems(items: items, states: states, now: now);
  final fresh = newItems(items: items, states: states);
  final planned = due.take(maxItems).toList();
  final room = maxItems - planned.length;
  planned.addAll(fresh.take(room < maxNewItems ? room : maxNewItems));
  return planned;
}

/// Seen items whose review is due, most overdue first.
List<StudyItem> dueItems({
  required List<StudyItem> items,
  required Map<String, ReviewState> states,
  required DateTime now,
}) {
  return [
    for (final item in items)
      if (states[item.id]?.isDue(now) ?? false) item,
  ]..sort((a, b) => states[a.id]!.dueAt.compareTo(states[b.id]!.dueAt));
}

/// Never-seen items, earliest lessons first, order of the content kept.
List<StudyItem> newItems({
  required List<StudyItem> items,
  required Map<String, ReviewState> states,
}) {
  final fresh = [
    for (final item in items)
      if (!states.containsKey(item.id)) item,
  ];
  // List.sort is not stable: sort on (lesson, original position).
  final position = {for (final (i, item) in fresh.indexed) item.id: i};
  fresh.sort((a, b) {
    final byLesson = a.lesson.compareTo(b.lesson);
    return byLesson != 0
        ? byLesson
        : position[a.id]!.compareTo(position[b.id]!);
  });
  return fresh;
}
