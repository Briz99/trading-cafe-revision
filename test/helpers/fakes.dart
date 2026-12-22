import 'package:trading_cafe_revision/core/clock.dart';
import 'package:trading_cafe_revision/core/content/study_card.dart';
import 'package:trading_cafe_revision/core/exercises/generators/futures_result_generator.dart';
import 'package:trading_cafe_revision/core/session/study_item.dart';

class FixedClock implements Clock {
  new(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

const sampleFlashcard = Flashcard(
  id: 'f1',
  lesson: 1,
  front: 'Taille d’un lot de robusta ?',
  back: '10 tonnes.',
);

const sampleQuiz = QuizCard(
  id: 'q1',
  lesson: 1,
  question: 'Un short gagne quand le prix…',
  options: ['baisse', 'monte'],
  correctIndex: 0,
  explanation: 'Un short gagne quand le prix baisse.',
);

const sampleItems = <StudyItem>[
  CardItem(sampleFlashcard),
  CardItem(sampleQuiz),
  ExerciseItem(FuturesResultGenerator()),
];
