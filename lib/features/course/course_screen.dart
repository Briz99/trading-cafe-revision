import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/core/course/course_index.dart';
import 'package:trading_cafe_revision/features/course/exercises_screen.dart';
import 'package:trading_cafe_revision/features/course/markdown_view.dart';
import 'package:trading_cafe_revision/features/shared/async_views.dart';

enum _CoursePart { lessons, exercises }

/// The course to read: lessons, or their exercises, or search results while
/// typing.
class CourseScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends ConsumerState<CourseScreen> {
  final _search = TextEditingController();
  String _query = '';
  _CoursePart _part = _CoursePart.lessons;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => switch (ref.watch(courseProvider)) {
    AsyncData(:final value) => ListView(
      padding: const EdgeInsetsDirectional.all(24),
      children: [
        Text('Cours', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        TextField(
          controller: _search,
          onChanged: (text) => setState(() => _query = text),
          decoration: InputDecoration(
            hintText: 'Rechercher : base, contango, EFP…',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Effacer',
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() {
                      _search.clear();
                      _query = '';
                    }),
                  ),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        if (_query.trim().isEmpty) ...[
          SegmentedButton<_CoursePart>(
            segments: const [
              ButtonSegment(value: _CoursePart.lessons, label: Text('Leçons')),
              ButtonSegment(
                value: _CoursePart.exercises,
                label: Text('Exercices'),
              ),
            ],
            selected: {_part},
            onSelectionChanged: (part) => setState(() => _part = part.first),
          ),
          const SizedBox(height: 12),
          for (final lesson in value)
            switch (_part) {
              _CoursePart.lessons => _LessonTile(lesson: lesson),
              _CoursePart.exercises => _ExercisesTile(lesson: lesson),
            },
        ] else
          _SearchResults(lessons: value, hits: searchCourse(value, _query)),
      ],
    ),
    AsyncError() => RetryView(onRetry: () => ref.invalidate(courseProvider)),
    _ => const LoadingView(),
  };
}

class _LessonTile extends StatelessWidget {
  const new({required this.lesson});

  final CourseLesson lesson;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: CircleAvatar(child: Text('${lesson.number}')),
      title: Text(lesson.topic),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => openLesson(context, lesson),
    ),
  );
}

class _ExercisesTile extends StatelessWidget {
  const new({required this.lesson});

  final CourseLesson lesson;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: CircleAvatar(child: Text('${lesson.number}')),
      title: Text(lesson.topic),
      subtitle: Text(lesson.exercises.map((e) => e.title).join(' · ')),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => openExercises(context, lesson),
    ),
  );
}

class _SearchResults extends StatelessWidget {
  const new({required this.lessons, required this.hits});

  final List<CourseLesson> lessons;
  final List<SearchHit> hits;

  void _openHit(BuildContext context, SearchHit hit) {
    final lesson = lessons.firstWhere((l) => l.number == hit.section.lesson);
    if (hit.section.isExercise) {
      openExercises(context, lesson);
    } else {
      openLesson(context, lesson);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (hits.isEmpty) {
      return const Padding(
        padding: EdgeInsetsDirectional.only(top: 8),
        child: Text('Aucun passage trouvé.'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${hits.length} passage${hits.length > 1 ? 's' : ''}'),
        const SizedBox(height: 8),
        for (final hit in hits)
          Card(
            child: ListTile(
              title: Text(
                hit.section.isExercise
                    ? hit.section.heading
                    : 'Leçon ${hit.section.lesson} · ${hit.section.heading}',
              ),
              subtitle: Text(hit.snippet),
              onTap: () => _openHit(context, hit),
            ),
          ),
      ],
    );
  }
}

void openLesson(BuildContext context, CourseLesson lesson) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => LessonScreen(lesson: lesson)));

class LessonScreen extends StatelessWidget {
  const new({required this.lesson, super.key});

  final CourseLesson lesson;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Leçon ${lesson.number}')),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MarkdownView(markdown: lesson.markdown),
            if (lesson.exercises.isNotEmpty) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => openExercises(context, lesson),
                icon: const Icon(Icons.edit_note),
                label: Text('Exercices de la leçon ${lesson.number}'),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
