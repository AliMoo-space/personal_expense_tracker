import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<AppSettings> load() async {
    final languageCode =
        _prefs.getString(AppConstants.prefsLocaleKey) ??
        AppConstants.defaultLanguageCode;
    final themeName = _prefs.getString(AppConstants.prefsThemeKey);
    final currencyCode =
        _prefs.getString(AppConstants.prefsCurrencyKey) ??
        AppConstants.defaultCurrencyCode;
    return AppSettings(
      locale: Locale(languageCode),
      themeMode: _themeModeFromName(themeName),
      currencyCode: currencyCode,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _prefs.setString(
      AppConstants.prefsLocaleKey,
      settings.locale.languageCode,
    );
    await _prefs.setString(
      AppConstants.prefsThemeKey,
      settings.themeMode.name,
    );
    await _prefs.setString(
      AppConstants.prefsCurrencyKey,
      settings.currencyCode,
    );
  }

  ThemeMode _themeModeFromName(String? name) => switch (name) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}
