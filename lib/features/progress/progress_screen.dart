import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/core/content/lessons.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/progress/lesson_progress.dart';
import 'package:trading_cafe_revision/features/shared/async_views.dart';

@immutable
class ProgressSummary {
  const new({required this.lessons, required this.mistakes});

  final List<LessonProgress> lessons;
  final List<MapEntry<MistakeCode, int>> mistakes;
}

final progressSummaryProvider = FutureProvider<ProgressSummary>((ref) async {
  final items = await ref.watch(studyItemsProvider.future);
  final snapshot = await ref.watch(progressProvider.future);
  return ProgressSummary(
    lessons: summariseByLesson(items, snapshot),
    mistakes: frequentMistakes(snapshot),
  );
});

class ProgressScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(progressSummaryProvider)) {
        AsyncData(:final value) => _ProgressView(summary: value),
        AsyncError() => RetryView(
          onRetry: () => ref.invalidate(progressSummaryProvider),
        ),
        _ => const LoadingView(),
      };
}

class _ProgressView extends StatelessWidget {
  const new({required this.summary});

  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsetsDirectional.all(24),
      children: [
        Text('Progression', style: text.headlineMedium),
        const SizedBox(height: 16),
        for (final lesson in summary.lessons) _LessonTile(progress: lesson),
        const SizedBox(height: 24),
        Text('Erreurs les plus fréquentes', style: text.titleMedium),
        const SizedBox(height: 8),
        if (summary.mistakes.isEmpty)
          const Text('Aucune erreur typique repérée pour l’instant.')
        else
          for (final MapEntry(key: code, value: count) in summary.mistakes)
            ListTile(
              contentPadding: EdgeInsetsDirectional.zero,
              leading: CircleAvatar(child: Text('$count')),
              title: Text(code.explanation),
            ),
      ],
    );
  }
}

class _LessonTile extends StatelessWidget {
  const new({required this.progress});

  final LessonProgress progress;

  @override
  Widget build(BuildContext context) {
    final rate = progress.successRate;
    final detail = rate == null
        ? 'Pas encore commencée'
        : '${(rate * 100).round()} % de bonnes réponses '
              '(${progress.attempts} réponses)';
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Leçon ${progress.lesson} · ${lessonTitle(progress.lesson)}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress.itemCount == 0
                ? 0
                : progress.seenCount / progress.itemCount,
            semanticsLabel: 'Éléments vus',
          ),
          const SizedBox(height: 4),
          Text('${progress.seenCount} / ${progress.itemCount} vus · $detail'),
        ],
      ),
    );
  }
}
