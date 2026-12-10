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

/// Formatter for monetary amount inputs:
/// - Converts Eastern Arabic (`٠-٩`) and Persian (`۰-۹`) digits to
///   Western digits (`0-9`) immediately on typing or pasting.
/// - Accepts `,` or Arabic decimal separator `٫` and normalizes it to `.`.
/// - Rejects invalid characters, more than one decimal separator, and
///   more than [maxDecimalDigits] fractional digits (defaults to 2).
/// - Preserves the cursor position accurately across normalization and
///   filtering.
class AmountInputFormatter extends TextInputFormatter {
  const AmountInputFormatter({
    this.maxDecimalDigits = 2,
    this.maxIntegerDigits = 12,
  });

  final int maxDecimalDigits;
  final int maxIntegerDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;
    final normalized = Digits.normalize(newValue.text);
    final buffer = StringBuffer();
    var seenDot = false;
    var integers = 0;
    var decimals = 0;
    final rawSelectionEnd = newValue.selection.extentOffset.clamp(
      0,
      normalized.length,
    );
    var mappedCursor = 0;

    for (var i = 0; i < normalized.length; i++) {
      final ch = normalized[i];
      String? emitted;
      if (ch.codeUnitAt(0) >= 0x30 && ch.codeUnitAt(0) <= 0x39) {
        if (seenDot) {
          if (decimals < maxDecimalDigits) {
            emitted = ch;
            decimals++;
          }
        } else if (integers < maxIntegerDigits) {
          emitted = ch;
          integers++;
        }
      } else if ((ch == '.' || ch == ',' || ch == '\u066B') && !seenDot) {
        seenDot = true;
        emitted = '.';
      }

      if (emitted != null) {
        buffer.write(emitted);
        if (i < rawSelectionEnd) {
          mappedCursor++;
        }
      }
    }

    final result = buffer.toString();
    if (result == newValue.text) return newValue;
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(
        offset: mappedCursor.clamp(0, result.length),
      ),
    );
  }
}
