import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/market/market_board.dart';

import '../helpers/sample_board.dart';

void main() {
  test('reads series and alerts', () {
    final board = (readMarketBoard(sampleBoard) as BoardRead).board;
    expect(board.builtOn, '2026-12-21');
    expect(board.series, hasLength(3));
    expect(board.series.first.last.value, 4300);
    expect(board.series.last.change, isNull);
    expect(board.triggered.single.severity, AlertSeverity.warning);
  });

  test('a broken series is left out, the others stay', () {
    const text =
        '{"version": 1, "series": [{"id": "x"}, '
        '{"id": "y", "points": [["2026-10", 5], ["oups"], 3]}], '
        '"alertes": "non"}';
    final board = (readMarketBoard(text) as BoardRead).board;
    expect(board.series.single.id, 'y');
    expect(board.series.single.points, hasLength(1));
    expect(board.alerts, isEmpty);
  });

  test('unreadable files never throw', () {
    for (final text in ['', 'oups', '[]', '{}', '{"version": 1}']) {
      expect(readMarketBoard(text), isA<BoardUnreadable>());
    }
    final tooRecent = readMarketBoard('{"version": 2}') as BoardUnreadable;
    expect(tooRecent.needsAppUpdate, isTrue);
  });

  test('ages: a month counts from its last day', () {
    expect(ageInDays('2026-12-18', DateTime(2026, 12, 26, 23)), 8);
    expect(ageInDays('2026-10', DateTime(2026, 11, 10)), 10);
    expect(ageInDays('2026-12', DateTime(2027, 1, 3)), 3);
    expect(ageInDays('oups', DateTime(2027)), 0);
  });

  test('a series is stale only past its own limit', () {
    final fx = (readMarketBoard(sampleBoard) as BoardRead).board.series.first;
    expect(fx.isStaleOn(DateTime(2026, 12, 28)), isFalse);
    expect(fx.isStaleOn(DateTime(2026, 12, 29)), isTrue);
  });
}
