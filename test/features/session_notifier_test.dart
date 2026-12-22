import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/progress/progress_snapshot.dart';
import 'package:trading_cafe_revision/core/srs/review_schedule.dart';
import 'package:trading_cafe_revision/data/progress_store.dart';
import 'package:trading_cafe_revision/features/session/session_notifier.dart';
import 'package:trading_cafe_revision/features/session/session_state.dart';

import '../helpers/fakes.dart';

void main() {
  late InMemoryProgressStore store;
  late ProviderContainer container;

  setUp(() {
    store = InMemoryProgressStore();
    container = ProviderContainer.test(
      overrides: [
        progressStoreProvider.overrideWithValue(store),
        clockProvider.overrideWithValue(FixedClock(DateTime.utc(2027, 2))),
        studyItemsProvider.overrideWith((ref) async => sampleItems),
      ],
    );
  });

  Future<SessionState> session() => container.read(sessionProvider.future);
  SessionNotifier notifier() => container.read(sessionProvider.notifier);
  ProgressSnapshot saved() => ProgressSnapshot.fromJson(store.document!);

  test('a first session introduces new items in content order', () async {
    final state = await session();
    expect(state.queue.map((e) => e.item.id), [
      'card:f1',
      'card:q1',
      'exercise:futures_result',
    ]);
    expect(state.queue[1], isA<QuizEntry>());
  });

  test('grading a flashcard persists it and moves on', () async {
    await session();
    notifier().revealFlashcard();
    await notifier().gradeFlashcard(ReviewGrade.good);
    final state = await session();
    expect(state.position, 1);
    expect(state.correct, 1);
    expect(saved().states['card:f1']!.intervalDays, 1);
  });

  test('a wrong quiz answer is recorded and comes back once', () async {
    await session();
    notifier().revealFlashcard();
    await notifier().gradeFlashcard(ReviewGrade.good);
    await notifier().answerQuiz(1);
    expect((await session()).stage, isA<QuizAnswered>());
    expect(saved().states['card:q1']!.repetitions, 0);
    notifier().next();
    final state = await session();
    expect(state.queue, hasLength(4));
    expect(state.queue.last.item.id, 'card:q1');
  });

  test('typing the expected values passes the exercise', () async {
    await session();
    notifier().revealFlashcard();
    await notifier().gradeFlashcard(ReviewGrade.good);
    await notifier().answerQuiz(0);
    notifier().next();
    final entry = (await session()).current as ExerciseEntry;
    await notifier().checkExercise([
      for (final field in entry.exercise.fields)
        NumericInput(formatNumber((field as NumericAnswer).expected)),
    ]);
    final checked = (await session()).stage as ExerciseChecked;
    expect(checked.isCorrect, isTrue);
    notifier().next();
    expect((await session()).isFinished, isTrue);
    expect(saved().stats['exercise:futures_result']!.correct, 1);
  });
}
