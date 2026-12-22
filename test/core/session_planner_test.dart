import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/content/study_card.dart';
import 'package:trading_cafe_revision/core/session/session_planner.dart';
import 'package:trading_cafe_revision/core/session/study_item.dart';
import 'package:trading_cafe_revision/core/srs/review_schedule.dart';

StudyItem card(String id, int lesson) =>
    CardItem(Flashcard(id: id, lesson: lesson, front: id, back: id));

void main() {
  final now = DateTime.utc(2027, 2);
  ReviewState dueIn(Duration offset) => ReviewState(
    repetitions: 1,
    easeFactor: 2.5,
    intervalDays: 1,
    dueAt: now.add(offset),
  );

  final items = [
    card('a', 2),
    card('b', 1),
    card('c', 1),
    card('d', 1),
    card('e', 2),
  ];

  test('due items come first, most overdue first', () {
    final plan = planSession(
      items: items,
      states: {
        'card:a': dueIn(const Duration(hours: -1)),
        'card:b': dueIn(const Duration(days: -3)),
        'card:c': dueIn(const Duration(days: 2)),
      },
      now: now,
      maxNewItems: 0,
    );
    expect(plan.map((i) => i.id), ['card:b', 'card:a']);
  });

  test('new items follow, earliest lesson first, capped', () {
    final plan = planSession(
      items: items,
      states: const {},
      now: now,
      maxNewItems: 3,
    );
    expect(plan.map((i) => i.id), ['card:b', 'card:c', 'card:d']);
  });

  test('the session never exceeds its size', () {
    final plan = planSession(
      items: items,
      states: {
        for (final item in items) item.id: dueIn(const Duration(minutes: -5)),
      },
      now: now,
      maxItems: 2,
    );
    expect(plan, hasLength(2));
  });

  test('nothing due and nothing new gives an empty session', () {
    final plan = planSession(
      items: items,
      states: {
        for (final item in items) item.id: dueIn(const Duration(days: 1)),
      },
      now: now,
    );
    expect(plan, isEmpty);
  });
}
