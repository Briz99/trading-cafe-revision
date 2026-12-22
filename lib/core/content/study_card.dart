import 'package:meta/meta.dart';

/// A memorisation item from a lesson file: a flashcard or a quiz question.
@immutable
sealed class StudyCard {
  const new({required this.id, required this.lesson});

  /// Stable id, used to store the review state. Never reuse or rename one.
  final String id;

  final int lesson;
}

/// Question on the front, answer on the back.
final class Flashcard extends StudyCard {
  const new({
    required super.id,
    required super.lesson,
    required this.front,
    required this.back,
  });

  final String front;
  final String back;
}

/// Multiple-choice question with one right answer.
final class QuizCard extends StudyCard {
  const new({
    required super.id,
    required super.lesson,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;

  /// Why the right answer is right, shown after answering.
  final String explanation;
}

/// Parses one lesson file (see `assets/content/`).
///
/// Lesson files ship with the app and are validated by the test suite, so a
/// malformed file is a programming error: this throws a [FormatException].
List<StudyCard> parseLessonFile(Map<String, Object?> json) {
  final lesson = _read<int>(json, 'lesson');
  final cards = _read<List<Object?>>(json, 'cards');
  return [for (final raw in cards) _parseCard(_asMap(raw), lesson)];
}

StudyCard _parseCard(Map<String, Object?> json, int lesson) {
  final id = _read<String>(json, 'id');
  final type = _read<String>(json, 'type');
  return switch (type) {
    'flashcard' => Flashcard(
      id: id,
      lesson: lesson,
      front: _read<String>(json, 'front'),
      back: _read<String>(json, 'back'),
    ),
    'quiz' => _parseQuiz(json, id, lesson),
    _ => throw FormatException('Type de carte inconnu : $type', id),
  };
}

QuizCard _parseQuiz(Map<String, Object?> json, String id, int lesson) {
  final options = _read<List<Object?>>(json, 'options').cast<String>();
  final correctIndex = _read<int>(json, 'correctIndex');
  if (correctIndex < 0 || correctIndex >= options.length) {
    throw FormatException('correctIndex hors limites', id);
  }
  return QuizCard(
    id: id,
    lesson: lesson,
    question: _read<String>(json, 'question'),
    options: List.unmodifiable(options),
    correctIndex: correctIndex,
    explanation: _read<String>(json, 'explanation'),
  );
}

T _read<T>(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is T) return value;
  throw FormatException('Champ "$key" absent ou mal typé', json);
}

Map<String, Object?> _asMap(Object? raw) {
  if (raw is Map<String, Object?>) return raw;
  throw FormatException('Carte mal formée', raw);
}
