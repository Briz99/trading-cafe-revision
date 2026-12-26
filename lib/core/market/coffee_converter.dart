import 'dart:convert';

import 'package:meta/meta.dart';

/// One US cent per pound, in USD per tonne (1 t = 2 204.62262 lb).
const usdPerTonneInCentPerPound = 22.0462262;

enum PriceUnit {
  ugxPerKg('UGX/kg', 0),
  usdPerTonne('USD/t', 0),
  centsPerPound('cts/lb', 2);

  new(this.label, this.decimals);

  final String label;
  final int decimals;
}

/// Kiboko is the dried cherry; FAQ is the green coffee left after hulling.
enum CoffeeStage {
  faq('FAQ'),
  kiboko('Kiboko');

  new(this.label);

  final String label;
}

/// What the converter screen holds. A null number is a field left empty or
/// unreadable. Rates carry the day they were set.
@immutable
class ConverterInput {
  const new({
    this.amount = 10500,
    this.unit = PriceUnit.ugxPerKg,
    this.stage = CoffeeStage.faq,
    this.ugxPerUsd = 4320,
    this.ugxPerUsdDay = '2026-12-18',
    this.futureUsdPerTonne = 2779,
    this.futureDay = '2026-12-18',
    this.yieldPercent = 57.5,
    this.hullingUgxPerKg = 0,
  });

  /// Reads a saved input. Total: missing or malformed fields keep their
  /// default.
  factory fromJson(String text) {
    const defaults = ConverterInput();
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      return defaults;
    }
    if (decoded is! Map<String, Object?>) return defaults;
    final fields = decoded;
    double? number(String key, double? fallback) {
      if (!fields.containsKey(key)) return fallback;
      return switch (fields[key]) {
        final num value => value.toDouble(),
        null => null,
        _ => fallback,
      };
    }

    String day(String key, String fallback) => switch (fields[key]) {
      final String value => value,
      _ => fallback,
    };
    return ConverterInput(
      amount: number('amount', defaults.amount),
      unit: PriceUnit.values.asNameMap()[fields['unit']] ?? defaults.unit,
      stage: CoffeeStage.values.asNameMap()[fields['stage']] ?? defaults.stage,
      ugxPerUsd: number('ugxPerUsd', defaults.ugxPerUsd),
      ugxPerUsdDay: day('ugxPerUsdDay', defaults.ugxPerUsdDay),
      futureUsdPerTonne: number('future', defaults.futureUsdPerTonne),
      futureDay: day('futureDay', defaults.futureDay),
      yieldPercent: number('yieldPercent', defaults.yieldPercent),
      hullingUgxPerKg: number('hulling', defaults.hullingUgxPerKg),
    );
  }

  final double? amount;
  final PriceUnit unit;
  final CoffeeStage stage;
  final double? ugxPerUsd;

  /// ISO day of the exchange rate.
  final String ugxPerUsdDay;

  /// London robusta future.
  final double? futureUsdPerTonne;

  /// ISO day of the future's price.
  final String futureDay;

  /// Kilograms of FAQ out of 100 kg of kiboko.
  final double? yieldPercent;

  /// Hulling cost, per kilogram of FAQ. Zero leaves it out.
  final double? hullingUgxPerKg;

  String toJson() => jsonEncode({
    'amount': amount,
    'unit': unit.name,
    'stage': stage.name,
    'ugxPerUsd': ugxPerUsd,
    'ugxPerUsdDay': ugxPerUsdDay,
    'future': futureUsdPerTonne,
    'futureDay': futureDay,
    'yieldPercent': yieldPercent,
    'hulling': hullingUgxPerKg,
  });

  /// Numbers are wrapped so that a field can be emptied.
  ConverterInput copyWith({
    (double?,)? amount,
    PriceUnit? unit,
    CoffeeStage? stage,
    (double?,)? ugxPerUsd,
    String? ugxPerUsdDay,
    (double?,)? futureUsdPerTonne,
    String? futureDay,
    (double?,)? yieldPercent,
    (double?,)? hullingUgxPerKg,
  }) => ConverterInput(
    amount: amount == null ? this.amount : amount.$1,
    unit: unit ?? this.unit,
    stage: stage ?? this.stage,
    ugxPerUsd: ugxPerUsd == null ? this.ugxPerUsd : ugxPerUsd.$1,
    ugxPerUsdDay: ugxPerUsdDay ?? this.ugxPerUsdDay,
    futureUsdPerTonne: futureUsdPerTonne == null
        ? this.futureUsdPerTonne
        : futureUsdPerTonne.$1,
    futureDay: futureDay ?? this.futureDay,
    yieldPercent: yieldPercent == null ? this.yieldPercent : yieldPercent.$1,
    hullingUgxPerKg: hullingUgxPerKg == null
        ? this.hullingUgxPerKg
        : hullingUgxPerKg.$1,
  );
}

/// The same price in every unit, for FAQ and for kiboko.
@immutable
class ConverterResult {
  const new({
    required this.faqUgxPerKg,
    required this.kibokoUgxPerKg,
    required this.ugxPerUsd,
    required this.basisUsdPerTonne,
  });

  final double faqUgxPerKg;
  final double kibokoUgxPerKg;
  final double ugxPerUsd;

  /// FAQ minus the London future; null without a future price.
  final double? basisUsdPerTonne;

  double priceOf(CoffeeStage stage, PriceUnit unit) => _fromUgxPerKg(
    switch (stage) {
      CoffeeStage.faq => faqUgxPerKg,
      CoffeeStage.kiboko => kibokoUgxPerKg,
    },
    unit,
    ugxPerUsd,
  );
}

/// Pure and total: null when a needed number is missing or out of range.
ConverterResult? convertCoffeePrice(ConverterInput input) {
  final amount = input.amount;
  final ugxPerUsd = input.ugxPerUsd;
  final yieldPercent = input.yieldPercent;
  final hulling = input.hullingUgxPerKg ?? 0;
  if (amount == null || amount <= 0) return null;
  if (ugxPerUsd == null || ugxPerUsd <= 0) return null;
  if (yieldPercent == null || yieldPercent <= 0 || yieldPercent > 100) {
    return null;
  }
  if (hulling < 0) return null;

  final typed = _toUgxPerKg(amount, input.unit, ugxPerUsd);
  final ratio = yieldPercent / 100;
  final (faq, kiboko) = switch (input.stage) {
    CoffeeStage.faq => (typed, (typed - hulling) * ratio),
    CoffeeStage.kiboko => (typed / ratio + hulling, typed),
  };
  if (kiboko <= 0) return null;
  final future = input.futureUsdPerTonne;
  return ConverterResult(
    faqUgxPerKg: faq,
    kibokoUgxPerKg: kiboko,
    ugxPerUsd: ugxPerUsd,
    basisUsdPerTonne: future == null || future <= 0
        ? null
        : _fromUgxPerKg(faq, PriceUnit.usdPerTonne, ugxPerUsd) - future,
  );
}

double _toUgxPerKg(double price, PriceUnit unit, double ugxPerUsd) =>
    switch (unit) {
      PriceUnit.ugxPerKg => price,
      PriceUnit.usdPerTonne => price * ugxPerUsd / 1000,
      PriceUnit.centsPerPound =>
        price * usdPerTonneInCentPerPound * ugxPerUsd / 1000,
    };

double _fromUgxPerKg(double price, PriceUnit unit, double ugxPerUsd) =>
    switch (unit) {
      PriceUnit.ugxPerKg => price,
      PriceUnit.usdPerTonne => price * 1000 / ugxPerUsd,
      PriceUnit.centsPerPound =>
        price * 1000 / ugxPerUsd / usdPerTonneInCentPerPound,
    };
