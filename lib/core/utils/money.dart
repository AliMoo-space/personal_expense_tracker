import 'package:intl/intl.dart';

import 'digits.dart';

/// Money helpers.
///
/// All amounts are stored as integers in the currency's minor units
/// (e.g. piasters/cents) to avoid floating-point errors. This class is the
/// single place that converts between major and minor units.
abstract final class Money {
  static const int minorUnitsPerMajor = 100;

  /// Converts a major-unit amount (e.g. 10.50) to minor units (1050).
  static int toMinor(num major) => (major * minorUnitsPerMajor).round();

  /// Converts minor units back to major units.
  static double toMajor(int minor) => minor / minorUnitsPerMajor;

  /// A stored amount is only valid when it is strictly positive.
  static bool isValidAmountMinor(int minor) => minor > 0;

  /// Parses a user-typed major-unit amount (e.g. `10000` or `10000.50`)
  /// into minor units. Returns null when the text is not a valid
  /// non-negative number. Never throws on user input. Eastern Arabic
  /// and Persian digits are accepted (`١٢٣٤` parses as 1234).
  static int? tryParseMajorToMinor(String input) {
    final normalized = Digits.normalize(input).trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final value = double.tryParse(normalized);
    if (value == null || value < 0 || value.isNaN) return null;
    return toMinor(value);
  }

  /// Formats minor units for display. Changing the display currency never
  /// converts old values; it only changes how they are shown. Digits
  /// are always Western (0-9), even with an Arabic locale — see
  /// [Digits.normalize].
  static String format(
    int minor, {
    required String currencyCode,
    String? locale,
  }) {
    final format = NumberFormat.currency(
      name: currencyCode,
      decimalDigits: 2,
      locale: locale,
    );
    return Digits.normalize(format.format(toMajor(minor)));
  }
}
