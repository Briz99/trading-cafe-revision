import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/market/coffee_converter.dart';
import 'package:trading_cafe_revision/core/market/market_day.dart';

void main() {
  test('lesson 1: 10 775 UGX/kg at 4 310 is 2 500 USD/t', () {
    final result = convertCoffeePrice(
      const ConverterInput(
        amount: 10775,
        ugxPerUsd: 4310,
        futureUsdPerTonne: 2650,
      ),
    )!;
    expect(
      result.priceOf(CoffeeStage.faq, PriceUnit.usdPerTonne),
      closeTo(2500, 1e-9),
    );
    expect(
      result.priceOf(CoffeeStage.faq, PriceUnit.centsPerPound),
      closeTo(113.40, 0.005),
    );
    expect(result.basisUsdPerTonne, closeTo(-150, 1e-9));
  });

  test('lesson 1: 270 cts/lb is about 5 950 USD/t', () {
    final result = convertCoffeePrice(
      const ConverterInput(amount: 270, unit: PriceUnit.centsPerPound),
    )!;
    expect(
      result.priceOf(CoffeeStage.faq, PriceUnit.usdPerTonne),
      closeTo(5952.48, 0.01),
    );
  });

  test('kiboko to FAQ divides by the yield, then adds hulling', () {
    final result = convertCoffeePrice(
      const ConverterInput(
        amount: 5500,
        stage: CoffeeStage.kiboko,
        yieldPercent: 55,
        hullingUgxPerKg: 200,
      ),
    )!;
    expect(result.faqUgxPerKg, closeTo(10200, 1e-9));
    expect(result.kibokoUgxPerKg, 5500);
  });

  test('converting there and back gives the same price', () {
    for (final unit in PriceUnit.values) {
      for (final stage in CoffeeStage.values) {
        final first = convertCoffeePrice(
          const ConverterInput(amount: 11000, hullingUgxPerKg: 150),
        )!;
        final back = convertCoffeePrice(
          ConverterInput(
            amount: first.priceOf(stage, unit),
            unit: unit,
            stage: stage,
            hullingUgxPerKg: 150,
          ),
        )!;
        expect(back.faqUgxPerKg, closeTo(11000, 1e-6));
      }
    }
  });

  test('missing or impossible numbers give no result', () {
    for (final input in const [
      ConverterInput(amount: null),
      ConverterInput(amount: 0),
      ConverterInput(ugxPerUsd: null),
      ConverterInput(ugxPerUsd: 0),
      ConverterInput(yieldPercent: 0),
      ConverterInput(yieldPercent: 120),
      ConverterInput(hullingUgxPerKg: 20000),
    ]) {
      expect(convertCoffeePrice(input), isNull);
    }
    expect(
      convertCoffeePrice(const ConverterInput(futureUsdPerTonne: null))!
          .basisUsdPerTonne,
      isNull,
    );
  });

  test('a saved input reads back, unreadable text gives the defaults', () {
    const input = ConverterInput(
      amount: null,
      unit: PriceUnit.centsPerPound,
      stage: CoffeeStage.kiboko,
      ugxPerUsd: 4400.5,
      ugxPerUsdDay: '2027-01-20',
    );
    final read = ConverterInput.fromJson(input.toJson());
    expect(read.toJson(), input.toJson());
    expect(ConverterInput.fromJson('oups').amount, 10500);
    expect(ConverterInput.fromJson('{}').ugxPerUsd, 4320);
  });

  test('market days read the French way', () {
    expect(formatMarketDay('2026-12-18'), '18/12/2026');
    expect(formatMarketDay('2026-10'), '10/2026');
    expect(isoDay(DateTime(2027, 1, 9)), '2027-01-09');
  });
}
