import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/exercises/number_input.dart';

void main() {
  test('reads French and plain notations', () {
    expect(parseUserNumber('−12 900'), -12900);
    expect(parseUserNumber('2 441,86'), 2441.86);
    expect(parseUserNumber('-12900'), -12900);
    expect(parseUserNumber('2441.86'), 2441.86);
    expect(parseUserNumber('\u202F6\u202F800 '), 6800);
  });

  test('returns null for anything else', () {
    expect(parseUserNumber(''), isNull);
    expect(parseUserNumber('  '), isNull);
    expect(parseUserNumber('12a'), isNull);
    expect(parseUserNumber('1,2,3'), isNull);
  });
}
