import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/repositories/settings_repository.dart';
import 'settings_state.dart';

/// Owns locale / theme / currency. Persists every change through the
/// [SettingsRepository]; the UI only reads state and calls these methods.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repository) : super(SettingsState.initial());

  final SettingsRepository _repository;

  Future<void> load() async {
    final settings = await _repository.load();
    emit(state.copyWith(settings: settings, isLoading: false));
  }

  Future<void> setLocale(Locale locale) async {
    final settings = state.settings.copyWith(locale: locale);
    await _repository.save(settings);
    emit(state.copyWith(settings: settings));
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    final settings = state.settings.copyWith(themeMode: themeMode);
    await _repository.save(settings);
    emit(state.copyWith(settings: settings));
  }

  Future<void> setCurrency(String currencyCode) async {
    final settings = state.settings.copyWith(currencyCode: currencyCode);
    await _repository.save(settings);
    emit(state.copyWith(settings: settings));
  }

  Future<void> setBiometricLockEnabled(bool enabled) async {
    final settings = state.settings.copyWith(
      biometricLockEnabled: enabled,
    );
    await _repository.save(settings);
    emit(state.copyWith(settings: settings));
  }
}
