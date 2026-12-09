import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';

/// User preferences: locale, theme, display currency and the
/// optional biometric app lock.
///
/// The currency is display-only: changing it never converts or rewrites
/// stored transaction amounts.
class AppSettings extends Equatable {
  const AppSettings({
    required this.locale,
    required this.themeMode,
    required this.currencyCode,
    this.biometricLockEnabled = false,
  });

  factory AppSettings.defaults() => const AppSettings(
    locale: Locale(AppConstants.defaultLanguageCode),
    themeMode: ThemeMode.system,
    currencyCode: AppConstants.defaultCurrencyCode,
  );

  final Locale locale;
  final ThemeMode themeMode;
  final String currencyCode;

  /// When true, the app asks for device authentication (biometric,
  /// or device PIN/pattern as fallback) on every launch.
  final bool biometricLockEnabled;

  AppSettings copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    String? currencyCode,
    bool? biometricLockEnabled,
  }) => AppSettings(
    locale: locale ?? this.locale,
    themeMode: themeMode ?? this.themeMode,
    currencyCode: currencyCode ?? this.currencyCode,
    biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
  );

  @override
  List<Object?> get props => <Object?>[
    locale,
    themeMode,
    currencyCode,
    biometricLockEnabled,
  ];
}
