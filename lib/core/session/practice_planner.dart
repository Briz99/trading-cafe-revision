import 'package:trading_cafe_revision/core/content/study_card.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';
import 'package:trading_cafe_revision/core/session/study_item.dart';

/// The three kinds of study item, for practice filters.
enum ItemKind {
  flashcard('Fiches'),
  quiz('Quiz'),
  exercise('Calculs');

  new(this.label);

  final String label;
}

ItemKind kindOf(StudyItem item) => switch (item) {
  CardItem(card: Flashcard()) => ItemKind.flashcard,
  CardItem(card: QuizCard()) => ItemKind.quiz,
  ExerciseItem() => ItemKind.exercise,
};

/// Items for a free practice session, outside spaced repetition: the chosen
/// lessons and kinds, shuffled. Calculation exercises draw a fresh instance
/// each time, so they may repeat to reach [size]. Pure and total.
List<StudyItem> planPractice({
  required List<StudyItem> items,
  required Set<int> lessons,
  required Set<ItemKind> kinds,
  required int size,
  required RandomSource random,
}) {
  final pool = [
    for (final item in items)
      if (lessons.contains(item.lesson) && kinds.contains(kindOf(item))) item,
  ];
  final shuffled = _shuffled(pool, random);
  final plan = shuffled.take(size).toList();
  final exercises = pool.whereType<ExerciseItem>().toList();
  while (plan.length < size && exercises.isNotEmpty) {
    plan.add(random.pick(exercises));
  }
  return plan;
}

List<T> _shuffled<T>(List<T> items, RandomSource random) {
  final result = [...items];
  for (var i = result.length - 1; i > 0; i--) {
    final j = random.intStep(0, i);
    final swap = result[i];
    result[i] = result[j];
    result[j] = swap;
  }
  return result;
}
