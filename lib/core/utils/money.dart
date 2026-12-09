import 'package:intl/intl.dart';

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

  /// Formats minor units for display. Changing the display currency never
  /// converts old values; it only changes how they are shown.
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
    return format.format(toMajor(minor));
  }
}
