import 'package:meta/meta.dart';
import 'package:trading_cafe_revision/core/content/study_card.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_generator.dart';

/// Anything the learner reviews: a card from a lesson file, or a kind of
/// calculation exercise (each review draws a fresh instance).
@immutable
sealed class StudyItem {
  const new();

  /// Key of the item's review state. Card ids and generator ids live in
  /// separate namespaces so they can never collide.
  String get id;

  int get lesson;
}

final class CardItem extends StudyItem {
  const new(this.card);

  final StudyCard card;

  @override
  String get id => 'card:${card.id}';

  @override
  int get lesson => card.lesson;
}

final class ExerciseItem extends StudyItem {
  const new(this.generator);

  final ExerciseGenerator generator;

  @override
  String get id => 'exercise:${generator.id}';

  @override
  int get lesson => generator.lesson;
}
