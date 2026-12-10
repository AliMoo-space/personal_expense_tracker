import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Central digit handling (decision D8): every number the user sees
/// or types is shown in Western digits (0-9), in both languages.
///
/// Arabic (Eastern) digits ٠-٩ (U+0660–U+0669) and Persian digits
/// ۰-۹ (U+06F0–U+06F9) are normalized 1:1 to 0-9, so digit positions
/// — and therefore text-field cursor offsets — never shift.
///
/// Display and input go through this class only: `Money.format` and
/// `AppDates.format` normalize their output here, numeric fields use
/// `DigitNormalizingFormatter`, and `Money.tryParseMajorToMinor`
/// normalizes its input before parsing. No value, calculation, or
/// stored data is changed — normalization is display/input only.
abstract final class Digits {
  static const int _easternArabicZero = 0x0660;
  static const int _persianZero = 0x06F0;
  static const int _westernZero = 0x30;

  /// Replaces every Eastern Arabic or Persian digit in [input] with
  /// its Western equivalent. All other characters pass through
  /// unchanged, so Arabic month names and punctuation are kept.
  static String normalize(String input) {
    var needsWork = false;
    for (final rune in input.runes) {
      if (_isNonWesternDigit(rune)) {
        needsWork = true;
        break;
      }
    }
    if (!needsWork) return input;
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= _easternArabicZero && rune <= _easternArabicZero + 9) {
        buffer.writeCharCode(
          _westernZero + (rune - _easternArabicZero),
        );
      } else if (rune >= _persianZero && rune <= _persianZero + 9) {
        buffer.writeCharCode(_westernZero + (rune - _persianZero));
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  /// Formats [date] with [format] and normalizes the result, so an
  /// Arabic-locale date keeps its Arabic month/day names but shows
  /// Western digits (e.g. `٥ يناير ٢٠٢٦` becomes `5 يناير 2026`).
  static String formatDate(DateFormat format, DateTime date) =>
      normalize(format.format(date));

  static bool _isNonWesternDigit(int rune) =>
      (rune >= _easternArabicZero && rune <= _easternArabicZero + 9) ||
      (rune >= _persianZero && rune <= _persianZero + 9);
}

/// Normalizes Eastern Arabic and Persian digits to Western digits as
/// the user types or pastes. The replacement is 1:1 per digit, so the
/// cursor position stays valid and the [TextEditingValue.selection]
/// is passed through unchanged.
class DigitNormalizingFormatter extends TextInputFormatter {
  const DigitNormalizingFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = Digits.normalize(newValue.text);
    if (normalized == newValue.text) return newValue;
    return newValue.copyWith(text: normalized);
  }
}
