import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/content/lessons.dart';
import 'package:trading_cafe_revision/core/content/study_card.dart';
import 'package:trading_cafe_revision/core/srs/review_schedule.dart';
import 'package:trading_cafe_revision/features/session/widgets/panel_parts.dart';

class FlashcardPanel extends StatelessWidget {
  const new({
    required this.card,
    required this.revealed,
    required this.onReveal,
    required this.onGrade,
    super.key,
  });

  final Flashcard card;
  final bool revealed;
  final VoidCallback onReveal;
  final Future<void> Function(ReviewGrade grade) onGrade;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PanelHeader(kind: 'Fiche', lesson: lessonTitle(card.lesson)),
      Text(card.front, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 24),
      if (revealed) ...[
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Text(
              card.back,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Comment ça s’est passé ?',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        _GradeButtons(onGrade: onGrade),
      ] else
        FilledButton(onPressed: onReveal, child: const Text('Voir la réponse')),
    ],
  );
}

class _GradeButtons extends StatelessWidget {
  const new({required this.onGrade});

  final Future<void> Function(ReviewGrade grade) onGrade;

  static const Map<ReviewGrade, String> _labels = {
    ReviewGrade.again: 'À revoir',
    ReviewGrade.hard: 'Difficile',
    ReviewGrade.good: 'Bien',
    ReviewGrade.easy: 'Facile',
  };

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final MapEntry(key: grade, value: label) in _labels.entries)
        OutlinedButton(
          onPressed: () async => await onGrade(grade),
          child: Text(label),
        ),
    ],
  );
}
