import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/content/lessons.dart';
import 'package:trading_cafe_revision/features/session/session_state.dart';
import 'package:trading_cafe_revision/features/session/widgets/panel_parts.dart';

class QuizPanel extends StatelessWidget {
  const new({
    required this.entry,
    required this.stage,
    required this.onAnswer,
    required this.onNext,
    super.key,
  });

  final QuizEntry entry;
  final EntryStage stage;

  /// Called with the index of the option in the card.
  final Future<void> Function(int chosenIndex) onAnswer;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final card = entry.card;
    final answered = stage is QuizAnswered ? stage as QuizAnswered : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PanelHeader(kind: 'Quiz', lesson: lessonTitle(card.lesson)),
        Text(card.question, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 20),
        for (final index in entry.order)
          _OptionButton(
            text: card.options[index],
            state: _optionState(index, answered),
            onPressed: answered == null
                ? () async => await onAnswer(index)
                : null,
          ),
        if (answered != null) ...[
          const SizedBox(height: 16),
          VerdictLine(
            isCorrect: answered.isCorrect,
            text: answered.isCorrect ? 'Juste.' : 'Pas tout à fait.',
          ),
          const SizedBox(height: 12),
          NoteCard(title: 'Explication', lines: [card.explanation]),
          ContinueButton(onPressed: onNext),
        ],
      ],
    );
  }

  _OptionState _optionState(int index, QuizAnswered? answered) {
    if (answered == null) return _OptionState.open;
    if (index == entry.card.correctIndex) return _OptionState.right;
    if (index == answered.chosenIndex) return _OptionState.wrongChoice;
    return _OptionState.other;
  }
}

enum _OptionState { open, right, wrongChoice, other }

class _OptionButton extends StatelessWidget {
  const new({required this.text, required this.state, this.onPressed});

  final String text;
  final _OptionState state;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, color) = switch (state) {
      _OptionState.right => (Icons.check_circle, colors.primary),
      _OptionState.wrongChoice => (Icons.cancel, colors.error),
      _ => (null, null),
    };
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon == null ? null : Icon(icon, color: color),
        label: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(text),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          side: color == null ? null : BorderSide(color: color, width: 2),
        ),
      ),
    );
  }
}
