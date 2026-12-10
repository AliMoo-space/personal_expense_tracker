import 'package:material_ui/material_ui.dart';

/// App theme — Soft Minimal blue palette (redesign Phase 2).
///
/// Blue is the brand color; green is used **only** for income /
/// positive values; coral/red **only** for expenses / negative /
/// over-budget; amber **only** for near-limit states.
///
/// Tokens (light / dark):
///
/// | Token | Light | Dark |
/// |---|---|---|
/// | Primary (blue) | `#315F7D` | `#78B5D8` |
/// | Primary Soft | `#E7EFF4` | `#263D4D` |
/// | Background | `#F7F5F0` | `#101A24` |
/// | Surface | `#FFFFFF` | `#1B2935` |
/// | Secondary Surface | `#F0F1EE` | `#243441` |
/// | Primary Text | `#202B35` | `#EDF2F5` |
/// | Secondary Text | `#78838B` | `#A4B1BB` |
/// | Border | `#E5E7E5` | `#30404D` |
/// | Income (green) | `#34866B` | `#65BD98` |
/// | Expense (coral/red) | `#D66C67` | `#E7837D` |
/// | Warning (amber) | `#C18B43` | `#E0B36B` |
///
/// Mapping into `ColorScheme`: `primary` = Primary,
/// `primaryContainer` = Primary Soft, `surface` = Surface,
/// `surfaceContainerHighest` = Secondary Surface, `onSurface` =
/// Primary Text, `onSurfaceVariant` = Secondary Text,
/// `outline`/`outlineVariant` = Border, `error` = Expense,
/// `secondary` = Warning (near-limit status only).
///
/// Income has no `ColorScheme` slot (primary is now blue, not
/// green), so it lives as a dedicated token — [income] / [incomeDark]
/// — read through [incomeOf], which picks by brightness. Every place
/// that used to read "income = primary" must use [incomeOf] instead;
/// "expense = error" stays valid.
///
/// Typography: one family — IBM Plex Sans Arabic (Arabic-first,
/// covers Latin). Money figures use tabular figures so amounts
/// align. Sentence case everywhere; no all-caps labels.
///
/// Component themes: inputs and buttons use a 16 px radius, dialogs
/// 20 px. A soft shadow is used in light mode only (dialogs);
/// dark mode is flat.
abstract final class AppTheme {
  // Light tokens.
  /// Brand blue on light.
  static const Color primary = Color(0xFF315F7D);

  /// Soft blue tint on light (containers, selected states).
  static const Color primarySoft = Color(0xFFE7EFF4);

  /// App background on light.
  static const Color background = Color(0xFFF7F5F0);

  /// Surfaces on light.
  static const Color surface = Color(0xFFFFFFFF);

  /// Quiet filled surfaces on light.
  static const Color secondarySurface = Color(0xFFF0F1EE);

  /// Primary text on light.
  static const Color primaryText = Color(0xFF202B35);

  /// Secondary text on light.
  static const Color secondaryText = Color(0xFF78838B);

  /// Hairlines and input borders on light.
  static const Color border = Color(0xFFE5E7E5);

  /// Income / positive / on-track on light.
  static const Color income = Color(0xFF34866B);

  /// Expense / negative / over-budget on light.
  static const Color expense = Color(0xFFD66C67);

  /// Near-limit warning on light.
  static const Color warning = Color(0xFFC18B43);

  // Dark tokens (same roles, cool blue-charcoal ground).
  /// Brand blue on dark.
  static const Color primaryDark = Color(0xFF78B5D8);

  /// Soft blue tint on dark.
  static const Color primarySoftDark = Color(0xFF263D4D);

  /// App background on dark.
  static const Color backgroundDark = Color(0xFF101A24);

  /// Surfaces on dark.
  static const Color surfaceDark = Color(0xFF1B2935);

  /// Quiet filled surfaces on dark.
  static const Color secondarySurfaceDark = Color(0xFF243441);

  /// Primary text on dark.
  static const Color primaryTextDark = Color(0xFFEDF2F5);

  /// Secondary text on dark.
  static const Color secondaryTextDark = Color(0xFFA4B1BB);

  /// Hairlines and input borders on dark.
  static const Color borderDark = Color(0xFF30404D);

  /// Income / positive / on-track on dark.
  static const Color incomeDark = Color(0xFF65BD98);

  /// Expense / negative / over-budget on dark.
  static const Color expenseDark = Color(0xFFE7837D);

  /// Near-limit warning on dark.
  static const Color warningDark = Color(0xFFE0B36B);

  /// The income token for the current brightness: [income] in light
  /// mode, [incomeDark] in dark mode.
  static Color incomeOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? incomeDark
      : income;

  static const String fontFamily = 'IBMPlexSansArabic';

  /// Tabular figures for money amounts, so columns of numbers align.
  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const double _inputRadius = 16;
  static const double _dialogRadius = 20;

  static InputDecorationTheme _inputDecorationTheme({
    required Color borderColor,
    required Color focusedColor,
    required Color errorColor,
  }) {
    OutlineInputBorder borderFor(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(_inputRadius),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecorationTheme(
      border: borderFor(borderColor),
      enabledBorder: borderFor(borderColor),
      focusedBorder: borderFor(focusedColor, width: 1.5),
      errorBorder: borderFor(errorColor),
      focusedErrorBorder: borderFor(errorColor, width: 1.5),
      disabledBorder: borderFor(borderColor),
    );
  }

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    fontFamily: fontFamily,
    colorScheme: const ColorScheme.light(
      primary: primary,
      onPrimary: surface,
      primaryContainer: primarySoft,
      onPrimaryContainer: primaryText,
      secondary: warning,
      onSecondary: primaryText,
      error: expense,
      onError: surface,
      surface: surface,
      onSurface: primaryText,
      onSurfaceVariant: secondaryText,
      surfaceContainerHighest: secondarySurface,
      outline: border,
      outlineVariant: border,
    ),
    scaffoldBackgroundColor: background,
    dividerColor: border,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: background,
      foregroundColor: primaryText,
    ),
    inputDecorationTheme: _inputDecorationTheme(
      borderColor: border,
      focusedColor: primary,
      errorColor: expense,
    ),
    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_dialogRadius)),
      ),
      backgroundColor: surface,
      elevation: 6,
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: primarySoft,
      iconTheme: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? primary
              : secondaryText,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => TextStyle(
          color: states.contains(WidgetState.selected)
              ? primary
              : secondaryText,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> states) => states.contains(
            WidgetState.selected,
          )
              ? primarySoft
              : null,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> states) => states.contains(
            WidgetState.selected,
          )
              ? primaryText
              : secondaryText,
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
          ),
        ),
      ),
    ),
    chipTheme: const ChipThemeData(
      selectedColor: primarySoft,
      checkmarkColor: primary,
      side: BorderSide(color: border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_inputRadius)),
      ),
    ),
    filledButtonTheme: const FilledButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(_inputRadius),
            ),
          ),
        ),
      ),
    ),
    outlinedButtonTheme: const OutlinedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(_inputRadius),
            ),
          ),
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: surface,
      contentTextStyle: TextStyle(color: primaryText),
      actionTextColor: primary,
    ),
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    fontFamily: fontFamily,
    colorScheme: const ColorScheme.dark(
      primary: primaryDark,
      onPrimary: backgroundDark,
      primaryContainer: primarySoftDark,
      onPrimaryContainer: primaryTextDark,
      secondary: warningDark,
      onSecondary: backgroundDark,
      error: expenseDark,
      onError: backgroundDark,
      surface: surfaceDark,
      onSurface: primaryTextDark,
      onSurfaceVariant: secondaryTextDark,
      surfaceContainerHighest: secondarySurfaceDark,
      outline: borderDark,
      outlineVariant: borderDark,
    ),
    scaffoldBackgroundColor: backgroundDark,
    dividerColor: borderDark,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: backgroundDark,
      foregroundColor: primaryTextDark,
    ),
    inputDecorationTheme: _inputDecorationTheme(
      borderColor: borderDark,
      focusedColor: primaryDark,
      errorColor: expenseDark,
    ),
    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_dialogRadius)),
      ),
      backgroundColor: surfaceDark,
      // Dark mode is flat: no shadow.
      elevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: primarySoftDark,
      iconTheme: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? primaryDark
              : secondaryTextDark,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => TextStyle(
          color: states.contains(WidgetState.selected)
              ? primaryDark
              : secondaryTextDark,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> states) => states.contains(
            WidgetState.selected,
          )
              ? primarySoftDark
              : null,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> states) => states.contains(
            WidgetState.selected,
          )
              ? primaryTextDark
              : secondaryTextDark,
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
          ),
        ),
      ),
    ),
    chipTheme: const ChipThemeData(
      selectedColor: primarySoftDark,
      checkmarkColor: primaryDark,
      side: BorderSide(color: borderDark),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_inputRadius)),
      ),
    ),
    filledButtonTheme: const FilledButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(_inputRadius),
            ),
          ),
        ),
      ),
    ),
    outlinedButtonTheme: const OutlinedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(_inputRadius),
            ),
          ),
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: surfaceDark,
      contentTextStyle: TextStyle(color: primaryTextDark),
      actionTextColor: primaryDark,
    ),
  );
}
