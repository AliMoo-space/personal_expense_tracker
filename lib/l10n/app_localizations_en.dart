// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Expense Tracker';

  @override
  String get budgetsEmptyBody =>
      'Budgets are tied to your financial periods. Budget management arrives in Phase 4.';

  @override
  String get budgetsEmptyTitle => 'No budgets yet';

  @override
  String get budgetsTitle => 'Budgets';

  @override
  String get currencyNameEGP => 'Egyptian Pound (EGP)';

  @override
  String get currencyNameEUR => 'Euro (EUR)';

  @override
  String get currencyNameGBP => 'British Pound (GBP)';

  @override
  String get currencyNameUSD => 'US Dollar (USD)';

  @override
  String get homeEmptyBody =>
      'Start your first financial period to see your balance, income and expenses here. Period management arrives in Phase 2.';

  @override
  String get homeEmptyTitle => 'No financial period yet';

  @override
  String get homeTitle => 'Home';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get languageEnglish => 'English';

  @override
  String get navBudgets => 'Budgets';

  @override
  String get navHome => 'Home';

  @override
  String get navSettings => 'Settings';

  @override
  String get navStatistics => 'Statistics';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get statisticsEmptyBody =>
      'Charts and reports will appear here once you add transactions. Statistics arrive in Phase 4.';

  @override
  String get statisticsEmptyTitle => 'No data to analyze yet';

  @override
  String get statisticsTitle => 'Statistics';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get transactionsEmptyBody =>
      'Transactions you add will appear here, grouped by date. Adding transactions arrives in Phase 3.';

  @override
  String get transactionsEmptyTitle => 'No transactions yet';

  @override
  String get transactionsTitle => 'Transactions';
}
