/// French-style number formatting for statements and solutions:
/// spaces between thousands, comma for decimals, true minus sign.
///
/// `formatNumber(-12900)` gives `−12 900`; `formatNumber(2441.86, decimals: 2)`
/// gives `2 441,86`.
String formatNumber(num value, {int decimals = 0}) {
  final negative = value < 0;
  final fixed = value.abs().toStringAsFixed(decimals);
  final parts = fixed.split('.');
  final digits = parts.first;
  final grouped = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) grouped.write('\u202F');
    grouped.write(digits[i]);
  }
  final decimalPart = parts.length > 1 ? ',${parts[1]}' : '';
  return '${negative ? '−' : ''}$grouped$decimalPart';
}

/// Same as [formatNumber] with an explicit `+` on positive values.
String formatSigned(num value, {int decimals = 0}) => value > 0
    ? '+${formatNumber(value, decimals: decimals)}'
    : formatNumber(value, decimals: decimals);
