import 'package:intl/intl.dart';

/// Money is stored as integer minor units (piastres/cents) so sums never
/// accumulate floating point error. Only the UI layer converts to a display
/// string.
String formatMoney(
  int minor, {
  required String locale,
  required String symbol,
}) {
  return NumberFormat.currency(
    locale: locale,
    symbol: symbol,
    decimalDigits: 2,
  ).format(minor / 100);
}

/// Parses user input such as `12.5`, `12,50` or `١٢٫٥٠` into minor units.
/// Returns null when the text is not a positive amount with at most two
/// decimals. String-based on purpose: `double * 100` can yield 1049.999...
int? parseAmountToMinor(String input) {
  var text = input.trim();
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  for (var i = 0; i < arabicDigits.length; i++) {
    text = text.replaceAll(arabicDigits[i], '$i');
  }
  text = text.replaceAll('٫', '.').replaceAll(',', '.');
  final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(text);
  if (match == null) return null;
  final whole = int.parse(match.group(1)!);
  final fraction = (match.group(2) ?? '').padRight(2, '0');
  final minor = whole * 100 + int.parse(fraction.isEmpty ? '0' : fraction);
  return minor > 0 ? minor : null;
}
