import 'dart:math';

/// Draws realistic market values. Wraps a seeded [Random] so a given seed
/// always produces the same exercise (useful in tests and for replays).
class RandomSource {
  new(int seed) : _random = Random(seed);

  final Random _random;

  /// A value in [min]..[max] (both included) on a grid of [step].
  int intStep(int min, int max, {int step = 1}) {
    final count = (max - min) ~/ step + 1;
    return min + _random.nextInt(count) * step;
  }

  /// A non-zero value in -[max]..[max] on a grid of [step].
  int signedNonZero(int max, {int step = 1}) {
    final magnitude = intStep(step, max, step: step);
    return nextBool() ? magnitude : -magnitude;
  }

  bool nextBool() => _random.nextBool();

  T pick<T>(List<T> items) => items[_random.nextInt(items.length)];
}
