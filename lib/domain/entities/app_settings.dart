import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';

/// User preferences: locale, theme and display currency.
///
/// The currency is display-only: changing it never converts or rewrites
/// stored transaction amounts.
class AppSettings extends Equatable {
  const AppSettings({
    required this.locale,
    required this.themeMode,
    required this.currencyCode,
  });

  factory AppSettings.defaults() => const AppSettings(
    locale: Locale(AppConstants.defaultLanguageCode),
    themeMode: ThemeMode.system,
    currencyCode: AppConstants.defaultCurrencyCode,
  );

  final Locale locale;
  final ThemeMode themeMode;
  final String currencyCode;

  AppSettings copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    String? currencyCode,
  }) => AppSettings(
    locale: locale ?? this.locale,
    themeMode: themeMode ?? this.themeMode,
    currencyCode: currencyCode ?? this.currencyCode,
  );

  @override
  List<Object?> get props => <Object?>[locale, themeMode, currencyCode];
}
