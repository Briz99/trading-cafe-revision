import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/core/market/coffee_converter.dart';
import 'package:trading_cafe_revision/core/market/market_day.dart';

final converterProvider =
    AsyncNotifierProvider<ConverterNotifier, ConverterInput>(
      ConverterNotifier.new,
    );

final Provider<ConverterResult?> converterResultProvider =
    Provider.autoDispose<ConverterResult?>(
      (ref) => switch (ref.watch(converterProvider).value) {
        final input? => convertCoffeePrice(input),
        null => null,
      },
    );

/// Owns the converter's numbers and keeps them between two openings.
class ConverterNotifier extends AsyncNotifier<ConverterInput> {
  @override
  Future<ConverterInput> build() async {
    final document = await ref.watch(converterStoreProvider).read();
    return document == null
        ? const ConverterInput()
        : ConverterInput.fromJson(document);
  }

  Future<void> change(ConverterInput Function(ConverterInput) edit) async {
    final next = edit(await future);
    // Published first: the next key typed must start from this edit.
    state = AsyncData(next);
    await ref.read(converterStoreProvider).write(next.toJson());
  }

  /// A new exchange rate is dated today, unless it comes with its [day].
  Future<void> setExchangeRate(double? rate, {String? day}) => change(
    (input) =>
        input.copyWith(ugxPerUsd: (rate,), ugxPerUsdDay: day ?? _today()),
  );

  Future<void> setFuture(double? price) => change(
    (input) => input.copyWith(futureUsdPerTonne: (price,), futureDay: _today()),
  );

  String _today() => isoDay(ref.read(clockProvider).now());
}
