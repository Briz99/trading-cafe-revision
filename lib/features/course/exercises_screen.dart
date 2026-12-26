import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/course/course_exercises.dart';
import 'package:trading_cafe_revision/core/course/course_index.dart';
import 'package:trading_cafe_revision/features/course/markdown_view.dart';

void openExercises(BuildContext context, CourseLesson lesson) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ExercisesScreen(lesson: lesson)),
    );

/// The exercises of one lesson, each correction hidden until asked for.
class ExercisesScreen extends StatelessWidget {
  const new({required this.lesson, super.key});

  final CourseLesson lesson;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Exercices de la leçon ${lesson.number}')),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Cherche d’abord sur papier, puis affiche la correction.',
            ),
            const SizedBox(height: 8),
            for (final exercise in lesson.exercises)
              _ExerciseCard(exercise: exercise),
          ],
        ),
      ),
    ),
  );
}

class _ExerciseCard extends StatefulWidget {
  const new({required this.exercise});

  final CourseExercise exercise;

  @override
  State<_ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<_ExerciseCard> {
  bool _isSolutionShown = false;

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsetsDirectional.only(top: 12),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(exercise.heading, style: text.titleMedium),
            const SizedBox(height: 8),
            MarkdownView(markdown: exercise.statement),
            OutlinedButton.icon(
              onPressed: () =>
                  setState(() => _isSolutionShown = !_isSolutionShown),
              icon: Icon(
                _isSolutionShown ? Icons.visibility_off : Icons.visibility,
              ),
              label: Text(
                _isSolutionShown
                    ? 'Masquer la correction'
                    : 'Voir la correction',
              ),
            ),
            if (_isSolutionShown) ...[
              const Divider(height: 24),
              Text('Correction', style: text.titleSmall),
              const SizedBox(height: 8),
              MarkdownView(markdown: exercise.solution),
            ],
          ],
        ),
      ),
    );
  }
}
