import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_cafe_revision/core/simulators/hedge_simulation.dart';
import 'package:trading_cafe_revision/core/simulators/margin_simulation.dart';
import 'package:trading_cafe_revision/core/simulators/roll_simulation.dart';

/// Holds the inputs of one simulator; results are derived, never stored.
class SimulatorInputNotifier<T> extends Notifier<T> {
  new(this._initial);

  final T _initial;

  @override
  T build() => _initial;

  void update(T Function(T current) change) => state = change(state);

  void reset() => state = _initial;
}

final NotifierProvider<
  SimulatorInputNotifier<HedgeSimulationInput>,
  HedgeSimulationInput
>
hedgeInputProvider =
    NotifierProvider.autoDispose<
      SimulatorInputNotifier<HedgeSimulationInput>,
      HedgeSimulationInput
    >(() => SimulatorInputNotifier(const HedgeSimulationInput()));

final Provider<HedgeSimulationResult> hedgeResultProvider =
    Provider.autoDispose<HedgeSimulationResult>(
      (ref) => simulateHedge(ref.watch(hedgeInputProvider)),
    );

final NotifierProvider<
  SimulatorInputNotifier<RollSimulationInput>,
  RollSimulationInput
>
rollInputProvider =
    NotifierProvider.autoDispose<
      SimulatorInputNotifier<RollSimulationInput>,
      RollSimulationInput
    >(() => SimulatorInputNotifier(const RollSimulationInput()));

final Provider<RollSimulationResult> rollResultProvider =
    Provider.autoDispose<RollSimulationResult>(
      (ref) => simulateRoll(ref.watch(rollInputProvider)),
    );

final NotifierProvider<
  SimulatorInputNotifier<MarginSimulationInput>,
  MarginSimulationInput
>
marginInputProvider =
    NotifierProvider.autoDispose<
      SimulatorInputNotifier<MarginSimulationInput>,
      MarginSimulationInput
    >(() => SimulatorInputNotifier(const MarginSimulationInput()));

final Provider<MarginSimulationResult> marginResultProvider =
    Provider.autoDispose<MarginSimulationResult>(
      (ref) => simulateMargins(ref.watch(marginInputProvider)),
    );
