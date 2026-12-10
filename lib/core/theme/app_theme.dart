import 'package:material_ui/material_ui.dart';

/// App theme — Modern Fintech Obsidian & Sapphire palette.
///
/// Deep Royal Sapphire is the brand color in light mode, paired with a
/// crisp alabaster canvas (`#F5F7FA`) and pure white elevated surfaces.
/// Dark mode uses a sleek obsidian canvas (`#0B0F17`), elevated charcoal
/// slate surfaces (`#131A26`), and luminous sapphire (`#60A5FA`).
///
/// Semantic colors stay strict across both themes:
/// - Emerald green: **only** for income / positive / on-track values.
/// - Ruby-coral red: **only** for expenses / negative / over-budget values.
/// - Warm amber: **only** for near-limit warning states.
///
/// Typography: IBM Plex Sans Arabic (Arabic-first, full Latin coverage).
/// Money figures always use [tabularFigures] so amounts align cleanly.
abstract final class AppTheme {
  // ── Light tokens ──────────────────────────────────────────────────────────
  /// Brand sapphire on light.
  static const Color primary = Color(0xFF1A56A8);

  /// Deep sapphire anchor (used for hero gradient on light).
  static const Color primaryDeep = Color(0xFF0E3A78);

  /// Crisp soft sapphire tint on light (containers, selected states).
  static const Color primarySoft = Color(0xFFE8F0FC);

  /// Cool alabaster canvas on light so pure white cards stand out cleanly.
  static const Color background = Color(0xFFF5F7FA);

  /// Pure white card & sheet surfaces on light.
  static const Color surface = Color(0xFFFFFFFF);

  /// Subtle cool slate fill for inputs, tracks, and quiet badges on light.
  static const Color secondarySurface = Color(0xFFEEF2F6);

  /// Ink slate primary text on light.
  static const Color primaryText = Color(0xFF0F172A);

  /// Cool muted slate secondary text on light.
  static const Color secondaryText = Color(0xFF5A677A);

  /// Crisp hairline borders on light.
  static const Color border = Color(0xFFE2E8F0);

  /// Income / positive / on-track on light.
  static const Color income = Color(0xFF0D9468);

  /// Soft income pill tint on light.
  static const Color incomeSoft = Color(0xFFE6F7F1);

  /// Expense / negative / over-budget on light.
  static const Color expense = Color(0xFFDC3848);

  /// Soft expense pill tint on light.
  static const Color expenseSoft = Color(0xFFFDECEF);

  /// Near-limit warning on light.
  static const Color warning = Color(0xFFD97706);

  /// Soft warning pill tint on light.
  static const Color warningSoft = Color(0xFFFEF3DC);

  // ── Dark tokens ───────────────────────────────────────────────────────────
  /// Luminous sapphire on dark.
  static const Color primaryDark = Color(0xFF60A5FA);

  /// Rich deep navy anchor (used for hero gradient on dark).
  static const Color primaryDeepDark = Color(0xFF0F223D);

  /// Subtle sapphire tint on dark.
  static const Color primarySoftDark = Color(0xFF172B4A);

  /// Sleek deep obsidian canvas on dark.
  static const Color backgroundDark = Color(0xFF0B0F17);

  /// Elevated charcoal-slate card & sheet surface on dark.
  static const Color surfaceDark = Color(0xFF131A26);

  /// Nested slate fill for inputs, tracks, and quiet pills on dark.
  static const Color secondarySurfaceDark = Color(0xFF1C2536);

  /// Soft crisp off-white primary text on dark.
  static const Color primaryTextDark = Color(0xFFF1F5F9);

  /// Silver-slate secondary text on dark.
  static const Color secondaryTextDark = Color(0xFF94A3B8);

  /// Subtle crisp surface border on dark.
  static const Color borderDark = Color(0xFF243044);

  /// Income / positive / on-track on dark.
  static const Color incomeDark = Color(0xFF34D399);

  /// Soft income pill tint on dark.
  static const Color incomeSoftDark = Color(0xFF0F2D24);

  /// Expense / negative / over-budget on dark.
  static const Color expenseDark = Color(0xFFFB7185);

  /// Soft expense pill tint on dark.
  static const Color expenseSoftDark = Color(0xFF361922);

  /// Near-limit warning on dark.
  static const Color warningDark = Color(0xFFFBBF24);

  /// Soft warning pill tint on dark.
  static const Color warningSoftDark = Color(0xFF352812);

  // ── Brightness-aware semantic helpers ─────────────────────────────────────
  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// The income token for the current brightness.
  static Color incomeOf(BuildContext context) =>
      _isDark(context) ? incomeDark : income;

  /// Soft background tint paired with [incomeOf].
  static Color incomeSoftOf(BuildContext context) =>
      _isDark(context) ? incomeSoftDark : incomeSoft;

  /// Soft background tint paired with `colorScheme.error` (expenses).
  static Color expenseSoftOf(BuildContext context) =>
      _isDark(context) ? expenseSoftDark : expenseSoft;

  /// Soft background tint paired with `colorScheme.secondary` (warning).
  static Color warningSoftOf(BuildContext context) =>
      _isDark(context) ? warningSoftDark : warningSoft;

  /// Rich hero gradient for the primary balance card.
  static LinearGradient heroGradientOf(BuildContext context) => _isDark(context)
      ? const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[Color(0xFF1A355E), primaryDeepDark],
        )
      : const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[primary, primaryDeep],
        );

  /// Unified elevated card decoration: crisp pure surface + subtle hairline
  /// border in both themes, plus a whisper-soft ambient shadow in light mode.
  static BoxDecoration cardDecoration(
    BuildContext context, {
    double radius = 20,
    Color? color,
    Color? borderColor,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return BoxDecoration(
      color: color ?? theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? theme.colorScheme.outlineVariant,
        width: 1,
      ),
      boxShadow: isDark
          ? null
          : <BoxShadow>[
              BoxShadow(
                color: primaryText.withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
    );
  }

  static const String fontFamily = 'IBMPlexSansArabic';

  /// Tabular figures for money amounts, so columns of numbers align.
  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const double _inputRadius = 14;
  static const double _dialogRadius = 22;

  static InputDecorationTheme _inputDecorationTheme({
    required Color fillColor,
    required Color borderColor,
    required Color focusedColor,
    required Color errorColor,
    required Color hintColor,
  }) {
    OutlineInputBorder borderFor(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(_inputRadius),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecorationTheme(
      filled: true,
      fillColor: fillColor,
      hintStyle: TextStyle(color: hintColor),
      border: borderFor(borderColor),
      enabledBorder: borderFor(borderColor),
      focusedBorder: borderFor(focusedColor, width: 1.5),
      errorBorder: borderFor(errorColor),
      focusedErrorBorder: borderFor(errorColor, width: 1.5),
      disabledBorder: borderFor(borderColor.withValues(alpha: 0.6)),
    );
  }

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    fontFamily: fontFamily,
    colorScheme: const ColorScheme.light(
      primary: primary,
      onPrimary: surface,
      primaryContainer: primarySoft,
      onPrimaryContainer: primaryDeep,
      secondary: warning,
      onSecondary: surface,
      error: expense,
      onError: surface,
      surface: surface,
      onSurface: primaryText,
      onSurfaceVariant: secondaryText,
      surfaceContainerHighest: secondarySurface,
      outline: border,
      outlineVariant: border,
      inverseSurface: primaryText,
      onInverseSurface: surface,
    ),
    scaffoldBackgroundColor: background,
    dividerColor: border,
    dividerTheme: const DividerThemeData(
      color: border,
      thickness: 1,
      space: 1,
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: background,
      foregroundColor: primaryText,
      titleTextStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: primaryText,
      ),
    ),
    cardTheme: const CardThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: border),
      ),
    ),
    inputDecorationTheme: _inputDecorationTheme(
      fillColor: surface,
      borderColor: border,
      focusedColor: primary,
      errorColor: expense,
      hintColor: secondaryText,
    ),
    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_dialogRadius)),
      ),
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        side: BorderSide(color: border),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: primarySoft,
      indicatorShape: const StadiumBorder(),
      iconTheme: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected)
              ? primary
              : secondaryText,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? primary
              : secondaryText,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? primary
              : surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? surface
              : secondaryText,
        ),
        side: const WidgetStatePropertyAll(BorderSide(color: border)),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
          ),
        ),
      ),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: surface,
      selectedColor: primarySoft,
      checkmarkColor: primary,
      side: BorderSide(color: border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
          ),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        side: const WidgetStatePropertyAll(BorderSide(color: border)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
          ),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: primaryText,
      contentTextStyle: const TextStyle(
        fontFamily: fontFamily,
        color: surface,
      ),
      actionTextColor: primaryDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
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
      inverseSurface: primaryTextDark,
      onInverseSurface: backgroundDark,
    ),
    scaffoldBackgroundColor: backgroundDark,
    dividerColor: borderDark,
    dividerTheme: const DividerThemeData(
      color: borderDark,
      thickness: 1,
      space: 1,
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: backgroundDark,
      foregroundColor: primaryTextDark,
      titleTextStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: primaryTextDark,
      ),
    ),
    cardTheme: const CardThemeData(
      color: surfaceDark,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: borderDark),
      ),
    ),
    inputDecorationTheme: _inputDecorationTheme(
      fillColor: secondarySurfaceDark,
      borderColor: borderDark,
      focusedColor: primaryDark,
      errorColor: expenseDark,
      hintColor: secondaryTextDark,
    ),
    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_dialogRadius)),
        side: BorderSide(color: borderDark),
      ),
      backgroundColor: surfaceDark,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: surfaceDark,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: surfaceDark,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        side: BorderSide(color: borderDark),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: surfaceDark,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: primarySoftDark,
      indicatorShape: const StadiumBorder(),
      iconTheme: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected)
              ? primaryDark
              : secondaryTextDark,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? primaryDark
              : secondaryTextDark,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? primaryDark
              : surfaceDark,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? backgroundDark
              : secondaryTextDark,
        ),
        side: const WidgetStatePropertyAll(BorderSide(color: borderDark)),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
          ),
        ),
      ),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: surfaceDark,
      selectedColor: primarySoftDark,
      checkmarkColor: primaryDark,
      side: BorderSide(color: borderDark),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
          ),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        side: const WidgetStatePropertyAll(BorderSide(color: borderDark)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
          ),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: secondarySurfaceDark,
      contentTextStyle: const TextStyle(
        fontFamily: fontFamily,
        color: primaryTextDark,
      ),
      actionTextColor: primaryDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: borderDark),
      ),
    ),
  );
}
