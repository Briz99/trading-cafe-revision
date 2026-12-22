import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/features/session/session_notifier.dart';
import 'package:trading_cafe_revision/features/session/session_state.dart';
import 'package:trading_cafe_revision/features/session/widgets/exercise_panel.dart';
import 'package:trading_cafe_revision/features/session/widgets/flashcard_panel.dart';
import 'package:trading_cafe_revision/features/session/widgets/quiz_panel.dart';
import 'package:trading_cafe_revision/features/session/widgets/session_summary_view.dart';
import 'package:trading_cafe_revision/features/shared/async_views.dart';

class SessionScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Séance')),
    body: SafeArea(
      child: switch (ref.watch(sessionProvider)) {
        AsyncData(:final value) => _SessionBody(session: value),
        AsyncError() => RetryView(
          onRetry: () => ref.invalidate(sessionProvider),
        ),
        _ => const LoadingView(),
      },
    ),
  );
}

class _SessionBody extends StatelessWidget {
  const new({required this.session});

  final SessionState session;

  @override
  Widget build(BuildContext context) {
    if (session.isFinished) return SessionSummaryView(session: session);
    return Column(
      children: [
        LinearProgressIndicator(
          value: session.completion,
          semanticsLabel: 'Avancement de la séance',
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(20),
            child: _EntryView(
              // A new key per position resets typed answers between entries.
              key: ValueKey(session.position),
              entry: session.current,
              stage: session.stage,
            ),
          ),
        ),
      ],
    );
  }
}

class _EntryView extends ConsumerWidget {
  const new({required this.entry, required this.stage, super.key});

  final SessionEntry entry;
  final EntryStage stage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(sessionProvider.notifier);
    return switch (entry) {
      FlashcardEntry(:final card) => FlashcardPanel(
        card: card,
        revealed: stage is FlashcardRevealed,
        onReveal: notifier.revealFlashcard,
        onGrade: notifier.gradeFlashcard,
      ),
      final QuizEntry quiz => QuizPanel(
        entry: quiz,
        stage: stage,
        onAnswer: notifier.answerQuiz,
        onNext: notifier.next,
      ),
      ExerciseEntry(:final exercise) => ExercisePanel(
        exercise: exercise,
        stage: stage,
        onCheck: notifier.checkExercise,
        onNext: notifier.next,
      ),
    };
  }
}
