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

  /// Read-only refresh without flashing any loading spinner.
  Future<void> refresh() async {
    try {
      final settings = await _repository.load();
      emit(state.copyWith(settings: settings));
    } catch (_) {
      // Keep last known settings if storage read fails transiently.
    }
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

  Future<void> setHideBalance(bool hidden) async {
    final settings = state.settings.copyWith(hideBalance: hidden);
    await _repository.save(settings);
    emit(state.copyWith(settings: settings));
  }

  Future<void> toggleHideBalance() => setHideBalance(!state.hideBalance);

  /// Updates the saved default monthly salary/budget reference. Never
  /// added to Available Balance and never modifies active or archived periods.
  Future<void> setDefaultMonthlyBudget(int budgetMinor) async {
    final settings = state.settings.copyWith(
      defaultMonthlyBudgetMinor: budgetMinor,
    );
    await _repository.save(settings);
    emit(state.copyWith(settings: settings));
  }

  /// Updates the saved default starting opening balance used to initialize
  /// newly created financial periods (manual or automatic). Never modifies
  /// archived periods retroactively.
  Future<void> setDefaultOpeningBalance(int openingBalanceMinor) async {
    final settings = state.settings.copyWith(
      defaultOpeningBalanceMinor: openingBalanceMinor,
    );
    await _repository.save(settings);
    emit(state.copyWith(settings: settings));
  }
}
