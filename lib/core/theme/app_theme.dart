import 'package:material_ui/material_ui.dart';

/// App theme — ledger palette from the frontend-design skill,
/// revised after first real use (Dec 2026): the first palette was
/// too washed-out in light mode and too close to pure black with
/// neon-bright accents in dark mode.
///
/// Light: cleaner paper, white surfaces, and a deeper pine and
/// brass so text and the balance figure have real contrast
/// (pine on paper ≈ 7:1, brass on paper ≈ 3.8:1 — brass is only
/// ever used for the one large balance figure).
///
/// Dark: warm green-charcoal surfaces instead of pure black, with
/// softened pine and brass (muted, never neon) and a warm off-white
/// for text.
///
/// Named tokens (light): `ink` #14211A (text), `paper` #F7F6F0
/// (background), `pine` #0E5A40 (primary, money green), `brass`
/// #966E1F (accent, used sparingly — the balance figure only),
/// `coral` #A94A26 (expenses / over budget), `mist` #DCE0D6
/// (hairlines and quiet surfaces). Dark variants keep the same
/// roles on a warm green-charcoal ground.
///
/// Typography: one family — IBM Plex Sans Arabic (Arabic-first,
/// covers Latin). Money figures use tabular figures so amounts
/// align. Sentence case everywhere; no all-caps labels.
///
/// The palette and font are applied app-wide through this theme;
/// screens use hairlines and spacing, not identical cards.
abstract final class AppTheme {
  /// Deep green-black: text on light.
  static const Color ink = Color(0xFF14211A);

  /// Clean warm paper: background on light.
  static const Color paper = Color(0xFFF7F6F0);

  /// Clean white: surfaces on light.
  static const Color surfaceLight = Color(0xFFFFFFFF);

  /// Money green: primary on light.
  static const Color pine = Color(0xFF0E5A40);

  /// Brass: accent, sparing — the balance figure only.
  static const Color brass = Color(0xFF966E1F);

  /// Expenses / over budget on light.
  static const Color coral = Color(0xFFA94A26);

  /// Hairlines and quiet surfaces (light).
  static const Color mist = Color(0xFFDCE0D6);

  /// Quiet filled surface on light (e.g. selected icon chips).
  static const Color surfaceContainerLight = Color(0xFFEDEBE2);

  /// Muted secondary text on light.
  static const Color mutedLight = Color(0xFF5A6A60);

  /// Pine tint for primary containers on light.
  static const Color pineContainerLight = Color(0xFFDCEDE3);

  // Dark variants (same roles, warm green-charcoal ground).
  static const Color inkDark = Color(0xFF101B15);
  static const Color surfaceDark = Color(0xFF17251D);
  static const Color onSurfaceDark = Color(0xFFE8EEE9);
  static const Color surfaceContainerDark = Color(0xFF223128);
  static const Color mutedDark = Color(0xFF9DADA2);
  static const Color pineDark = Color(0xFF63B184);
  static const Color pineContainerDark = Color(0xFF1E3A2C);
  static const Color onPineContainerDark = Color(0xFF9AD6B2);
  static const Color brassDark = Color(0xFFD2AC59);
  static const Color coralDark = Color(0xFFDE7A52);
  static const Color mistDark = Color(0xFF2B3D32);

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
      primaryContainer: pineContainerLight,
      onPrimaryContainer: pine,
      secondary: brass,
      onSecondary: paper,
      error: coral,
      onError: paper,
      surface: surfaceLight,
      onSurface: ink,
      onSurfaceVariant: mutedLight,
      surfaceContainerHighest: surfaceContainerLight,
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
      primaryContainer: pineContainerDark,
      onPrimaryContainer: onPineContainerDark,
      secondary: brassDark,
      onSecondary: inkDark,
      error: coralDark,
      onError: inkDark,
      surface: surfaceDark,
      onSurface: onSurfaceDark,
      onSurfaceVariant: mutedDark,
      surfaceContainerHighest: surfaceContainerDark,
      outline: mistDark,
      outlineVariant: mistDark,
    ),
    scaffoldBackgroundColor: inkDark,
    dividerColor: mistDark,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: inkDark,
      foregroundColor: onSurfaceDark,
    ),
  );
}
