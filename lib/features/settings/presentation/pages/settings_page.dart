import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';
import '../../../common/widgets/app_snack_bar.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../domain/services/biometric_lock_service.dart';
import '../../../categories/presentation/pages/categories_page.dart';
import '../../../data_management/presentation/pages/data_management_page.dart';
import '../../../payment_methods/presentation/pages/payment_methods_page.dart';
import '../../../recurring/presentation/pages/recurring_page.dart';
import '../../../savings_goals/presentation/pages/savings_goals_page.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

/// Settings screen (Phase 1, fully functional).
///
/// Currency, language and theme are persisted via [SettingsCubit] and take
/// effect immediately. Language switches rebuild the app with the right
/// RTL/LTR direction; currency is display-only and never converts data.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (BuildContext context, SettingsState state) {
          final cubit = context.read<SettingsCubit>();
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: <Widget>[
              _SectionHeader(l10n.settingsCurrency),
              RadioGroup<String>(
                groupValue: state.currencyCode,
                onChanged: (String? value) {
                  if (value != null) cubit.setCurrency(value);
                },
                child: Column(
                  children: <Widget>[
                    for (final code in AppConstants.supportedCurrencyCodes)
                      RadioListTile<String>(
                        title: Text(_currencyLabel(l10n, code)),
                        value: code,
                      ),
                  ],
                ),
              ),
              _SectionHeader(l10n.settingsLanguage),
              RadioGroup<String>(
                groupValue: state.locale.languageCode,
                onChanged: (String? value) {
                  if (value != null) cubit.setLocale(Locale(value));
                },
                child: Column(
                  children: <Widget>[
                    RadioListTile<String>(
                      title: Text(l10n.languageArabic),
                      value: 'ar',
                    ),
                    RadioListTile<String>(
                      title: Text(l10n.languageEnglish),
                      value: 'en',
                    ),
                  ],
                ),
              ),
              _SectionHeader(l10n.settingsTheme),
              RadioGroup<ThemeMode>(
                groupValue: state.themeMode,
                onChanged: (ThemeMode? value) {
                  if (value != null) cubit.setThemeMode(value);
                },
                child: Column(
                  children: <Widget>[
                    RadioListTile<ThemeMode>(
                      title: Text(l10n.themeLight),
                      value: ThemeMode.light,
                    ),
                    RadioListTile<ThemeMode>(
                      title: Text(l10n.themeDark),
                      value: ThemeMode.dark,
                    ),
                    RadioListTile<ThemeMode>(
                      title: Text(l10n.themeSystem),
                      value: ThemeMode.system,
                    ),
                  ],
                ),
              ),
              _SectionHeader(l10n.settingsCategories),
              ListTile(
                leading: Icon(
                  Icons.category_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(l10n.categoriesTitle),
                trailing: Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CategoriesPage(),
                  ),
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.payments_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(l10n.paymentMethodsTitle),
                trailing: Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PaymentMethodsPage(),
                  ),
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.savings_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(l10n.settingsSavingsGoals),
                trailing: Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SavingsGoalsPage(),
                  ),
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.event_repeat_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(l10n.settingsRecurring),
                trailing: Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RecurringPage(),
                  ),
                ),
              ),
              _SectionHeader(l10n.settingsDataManagement),
              ListTile(
                leading: Icon(
                  Icons.backup_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(l10n.dataManagementTitle),
                trailing: Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DataManagementPage(),
                  ),
                ),
              ),
              _SectionHeader(l10n.settingsSecurity),
              SwitchListTile(
                secondary: Icon(
                  Icons.fingerprint,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(l10n.settingsBiometricLock),
                subtitle: Text(l10n.settingsBiometricLockBody),
                value: state.settings.biometricLockEnabled,
                onChanged: (bool value) =>
                    _onBiometricToggle(context, cubit, value, l10n),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _onBiometricToggle(
    BuildContext context,
    SettingsCubit cubit,
    bool enable,
    AppLocalizations l10n,
  ) async {
    if (!enable) {
      await cubit.setBiometricLockEnabled(false);
      return;
    }
    final service = getIt<BiometricLockService>();
    if (!await service.isAvailable()) {
      if (context.mounted) {
        showErrorSnackBar(context, l10n.settingsBiometricUnavailable);
      }
      return;
    }
    final ok = await service.authenticate(reason: l10n.appLockReason);
    if (!ok) return;
    await cubit.setBiometricLockEnabled(true);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsBiometricEnabled)),
      );
    }
  }

  String _currencyLabel(AppLocalizations l10n, String code) => switch (code) {
    'EGP' => l10n.currencyNameEGP,
    'USD' => l10n.currencyNameUSD,
    'EUR' => l10n.currencyNameEUR,
    'GBP' => l10n.currencyNameGBP,
    _ => code,
  };
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
