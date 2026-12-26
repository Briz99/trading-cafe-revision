/// ICE robusta delivery months, and the rule for picking a hedge month.
library;

/// Months with a robusta contract: January, March, May, July, September,
/// November.
const robustaContractMonths = [1, 3, 5, 7, 9, 11];

const frenchMonthNames = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

/// Usual French abbreviations: juin and juillet stay distinct.
const frenchShortMonthNames = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

/// Abbreviated name of [month] (1 to 12).
String shortMonthName(int month) => frenchShortMonthNames[month - 1];

/// Name of [month] (1 to 12).
String monthName(int month) => frenchMonthNames[month - 1];

/// Contract month to hedge an operation planned during [month] (1 to 12).
///
/// A contract enters its delivery period shortly before its own month, so the
/// hedge goes on the first contract month strictly after [month]. December
/// rolls over to January of the next year.
int hedgeMonthFor(int month) => robustaContractMonths.firstWhere(
  (contract) => contract > month,
  orElse: () => robustaContractMonths.first,
);
