import '../entities/app_settings.dart';

/// Abstract settings store. Implemented with SharedPreferences
/// (simple settings only); financial data lives in Drift.
abstract class SettingsRepository {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}
