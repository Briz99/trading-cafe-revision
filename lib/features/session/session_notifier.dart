import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/core/content/study_card.dart';
import 'package:trading_cafe_revision/core/exercises/answer_checker.dart';
import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/exercises/number_input.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';
import 'package:trading_cafe_revision/core/session/practice_planner.dart';
import 'package:trading_cafe_revision/core/session/session_planner.dart';
import 'package:trading_cafe_revision/core/session/study_item.dart';
import 'package:trading_cafe_revision/core/srs/review_schedule.dart';
import 'package:trading_cafe_revision/features/session/session_state.dart';

/// One session per request: the daily session or a free practice.
final AsyncNotifierProviderFamily<SessionNotifier, SessionState, SessionRequest>
sessionProvider = AsyncNotifierProvider.autoDispose
    .family<SessionNotifier, SessionState, SessionRequest>(SessionNotifier.new);

/// Drives one review session. Every answer is recorded through
/// [ProgressNotifier.record] before the screen moves on; a failed item comes
/// back once at the end of the session.
class SessionNotifier extends AsyncNotifier<SessionState> {
  new(this.request);

  final SessionRequest request;

  late RandomSource _random;
  final Set<String> _requeued = {};

  @override
  Future<SessionState> build() async {
    final items = await ref.watch(studyItemsProvider.future);
    // Read, not watch: recording progress must not restart the session.
    final snapshot = await ref.read(progressProvider.future);
    final now = ref.read(clockProvider).now();
    _random = RandomSource(now.microsecondsSinceEpoch);
    final plan = switch (request) {
      DailySessionRequest() => planSession(
        items: items,
        states: snapshot.states,
        now: now,
      ),
      PracticeSessionRequest(:final lessons, :final kinds, :final size) =>
        planPractice(
          items: items,
          lessons: lessons,
          kinds: kinds,
          size: size,
          random: _random,
        ),
    };
    return SessionState(queue: [for (final item in plan) _entryFor(item)]);
  }

  void revealFlashcard() {
    final session = state.value;
    if (session == null || session.isFinished) return;
    if (session.current is! FlashcardEntry) return;
    state = AsyncData(session.copyWith(stage: const FlashcardRevealed()));
  }

  Future<void> gradeFlashcard(ReviewGrade grade) async {
    final session = state.value;
    if (session == null || session.stage is! FlashcardRevealed) return;
    await _record(session.current, grade);
    if (!ref.mounted) return;
    final failed = grade == ReviewGrade.again;
    _advance(_counted(session, isCorrect: !failed), failed: failed);
  }

  Future<void> answerQuiz(int chosenIndex) async {
    final session = state.value;
    if (session == null || session.stage is! Answering) return;
    final entry = session.current;
    if (entry is! QuizEntry) return;
    final isCorrect = chosenIndex == entry.card.correctIndex;
    await _record(entry, isCorrect ? ReviewGrade.good : ReviewGrade.again);
    if (!ref.mounted) return;
    state = AsyncData(
      _counted(session, isCorrect: isCorrect).copyWith(
        stage: QuizAnswered(chosenIndex: chosenIndex, isCorrect: isCorrect),
      ),
    );
  }

  Future<void> checkExercise(List<FieldInput> inputs) async {
    final session = state.value;
    if (session == null || session.stage is! Answering) return;
    final entry = session.current;
    if (entry is! ExerciseEntry) return;
    final fields = entry.exercise.fields;
    final verdicts = [
      for (final (i, field) in fields.indexed)
        _verdict(field, i < inputs.length ? inputs[i] : null),
    ];
    final checked = ExerciseChecked(verdicts: verdicts);
    final mistakes = [
      for (final verdict in verdicts)
        if (verdict case WrongAnswer(:final MistakeCode diagnosis)) diagnosis,
    ];
    await _record(
      entry,
      checked.isCorrect ? ReviewGrade.good : ReviewGrade.again,
      mistakes: mistakes,
    );
    if (!ref.mounted) return;
    state = AsyncData(
      _counted(session, isCorrect: checked.isCorrect).copyWith(stage: checked),
    );
  }

  /// Leaves a checked quiz or exercise for the next entry.
  void next() {
    final session = state.value;
    if (session == null) return;
    final failed = switch (session.stage) {
      QuizAnswered(:final isCorrect) => !isCorrect,
      final ExerciseChecked checked => !checked.isCorrect,
      _ => null,
    };
    if (failed == null) return;
    _advance(session, failed: failed);
  }

  void _advance(SessionState session, {required bool failed}) {
    final item = session.current.item;
    final retry = failed && _requeued.add(item.id);
    state = AsyncData(
      session.copyWith(
        queue: retry ? [...session.queue, _entryFor(item)] : null,
        position: session.position + 1,
        stage: const Answering(),
      ),
    );
  }

  SessionState _counted(SessionState session, {required bool isCorrect}) =>
      session.copyWith(
        answered: session.answered + 1,
        correct: session.correct + (isCorrect ? 1 : 0),
      );

  Future<void> _record(
    SessionEntry entry,
    ReviewGrade grade, {
    List<MistakeCode> mistakes = const [],
  }) {
    final progress = ref.read(progressProvider.notifier);
    return switch (request) {
      DailySessionRequest() => progress.record(
        itemId: entry.item.id,
        grade: grade,
        mistakesMade: mistakes,
      ),
      PracticeSessionRequest() => progress.recordPractice(
        itemId: entry.item.id,
        wasCorrect: grade != ReviewGrade.again,
        mistakesMade: mistakes,
      ),
    };
  }

  SessionEntry _entryFor(StudyItem item) => switch (item) {
    CardItem(:final Flashcard card) => FlashcardEntry(item, card),
    CardItem(:final QuizCard card) => QuizEntry(
      item,
      card,
      _shuffledIndexes(card.options.length),
    ),
    ExerciseItem(:final generator) => ExerciseEntry(
      item,
      generator.generate(_random),
    ),
  };

  List<int> _shuffledIndexes(int count) {
    final order = [for (var i = 0; i < count; i++) i];
    for (var i = count - 1; i > 0; i--) {
      final j = _random.intStep(0, i);
      final swap = order[i];
      order[i] = order[j];
      order[j] = swap;
    }
    return order;
  }
}

AnswerVerdict _verdict(AnswerField field, FieldInput? input) =>
    switch ((field, input)) {
      (final NumericAnswer numeric, NumericInput(:final text)) =>
        switch (parseUserNumber(text)) {
          final double value => checkNumeric(numeric, value),
          null => const WrongAnswer(),
        },
      (final ChoiceAnswer choice, ChoiceInput(:final int index)) => checkChoice(
        choice,
        index,
      ),
      _ => const WrongAnswer(),
    };
