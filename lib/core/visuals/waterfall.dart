import 'package:meta/meta.dart';

/// One step of a waterfall: a change, or a subtotal drawn from zero.
@immutable
class WaterfallStep {
  const new(this.label, this.value, {this.isTotal = false});

  final String label;

  /// A change for an ordinary step; the level itself for a total.
  final int value;
  final bool isTotal;
}

/// A bar ready to draw: from [start] to [end] on the value axis.
@immutable
class WaterfallBar {
  const new({
    required this.label,
    required this.start,
    required this.end,
    required this.isTotal,
  });

  final String label;
  final int start;
  final int end;
  final bool isTotal;

  int get change => end - start;
}

/// Turns steps into floating bars: each change starts where the previous
/// bar ended; a total is drawn from zero and resets the running level.
/// Pure and total.
List<WaterfallBar> waterfallBars(List<WaterfallStep> steps) {
  var level = 0;
  final bars = <WaterfallBar>[];
  for (final step in steps) {
    final start = step.isTotal ? 0 : level;
    level = step.isTotal ? step.value : level + step.value;
    bars.add(
      WaterfallBar(
        label: step.label,
        start: start,
        end: level,
        isTotal: step.isTotal,
      ),
    );
  }
  return bars;
}

/// Lesson 2: from the basis bought in Kampala to the basis sold in Hamburg.
const basisStaircase = [
  WaterfallStep('Base achetée, Kampala', -150, isTotal: true),
  WaterfallStep('Logistique et financement', 120),
  WaterfallStep('Marge du négociant', 80),
  WaterfallStep('Base vendue, Hambourg', 50, isTotal: true),
];
