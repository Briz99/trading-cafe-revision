import 'dart:convert';

import 'package:meta/meta.dart';

/// Highest file version this app can read.
const marketBoardVersion = 1;

/// Series whose last value can be used in the converter.
const usdUgxSeriesId = 'usd_ugx_quotidien';

/// The dashboard file written by the fpa-toolkit repository
/// (`data/tableau_de_bord.json`): market series and alert thresholds.
@immutable
class MarketBoard {
  const new({
    required this.builtOn,
    required this.series,
    required this.alerts,
  });

  /// ISO day the file was built.
  final String builtOn;
  final List<MarketSeries> series;
  final List<MarketAlert> alerts;

  List<MarketAlert> get triggered => [
    for (final alert in alerts)
      if (alert.isTriggered) alert,
  ];
}

@immutable
class MarketPoint {
  const new(this.day, this.value);

  /// `AAAA-MM-JJ`, or `AAAA-MM` for a monthly figure.
  final String day;
  final double value;
}

@immutable
class MarketSeries {
  const new({
    required this.id,
    required this.title,
    required this.unit,
    required this.decimals,
    required this.note,
    required this.change,
    required this.changePeriod,
    required this.maxAgeDays,
    required this.points,
  });

  final String id;
  final String title;
  final String unit;
  final int decimals;
  final String note;

  /// Last value minus the value one [changePeriod] earlier.
  final double? change;
  final String changePeriod;
  final int maxAgeDays;

  /// Oldest first, never empty.
  final List<MarketPoint> points;

  MarketPoint get last => points.last;

  /// Whether the last figure is too old to describe today's market.
  bool isStaleOn(DateTime today) => ageInDays(last.day, today) > maxAgeDays;
}

enum AlertSeverity {
  alert('Alerte'),
  warning('Attention'),
  info('Info');

  new(this.label);

  final String label;
}

@immutable
class MarketAlert {
  const new({
    required this.title,
    required this.severity,
    required this.isTriggered,
    required this.message,
    required this.reading,
  });

  final String title;
  final AlertSeverity severity;
  final bool isTriggered;

  /// The value against its threshold.
  final String message;

  /// What it means for the margin.
  final String reading;
}

/// Days between a figure and [today]. A month counts from its last day.
/// Zero when the date cannot be read.
int ageInDays(String day, DateTime today) {
  final parts = day.split('-').map(int.tryParse).toList();
  final date = switch (parts) {
    [final year?, final month?] => DateTime.utc(year, month + 1, 0),
    [final year?, final month?, final dayOfMonth?] => DateTime.utc(
      year,
      month,
      dayOfMonth,
    ),
    _ => null,
  };
  if (date == null) return 0;
  return DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(date).inDays;
}

@immutable
sealed class BoardReadResult {
  const new();
}

final class BoardRead extends BoardReadResult {
  const new(this.board);

  final MarketBoard board;
}

/// The file cannot be shown; [needsAppUpdate] when it is only too recent.
final class BoardUnreadable extends BoardReadResult {
  const new({this.needsAppUpdate = false});

  final bool needsAppUpdate;
}

/// Total: never throws. A malformed series or alert is left out.
BoardReadResult readMarketBoard(String text) {
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    return const BoardUnreadable();
  }
  if (decoded is! Map<String, Object?>) return const BoardUnreadable();
  final version = decoded['version'];
  if (version is! int) return const BoardUnreadable();
  if (version > marketBoardVersion) {
    return const BoardUnreadable(needsAppUpdate: true);
  }
  final series = _readAll(decoded['series'], _readSeries);
  if (series.isEmpty) return const BoardUnreadable();
  return BoardRead(
    MarketBoard(
      builtOn: _text(decoded['genere_le']),
      series: series,
      alerts: _readAll(decoded['alertes'], _readAlert),
    ),
  );
}

List<T> _readAll<T>(Object? list, T? Function(Map<String, Object?>) read) => [
  if (list is List<Object?>)
    for (final item in list)
      if (item is Map<String, Object?>) ?read(item),
];

String _text(Object? value) => value is String ? value : '';

MarketSeries? _readSeries(Map<String, Object?> map) {
  final points = [
    if (map['points'] case final List<Object?> list)
      for (final point in list)
        if (point case [final String day, final num value])
          MarketPoint(day, value.toDouble()),
  ];
  if (points.isEmpty) return null;
  return MarketSeries(
    id: _text(map['id']),
    title: _text(map['titre']),
    unit: _text(map['unite']),
    decimals: switch (map['decimales']) {
      final int value => value.clamp(0, 6),
      _ => 0,
    },
    note: _text(map['note']),
    change: switch (map['variation']) {
      final num value => value.toDouble(),
      _ => null,
    },
    changePeriod: _text(map['periode']),
    maxAgeDays: switch (map['age_max_jours']) {
      final int value => value,
      _ => 75,
    },
    points: points,
  );
}

MarketAlert? _readAlert(Map<String, Object?> map) {
  final title = _text(map['titre']);
  if (title.isEmpty) return null;
  return MarketAlert(
    title: title,
    severity: switch (map['gravite']) {
      'alerte' => AlertSeverity.alert,
      'attention' => AlertSeverity.warning,
      _ => AlertSeverity.info,
    },
    isTriggered: map['declenche'] == true,
    message: _text(map['message']),
    reading: _text(map['lecture_fpa']),
  );
}
