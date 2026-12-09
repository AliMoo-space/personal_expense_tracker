/// App-wide constants. No business logic lives here, only values.
abstract final class AppConstants {
  static const String defaultCurrencyCode = 'EGP';
  static const String defaultLanguageCode = 'ar';
  static const List<String> supportedCurrencyCodes = <String>[
    'EGP',
    'USD',
    'EUR',
    'GBP',
  ];
  static const List<String> supportedLanguageCodes = <String>['ar', 'en'];

  static const String databaseName = 'expense_tracker';
  static const int databaseSchemaVersion = 1;

  // SharedPreferences keys (simple settings only).
  static const String prefsLocaleKey = 'locale';
  static const String prefsThemeKey = 'theme_mode';
  static const String prefsCurrencyKey = 'currency';
  static const String prefsBiometricLockKey = 'biometric_lock';

  /// Current backup file format version. A restore only accepts files
  /// whose `schemaVersion` matches this number.
  static const int backupSchemaVersion = 1;

  static const String backupAppId = 'personal_expense_tracker';
}
