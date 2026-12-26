/// Calendar-day helpers. A "day" is a civil date in the phone's time zone:
/// these functions take local [DateTime]s and ignore the time of day.
library;

/// `2027-01-19` for any time on that local day.
String dayKey(DateTime local) =>
    '${local.year.toString().padLeft(4, '0')}-'
    '${local.month.toString().padLeft(2, '0')}-'
    '${local.day.toString().padLeft(2, '0')}';

/// Whole days from [now]'s date to [target]'s date: 0 on the day itself,
/// negative once it has passed. Immune to daylight-saving changes.
int daysUntil(DateTime now, DateTime target) {
  final from = DateTime.utc(now.year, now.month, now.day);
  final to = DateTime.utc(target.year, target.month, target.day);
  return to.difference(from).inDays;
}
