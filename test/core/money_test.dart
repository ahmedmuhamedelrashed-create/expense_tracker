import 'package:expense_tracker/core/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseAmountToMinor', () {
    test('parses whole and decimal amounts', () {
      expect(parseAmountToMinor('12'), 1200);
      expect(parseAmountToMinor('12.5'), 1250);
      expect(parseAmountToMinor('12.05'), 1205);
      expect(parseAmountToMinor(' 10.49 '), 1049);
    });

    test('accepts comma and Arabic-Indic input', () {
      expect(parseAmountToMinor('12,50'), 1250);
      expect(parseAmountToMinor('١٢٫٥٠'), 1250);
    });

    test('rejects zero, negatives, junk and 3 decimals', () {
      for (final bad in ['', '0', '0.00', '-5', 'abc', '1.234', '1.2.3']) {
        expect(parseAmountToMinor(bad), isNull, reason: bad);
      }
    });
  });

  test('formatMoney formats minor units', () {
    expect(
      formatMoney(123456, locale: 'en', symbol: 'EGP'),
      contains('1,234.56'),
    );
  });
}
