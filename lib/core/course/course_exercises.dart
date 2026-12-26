import 'package:meta/meta.dart';

/// One exercise of a lesson, with its correction kept apart so that the
/// screen can hide it.
@immutable
class CourseExercise {
  const new({
    required this.lesson,
    required this.number,
    required this.title,
    required this.statement,
    required this.solution,
  });

  final int lesson;

  /// Rank inside the lesson, from 1.
  final int number;
  final String title;

  /// Markdown.
  final String statement;

  /// Markdown.
  final String solution;

  /// "Exercice 2.1 : Calcul de base".
  String get heading => 'Exercice $lesson.$number : $title';
}

/// Reads `assets/course/exercices_N.md`: one `## ` heading per exercise,
/// then its statement, then `### Correction` and the solution. Total.
List<CourseExercise> parseExercises(int lesson, String markdown) {
  final blocks = markdown.split(RegExp('^## ', multiLine: true)).skip(1);
  return [
    for (final (index, block) in blocks.indexed)
      _parseExercise(lesson, index + 1, block),
  ];
}

CourseExercise _parseExercise(int lesson, int number, String block) {
  final titleEnd = block.indexOf('\n');
  final body = titleEnd < 0 ? '' : block.substring(titleEnd);
  final parts = body.split(RegExp(r'^### Correction\s*$', multiLine: true));
  return CourseExercise(
    lesson: lesson,
    number: number,
    title: (titleEnd < 0 ? block : block.substring(0, titleEnd)).trim(),
    statement: parts.first.trim(),
    solution: parts.skip(1).join().trim(),
  );
}
