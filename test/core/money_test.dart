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
      expect(Money.isValidAmountMinor(Money.maxAmountMinor), isTrue);
      expect(Money.isValidAmountMinor(Money.maxAmountMinor + 1), isFalse);
    });

    test('isValidNonNegativeMinor accepts zero up to maxAmountMinor', () {
      expect(Money.isValidNonNegativeMinor(0), isTrue);
      expect(Money.isValidNonNegativeMinor(500), isTrue);
      expect(Money.isValidNonNegativeMinor(Money.maxAmountMinor), isTrue);
      expect(Money.isValidNonNegativeMinor(-1), isFalse);
      expect(Money.isValidNonNegativeMinor(Money.maxAmountMinor + 1), isFalse);
    });

    test('tryParseMajorToMinor rejects negative, non-finite, and overflowing values', () {
      expect(Money.tryParseMajorToMinor('0'), 0);
      expect(Money.tryParseMajorToMinor('1250.75'), 125075);
      expect(Money.tryParseMajorToMinor('1250\u066B50'), 125050);
      expect(Money.tryParseMajorToMinor('-10'), isNull);
      expect(Money.tryParseMajorToMinor('NaN'), isNull);
      expect(Money.tryParseMajorToMinor('Infinity'), isNull);
      expect(Money.tryParseMajorToMinor('1e309'), isNull);
      expect(Money.tryParseMajorToMinor('9999999999999.00'), isNull);
      expect(Money.tryParseMajorToMinor('999999999999.99'), Money.maxAmountMinor);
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
