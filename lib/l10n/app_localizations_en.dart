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
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSave => 'Save';

  @override
  String get currencyNameEGP => 'Egyptian Pound (EGP)';

  @override
  String get currencyNameEUR => 'Euro (EUR)';

  @override
  String get currencyNameGBP => 'British Pound (GBP)';

  @override
  String get currencyNameUSD => 'US Dollar (USD)';

  @override
  String get errorGeneric => 'An unexpected error occurred';

  @override
  String get errorPeriodAlreadyExists => 'A financial period already exists';

  @override
  String get errorPeriodEndBeforeStart =>
      'The end date is before the start date';

  @override
  String get errorPeriodNewStartBeforePreviousEnd =>
      'The new period must start after the previous period ends';

  @override
  String get errorPeriodNoActive => 'There is no active financial period';

  @override
  String get errorPeriodNotFound => 'Financial period not found';

  @override
  String get errorPeriodOpeningBalanceNegative =>
      'The opening balance cannot be negative';

  @override
  String get errorPeriodOverlapsExisting =>
      'The new period overlaps an existing period';

  @override
  String get errorTransactionAmountInvalid => 'The amount is not valid';

  @override
  String get errorTransactionNoPeriodForDate =>
      'No financial period covers this date';

  @override
  String get errorTransactionTitleRequired => 'A title is required';

  @override
  String get homeEmptyBody =>
      'Start your first financial period to see your balance, income and expenses here.';

  @override
  String get homeEmptyTitle => 'No financial period yet';

  @override
  String get homeHistoryButton => 'Financial history';

  @override
  String get homeResetButton => 'Reset financial period';

  @override
  String get homeStartPeriodButton => 'Start your first financial period';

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
  String get periodActive => 'Active';

  @override
  String get periodClosed => 'Closed';

  @override
  String get periodEndDate => 'End date';

  @override
  String get periodExpense => 'Expenses';

  @override
  String get periodHistoryTitle => 'Financial history';

  @override
  String get periodIncome => 'Income';

  @override
  String get periodName => 'Period name';

  @override
  String get periodNet => 'Period net';

  @override
  String get periodNotes => 'Notes (optional)';

  @override
  String get periodOpenEnded => 'Open-ended';

  @override
  String get periodOpeningBalance => 'Opening balance';

  @override
  String get periodStartDate => 'Start date';

  @override
  String get periodTransactionCount => 'Transactions';

  @override
  String get periodsEmptyBody =>
      'No financial periods yet. Start your first period.';

  @override
  String get periodsEmptyTitle => 'No financial periods';

  @override
  String get periodsTitle => 'Financial periods';

  @override
  String get resetConfirm => 'Confirm reset';

  @override
  String get resetDone => 'The period was closed and a new one started';

  @override
  String get resetImpactNewNet => 'New period net';

  @override
  String get resetImpactNewOpening => 'New period opening balance';

  @override
  String get resetImpactPreviousClosing => 'Current period closing balance';

  @override
  String get resetImpactPreviousEnd => 'Current period closing date';

  @override
  String get resetImpactTitle => 'Reset impact';

  @override
  String get resetImpactTotalUnchanged => 'Total balance does not change';

  @override
  String get resetNewEndDate => 'New period end date (optional)';

  @override
  String get resetNewStartDate => 'New period start date';

  @override
  String get resetOpeningAdjustment => 'Opening adjustment (optional)';

  @override
  String get resetPeriodBody =>
      'The current period will be closed and a new one started. No transaction will be deleted and your total balance will not change.';

  @override
  String get resetPeriodTitle => 'Reset financial period';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get startFirstPeriodBody =>
      'Pick the start date of your first financial period and its opening balance. You can start a new period on any date later.';

  @override
  String get startFirstPeriodTitle => 'Start your first financial period';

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
  String get totalBalance => 'Total balance';

  @override
  String get transactionsEmptyBody =>
      'Transactions you add will appear here, grouped by date. Adding transactions arrives in Phase 3.';

  @override
  String get transactionsEmptyTitle => 'No transactions yet';

  @override
  String get transactionsTitle => 'Transactions';
}
