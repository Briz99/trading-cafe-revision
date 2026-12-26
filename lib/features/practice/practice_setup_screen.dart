import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/core/content/lessons.dart';
import 'package:trading_cafe_revision/core/session/practice_planner.dart';
import 'package:trading_cafe_revision/features/session/session_screen.dart';
import 'package:trading_cafe_revision/features/session/session_state.dart';
import 'package:trading_cafe_revision/features/shared/async_views.dart';

/// Lessons available in the content, in order.
final availableLessonsProvider = FutureProvider<List<int>>((ref) async {
  final items = await ref.watch(studyItemsProvider.future);
  return {for (final item in items) item.lesson}.toList()..sort();
});

class PracticeSetupScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Entraînement libre')),
    body: switch (ref.watch(availableLessonsProvider)) {
      AsyncData(:final value) => _PracticeForm(lessons: value),
      AsyncError() => RetryView(
        onRetry: () => ref.invalidate(availableLessonsProvider),
      ),
      _ => const LoadingView(),
    },
  );
}

/// The filters are a short-lived form: kept in widget state until "start".
class _PracticeForm extends StatefulWidget {
  const new({required this.lessons});

  final List<int> lessons;

  @override
  State<_PracticeForm> createState() => _PracticeFormState();
}

class _PracticeFormState extends State<_PracticeForm> {
  static const _sizes = [10, 20, 30];

  late final Set<int> _lessons = {...widget.lessons};
  final Set<ItemKind> _kinds = {...ItemKind.values};
  int _size = 10;

  bool get _canStart => _lessons.isNotEmpty && _kinds.isNotEmpty;

  void _toggle<T>(Set<T> set, T value) => setState(() {
    if (!set.remove(value)) set.add(value);
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsetsDirectional.all(24),
      children: [
        const Text(
          'Révise ce que tu veux, hors répétition espacée. Les réponses '
          'comptent pour l’objectif du jour et les statistiques, sans changer '
          'le calendrier de révision.',
        ),
        const SizedBox(height: 20),
        Text('Leçons', style: text.titleSmall),
        const SizedBox(height: 8),
        for (final lesson in widget.lessons)
          CheckboxListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            value: _lessons.contains(lesson),
            onChanged: (_) => _toggle(_lessons, lesson),
            title: Text('Leçon $lesson · ${lessonTitle(lesson)}'),
          ),
        const SizedBox(height: 12),
        Text('Types', style: text.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final kind in ItemKind.values)
              FilterChip(
                label: Text(kind.label),
                selected: _kinds.contains(kind),
                onSelected: (_) => _toggle(_kinds, kind),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Nombre de questions', style: text.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          segments: [
            for (final size in _sizes)
              ButtonSegment(value: size, label: Text('$size')),
          ],
          selected: {_size},
          onSelectionChanged: (selection) =>
              setState(() => _size = selection.first),
        ),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: _canStart
              ? () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SessionScreen(
                      request: PracticeSessionRequest(
                        lessons: {..._lessons},
                        kinds: {..._kinds},
                        size: _size,
                      ),
                    ),
                  ),
                )
              : null,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Commencer'),
        ),
      ],
    );
  }
}
