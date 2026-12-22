// Prints one generated exercise per generator, to eyeball the wording.
// Usage: dart run tool/preview_exercises.dart [seed]
// ignore_for_file: avoid_print
import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_catalog.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';

void main(List<String> args) {
  final seed = args.isEmpty ? 7 : int.parse(args.first);
  for (final generator in exerciseCatalog) {
    final exercise = generator.generate(RandomSource(seed));
    print('== L${exercise.lesson} ${exercise.title}');
    print(exercise.statement);
    for (final field in exercise.fields) {
      final answer = switch (field) {
        NumericAnswer() =>
          '${formatNumber(field.expected, decimals: 2)} ${field.unit}',
        ChoiceAnswer() => field.options[field.correctIndex],
      };
      print('  - ${field.label} : $answer');
    }
    for (final line in exercise.solution) {
      print('  > $line');
    }
    print('');
  }
}
