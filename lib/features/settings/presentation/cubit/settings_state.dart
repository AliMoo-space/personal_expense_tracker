import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/entities/app_settings.dart';

class SettingsState extends Equatable {
  const SettingsState({required this.settings, this.isLoading = false});

  factory SettingsState.initial() =>
      SettingsState(settings: AppSettings.defaults(), isLoading: true);

  final AppSettings settings;
  final bool isLoading;

  Locale get locale => settings.locale;
  ThemeMode get themeMode => settings.themeMode;
  String get currencyCode => settings.currencyCode;
  bool get hideBalance => settings.hideBalance;
  int get defaultMonthlyBudgetMinor => settings.defaultMonthlyBudgetMinor;
  int get defaultOpeningBalanceMinor => settings.defaultOpeningBalanceMinor;

  SettingsState copyWith({AppSettings? settings, bool? isLoading}) =>
      SettingsState(
        settings: settings ?? this.settings,
        isLoading: isLoading ?? this.isLoading,
      );

  @override
  List<Object?> get props => <Object?>[settings, isLoading];
}
