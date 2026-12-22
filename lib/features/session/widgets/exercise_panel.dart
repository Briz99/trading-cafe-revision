import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/content/lessons.dart';
import 'package:trading_cafe_revision/core/exercises/answer_checker.dart';
import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/features/session/session_state.dart';
import 'package:trading_cafe_revision/features/session/widgets/panel_parts.dart';

/// A calculation exercise: one input per field, then per-field feedback,
/// the diagnosis of recognised mistakes and the full solution.
class ExercisePanel extends StatefulWidget {
  const new({
    required this.exercise,
    required this.stage,
    required this.onCheck,
    required this.onNext,
    super.key,
  });

  final Exercise exercise;
  final EntryStage stage;
  final Future<void> Function(List<FieldInput> inputs) onCheck;
  final VoidCallback onNext;

  @override
  State<ExercisePanel> createState() => _ExercisePanelState();
}

class _ExercisePanelState extends State<ExercisePanel> {
  late final List<TextEditingController> _controllers = [
    for (final _ in widget.exercise.fields) TextEditingController(),
  ];
  late final List<int?> _choices = [
    for (final _ in widget.exercise.fields) null,
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  List<FieldInput> _inputs() => [
    for (final (i, field) in widget.exercise.fields.indexed)
      switch (field) {
        NumericAnswer() => NumericInput(_controllers[i].text),
        ChoiceAnswer() => ChoiceInput(_choices[i]),
      },
  ];

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final checked = widget.stage is ExerciseChecked
        ? widget.stage as ExerciseChecked
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PanelHeader(kind: 'Calcul', lesson: lessonTitle(exercise.lesson)),
        Text(exercise.title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(exercise.statement, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 20),
        for (final (i, field) in exercise.fields.indexed) ...[
          switch (field) {
            NumericAnswer() => _NumericField(
              field: field,
              controller: _controllers[i],
              enabled: checked == null,
            ),
            ChoiceAnswer() => _ChoiceField(
              field: field,
              selected: _choices[i],
              onSelected: checked == null
                  ? (index) => setState(() => _choices[i] = index)
                  : null,
            ),
          },
          if (checked != null)
            _FieldFeedback(field: field, verdict: checked.verdicts[i]),
          const SizedBox(height: 16),
        ],
        if (checked == null)
          FilledButton(
            onPressed: () async => await widget.onCheck(_inputs()),
            child: const Text('Vérifier'),
          )
        else ...[
          NoteCard(title: 'Corrigé', lines: exercise.solution),
          ContinueButton(onPressed: widget.onNext),
        ],
      ],
    );
  }
}

class _NumericField extends StatelessWidget {
  const new({
    required this.field,
    required this.controller,
    required this.enabled,
  });

  final NumericAnswer field;
  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    enabled: enabled,
    keyboardType: const TextInputType.numberWithOptions(
      signed: true,
      decimal: true,
    ),
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp(r'[0-9\s,.\-−]')),
    ],
    decoration: InputDecoration(
      labelText: field.label,
      suffixText: field.unit,
      border: const OutlineInputBorder(),
    ),
  );
}

class _ChoiceField extends StatelessWidget {
  const new({required this.field, required this.selected, this.onSelected});

  final ChoiceAnswer field;
  final int? selected;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(field.label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 6),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (index, option) in field.options.indexed)
            ChoiceChip(
              label: Text(option),
              selected: selected == index,
              onSelected: onSelected == null ? null : (_) => onSelected!(index),
            ),
        ],
      ),
    ],
  );
}

class _FieldFeedback extends StatelessWidget {
  const new({required this.field, required this.verdict});

  final AnswerField field;
  final AnswerVerdict verdict;

  @override
  Widget build(BuildContext context) {
    final expected = switch (field) {
      NumericAnswer(:final expected, :final unit) =>
        '${formatNumber(expected, decimals: _decimalsFor(expected))} $unit',
      ChoiceAnswer(:final options, :final correctIndex) =>
        options[correctIndex],
    };
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 8),
      child: switch (verdict) {
        CorrectAnswer() => const VerdictLine(isCorrect: true, text: 'Juste.'),
        WrongAnswer(:final diagnosis) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VerdictLine(isCorrect: false, text: 'Réponse attendue : $expected'),
            if (diagnosis != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 6, start: 32),
                child: Text(diagnosis.explanation),
              ),
          ],
        ),
      },
    );
  }

  static int _decimalsFor(double value) =>
      value == value.roundToDouble() ? 0 : 2;
}
