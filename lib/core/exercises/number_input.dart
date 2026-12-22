/// Reads a number typed by the learner, French style or not.
///
/// Accepts spaces between thousands, a comma or a dot for decimals and a true
/// minus sign: `−12 900`, `2 441,86`, `-12900` all parse. Returns null when
/// the text is not a number. Total: never throws.
double? parseUserNumber(String text) {
  final normalised = text
      .replaceAll(RegExp(r'[\s\u00A0\u202F]'), '')
      .replaceAll('−', '-')
      .replaceAll(',', '.');
  if (normalised.isEmpty) return null;
  return double.tryParse(normalised);
}
