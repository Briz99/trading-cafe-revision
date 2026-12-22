import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/srs/review_schedule.dart';

void main() {
  final now = DateTime.utc(2027, 1, 15, 8);

  test('a new item is due immediately', () {
    final state = ReviewState.initial(now);
    expect(state.isDue(now), isTrue);
    expect(state.easeFactor, ReviewState.initialEaseFactor);
  });

  test('successes space reviews out: 1 day, 6 days, then times ease', () {
    var state = ReviewState.initial(now);
    state = review(state, ReviewGrade.good, now);
    expect(state.intervalDays, 1);
    state = review(state, ReviewGrade.good, now);
    expect(state.intervalDays, 6);
    state = review(state, ReviewGrade.good, now);
    expect(state.intervalDays, (6 * state.easeFactor).round());
    expect(state.dueAt, now.add(Duration(days: state.intervalDays)));
  });

  test('a failure resets the streak and returns within the session', () {
    var state = ReviewState.initial(now);
    state = review(state, ReviewGrade.good, now);
    state = review(state, ReviewGrade.good, now);
    state = review(state, ReviewGrade.again, now);
    expect(state.repetitions, 0);
    expect(state.dueAt, now.add(ReviewState.relearnDelay));
  });

  test('the ease factor never drops below the SM-2 floor', () {
    var state = ReviewState.initial(now);
    for (var i = 0; i < 20; i++) {
      state = review(state, ReviewGrade.again, now);
    }
    expect(state.easeFactor, ReviewState.minimumEaseFactor);
  });

  test('easy answers grow the ease factor', () {
    final state = review(ReviewState.initial(now), ReviewGrade.easy, now);
    expect(state.easeFactor, greaterThan(ReviewState.initialEaseFactor));
  });
}
