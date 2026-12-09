import 'package:material_ui/material_ui.dart';

/// App theme — ledger palette from the frontend-design skill.
///
/// Named tokens (light): `ink` #12261F (text), `paper` #F5F4EE
/// (background), `pine` #14634A (primary, money green), `brass`
/// #C19A3D (accent, used sparingly — the balance figure), `coral`
/// #C4552D (expenses / over budget), `mist` #E3E7E0 (hairlines and
/// quiet surfaces). Dark variants keep the same roles on a deep
/// green-black ground.
///
/// Typography: one family — IBM Plex Sans Arabic (Arabic-first,
/// covers Latin). Money figures use tabular figures so amounts
/// align. Sentence case everywhere; no all-caps labels.
///
/// The palette and font are applied app-wide through this theme;
/// the hairline-and-spacing layout (no identical card kit) is
/// applied on the Phase 5 screens first — a full restyle of the
/// older screens is a later, separate UI review.
abstract final class AppTheme {
  /// Deep green-black: text on light, background on dark.
  static const Color ink = Color(0xFF12261F);

  /// Warm paper: background on light, text on dark.
  static const Color paper = Color(0xFFF5F4EE);

  /// Money green: primary.
  static const Color pine = Color(0xFF14634A);

  /// Brass: accent, sparing — the balance figure.
  static const Color brass = Color(0xFFC19A3D);

  /// Expenses / over budget.
  static const Color coral = Color(0xFFC4552D);

  /// Hairlines and quiet surfaces (light).
  static const Color mist = Color(0xFFE3E7E0);

  // Dark variants (same roles, deep green-black ground).
  static const Color inkDark = Color(0xFF0E1A15);
  static const Color surfaceDark = Color(0xFF16241D);
  static const Color pineDark = Color(0xFF3E9B77);
  static const Color brassDark = Color(0xFFD4AF5A);
  static const Color coralDark = Color(0xFFE0704F);
  static const Color mistDark = Color(0xFF2A3A32);

  static const String fontFamily = 'IBMPlexSansArabic';

  /// Tabular figures for money amounts, so columns of numbers align.
  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    fontFamily: fontFamily,
    colorScheme: const ColorScheme.light(
      primary: pine,
      onPrimary: paper,
      secondary: brass,
      onSecondary: ink,
      error: coral,
      onError: paper,
      surface: paper,
      onSurface: ink,
      outline: mist,
      outlineVariant: mist,
    ),
    scaffoldBackgroundColor: paper,
    dividerColor: mist,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: paper,
      foregroundColor: ink,
    ),
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    fontFamily: fontFamily,
    colorScheme: const ColorScheme.dark(
      primary: pineDark,
      onPrimary: inkDark,
      secondary: brassDark,
      onSecondary: inkDark,
      error: coralDark,
      onError: inkDark,
      surface: surfaceDark,
      onSurface: paper,
      outline: mistDark,
      outlineVariant: mistDark,
    ),
    scaffoldBackgroundColor: inkDark,
    dividerColor: mistDark,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: inkDark,
      foregroundColor: paper,
    ),
  );
}
