/// Dates of market data: `AAAA-MM-JJ` for a day, `AAAA-MM` for a month.
library;

/// "18/12/2026" for a day, "10/2026" for a month; other text is unchanged.
String formatMarketDay(String iso) => iso.split('-').reversed.join('/');

/// The ISO day of [date], in local time.
String isoDay(DateTime date) =>
    '${date.year}-${'${date.month}'.padLeft(2, '0')}-'
    '${'${date.day}'.padLeft(2, '0')}';
