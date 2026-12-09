import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/core/utils/money.dart';

void main() {
  group('Money', () {
    test('toMinor converts major units to minor units', () {
      expect(Money.toMinor(10.5), 1050);
      expect(Money.toMinor(0), 0);
      expect(Money.toMinor(10000), 1000000);
    });

    test('toMajor converts minor units back', () {
      expect(Money.toMajor(1050), 10.5);
      expect(Money.toMajor(0), 0.0);
    });

    test('round-trips through minor units', () {
      expect(Money.toMajor(Money.toMinor(123.45)), 123.45);
    });

    test('isValidAmountMinor rejects zero and negative amounts', () {
      expect(Money.isValidAmountMinor(0), isFalse);
      expect(Money.isValidAmountMinor(-5), isFalse);
      expect(Money.isValidAmountMinor(1), isTrue);
    });

    test('format shows the amount with the currency code', () {
      expect(
        Money.format(1050, currencyCode: 'EGP', locale: 'en'),
        contains('10.50'),
      );
      expect(
        Money.format(1050, currencyCode: 'EGP', locale: 'en'),
        contains('EGP'),
      );
    });
  });
}
