// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get actualBalance => 'Actual balance';

  @override
  String get appLockBody => 'Authenticate to see your data.';

  @override
  String get appLockReason => 'Unlock the app to see your expenses';

  @override
  String get appLockRetry => 'Try again';

  @override
  String get appLockTitle => 'App locked';

  @override
  String get appTitle => 'Expense Tracker';

  @override
  String get budgetsAddTitle => 'New budget';

  @override
  String get budgetsDeleteBody => 'This budget will be deleted.';

  @override
  String get budgetsDeleteTitle => 'Delete budget?';

  @override
  String get budgetsDeleted => 'Budget deleted';

  @override
  String get budgetsEditTitle => 'Edit budget';

  @override
  String get budgetsEmptyBody =>
      'Budgets are tied to your financial periods. Start a financial period to create your first budget.';

  @override
  String get budgetsEmptyTitle => 'No budgets yet';

  @override
  String get budgetsHistoryTitle => 'Previous budgets';

  @override
  String get budgetsLimit => 'Limit';

  @override
  String get budgetsNearLimit => 'Near the limit';

  @override
  String get budgetsNoBudgets => 'No budgets for this period yet';

  @override
  String get budgetsNoBudgetsBody =>
      'Add an overall budget or a budget for a category to track your spending.';

  @override
  String get budgetsOnTrack => 'On track';

  @override
  String get budgetsOverLimit => 'Over budget';

  @override
  String get budgetsOverall => 'Overall budget';

  @override
  String get budgetsRemaining => 'Remaining';

  @override
  String get budgetsSaved => 'Budget saved';

  @override
  String get budgetsSpent => 'Spent';

  @override
  String get budgetsTitle => 'Budgets';

  @override
  String get categoriesAddExpense => 'New expense category';

  @override
  String get categoriesAddIncome => 'New income category';

  @override
  String get categoriesAddTitle => 'New category';

  @override
  String get categoriesColor => 'Color';

  @override
  String get categoriesDeleteBody => 'This category will be deleted.';

  @override
  String categoriesDeleteNeedsReplacement(Object count) {
    return 'This category is used by $count transactions, and there is no other category of this type to move them to. Create a replacement category first, then delete this one.';
  }

  @override
  String get categoriesDeleteTitle => 'Delete category?';

  @override
  String categoriesDeleteWithTransactions(Object count) {
    return 'This category is used by $count transactions. Choose a category to move them to.';
  }

  @override
  String get categoriesDeleted => 'Category deleted';

  @override
  String get categoriesEditTitle => 'Edit category';

  @override
  String get categoriesEmptyBody =>
      'Create your first category to organize your spending — for example Food or Transport.';

  @override
  String get categoriesEmptyTitle => 'No categories yet';

  @override
  String get categoriesExpense => 'Expense categories';

  @override
  String get categoriesIcon => 'Icon';

  @override
  String get categoriesIncome => 'Income categories';

  @override
  String get categoriesMoveTo => 'Move transactions to';

  @override
  String get categoriesName => 'Name';

  @override
  String get categoriesSaved => 'Category saved';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String categoriesUsedBy(Object count) {
    return '$count transactions';
  }

  @override
  String get commonAdd => 'Add';

  @override
  String get commonAll => 'All';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonDone => 'Done';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonShare => 'Share';

  @override
  String get currencyNameEGP => 'Egyptian Pound (EGP)';

  @override
  String get currencyNameEUR => 'Euro (EUR)';

  @override
  String get currencyNameGBP => 'British Pound (GBP)';

  @override
  String get currencyNameUSD => 'US Dollar (USD)';

  @override
  String get dataManagementAboutBody =>
      'Personal Expense Tracker — an offline-first app for managing your money. Your data stays on your device only and is never sent to any server.';

  @override
  String get dataManagementAboutTitle => 'About the app';

  @override
  String get dataManagementBackupBody =>
      'A backup is a JSON file with all your data: periods, transactions, categories, budgets, savings goals, recurring transactions, payment methods and settings. Keep it somewhere safe — anyone with the file can read your financial data.';

  @override
  String get dataManagementBackupSaved => 'Backup saved';

  @override
  String get dataManagementBackupShared => 'Share sheet opened';

  @override
  String get dataManagementBackupTitle => 'Backup';

  @override
  String get dataManagementClearAllBody =>
      'This deletes everything: financial periods, transactions, categories, budgets, savings goals and their history, recurring transactions and payment methods. Your settings (currency, language, theme) stay as they are. This cannot be undone.';

  @override
  String get dataManagementClearAllConfirm => 'Delete everything';

  @override
  String get dataManagementClearAllTitle => 'Clear all data';

  @override
  String get dataManagementCleared => 'All data cleared';

  @override
  String get dataManagementDangerTitle => 'Danger zone';

  @override
  String get dataManagementExportBackup => 'Create a backup';

  @override
  String get dataManagementExportCsvTitle => 'CSV export';

  @override
  String get dataManagementExportPeriods => 'Export periods report (CSV)';

  @override
  String get dataManagementExportTransactions => 'Export transactions (CSV)';

  @override
  String get dataManagementExported => 'File saved';

  @override
  String get dataManagementImportBackup => 'Restore a backup';

  @override
  String get dataManagementImportBody =>
      'All your current data will be replaced with the backup\'s data. This cannot be undone after confirming.';

  @override
  String get dataManagementImportDone => 'Backup restored';

  @override
  String dataManagementImportSummary(
      Object date, Object periods, Object transactions) {
    return 'Backup from $date — $periods periods, $transactions transactions.';
  }

  @override
  String get dataManagementImportTitle => 'Restore a backup?';

  @override
  String get dataManagementPrivacyBody =>
      'The app collects no personal data, uses no analytics or tracking, and never logs your amounts. Backup files are private financial data — keep them somewhere safe.';

  @override
  String get dataManagementPrivacyTitle => 'Privacy';

  @override
  String get dataManagementShareBackup => 'Share a backup';

  @override
  String get dataManagementTitle => 'Data management';

  @override
  String dataManagementVersion(Object version) {
    return 'Version $version';
  }

  @override
  String get errorBackupFile => 'Could not access the file.';

  @override
  String get errorBackupInvalid => 'The backup file is not valid.';

  @override
  String get errorBackupReference =>
      'The backup has broken links between its data.';

  @override
  String get errorBackupVersion =>
      'This backup version is not compatible with this app.';

  @override
  String get errorBudgetLimitInvalid => 'The budget limit is not valid';

  @override
  String get errorBudgetNotFound => 'Budget not found';

  @override
  String get errorCategoryAlreadyExists =>
      'A category with this name already exists';

  @override
  String get errorCategoryHasTransactions =>
      'This category is used by transactions. Create a replacement category of the same type and move them to it first.';

  @override
  String get errorCategoryMoveTargetInvalid =>
      'The replacement category is not valid';

  @override
  String get errorCategoryNameRequired => 'A category name is required';

  @override
  String get errorCategoryNotFound => 'Category not found';

  @override
  String get errorGeneric => 'An unexpected error occurred';

  @override
  String get errorPaymentMethodAlreadyExists =>
      'A payment method with this name already exists';

  @override
  String get errorPaymentMethodNameRequired =>
      'A payment method name is required';

  @override
  String get errorPaymentMethodNotFound => 'Payment method not found';

  @override
  String get errorPeriodAlreadyExists => 'A financial period already exists';

  @override
  String get errorPeriodEndBeforeStart =>
      'The end date is before the start date';

  @override
  String get errorPeriodHasTransactions =>
      'This period has transactions and cannot be deleted';

  @override
  String get errorPeriodNameRequired => 'A period name is required';

  @override
  String get errorPeriodNameTooLong =>
      'The period name is too long (120 characters maximum)';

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
  String get errorRecurringAmountInvalid => 'The amount is not valid';

  @override
  String get errorRecurringCategoryRequired => 'Choose a category';

  @override
  String get errorRecurringEndBeforeStart =>
      'The end date is before the start date';

  @override
  String get errorRecurringNotFound => 'Recurring transaction not found';

  @override
  String get errorRecurringTitleRequired => 'A title is required';

  @override
  String get errorSavingsAmountInvalid => 'The amount is not valid';

  @override
  String get errorSavingsInsufficient =>
      'The amount is more than the saved balance';

  @override
  String get errorSavingsNameRequired => 'A goal name is required';

  @override
  String get errorSavingsNotFound => 'Savings goal not found';

  @override
  String get errorSavingsTargetInvalid => 'The target amount is not valid';

  @override
  String get errorTransactionAmountInvalid => 'The amount is not valid';

  @override
  String get errorTransactionCategoryRequired => 'Choose a category';

  @override
  String get errorTransactionNoPeriodForDate =>
      'No financial period covers this date';

  @override
  String get errorTransactionNotFound => 'Transaction not found';

  @override
  String get errorTransactionTitleRequired => 'A title is required';

  @override
  String get homeAddFirstTransaction => 'Add your first transaction';

  @override
  String get homeBudgetTitle => 'Budget';

  @override
  String get homeExpensesByCategory => 'Expenses by category';

  @override
  String get homeExpensesChart => 'Expenses';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeHistoryButton => 'Financial history';

  @override
  String get homeNoExpensesYet => 'No expenses in this period yet';

  @override
  String get homeRecentTransactions => 'Recent transactions';

  @override
  String get homeResetButton => 'Reset financial period';

  @override
  String get homeSavingsTitle => 'Savings';

  @override
  String get homeStartPeriodButton => 'Start your first financial period';

  @override
  String get homeSummaryTitle => 'Money summary';

  @override
  String get homeViewAll => 'View all';

  @override
  String get homeWelcomeBody =>
      'Your money moves in financial periods you start yourself — add your income and expenses, and always know where you stand.';

  @override
  String get homeWelcomeTitle => 'Start tracking your money';

  @override
  String homeZeroTransactionsBody(Object amount) {
    return 'Your opening balance is $amount. Add your first transaction to start tracking this period.';
  }

  @override
  String get homeZeroTransactionsTitle => 'No transactions yet';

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
  String get paymentMethodsAddTitle => 'New payment method';

  @override
  String get paymentMethodsDisabled => 'Disabled';

  @override
  String get paymentMethodsEditTitle => 'Edit payment method';

  @override
  String get paymentMethodsEmptyBody =>
      'Add your first payment method — for example Cash or your bank account.';

  @override
  String get paymentMethodsEmptyTitle => 'No payment methods yet';

  @override
  String get paymentMethodsName => 'Name';

  @override
  String get paymentMethodsSaved => 'Payment method saved';

  @override
  String get paymentMethodsTitle => 'Payment methods';

  @override
  String get paymentMethodsType => 'Type';

  @override
  String get paymentMethodsTypeBank => 'Bank Account';

  @override
  String get paymentMethodsTypeCash => 'Cash';

  @override
  String get paymentMethodsTypeCredit => 'Credit Card';

  @override
  String get paymentMethodsTypeDebit => 'Debit Card';

  @override
  String get paymentMethodsTypeOther => 'Other';

  @override
  String get paymentMethodsTypeWallet => 'Mobile Wallet';

  @override
  String get periodActive => 'Active';

  @override
  String get periodClosed => 'Closed';

  @override
  String get periodDeleteActiveNote =>
      'This is the active period. After deleting it there will be no active period, and Home returns to the welcome screen.';

  @override
  String periodDeleteBlockedBody(Object count) {
    return 'This period has $count transactions. Transactions are never deleted with a period — delete the transactions first or keep the period.';
  }

  @override
  String get periodDeleteBlockedTitle => 'This period cannot be deleted';

  @override
  String get periodDeleteBody =>
      'This period and its budgets will be deleted permanently. This cannot be undone.';

  @override
  String get periodDeleteTitle => 'Delete period?';

  @override
  String get periodDeleted => 'Period deleted';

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
  String get periodRenameTitle => 'Rename period';

  @override
  String get periodRenamed => 'Period renamed';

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
  String get recurringActive => 'Active';

  @override
  String get recurringAddTitle => 'New recurring transaction';

  @override
  String get recurringAmount => 'Amount';

  @override
  String get recurringCategory => 'Category';

  @override
  String get recurringDeleteBody =>
      'This recurring transaction will be deleted. Transactions already created will stay.';

  @override
  String get recurringDeleteTitle => 'Delete recurring transaction?';

  @override
  String get recurringDeleted => 'Recurring transaction deleted';

  @override
  String get recurringEditTitle => 'Edit recurring transaction';

  @override
  String get recurringEmptyBody =>
      'Set up rent, subscriptions or a salary to be recorded automatically when they are due.';

  @override
  String get recurringEmptyTitle => 'No recurring transactions yet';

  @override
  String get recurringEndDate => 'End date (optional)';

  @override
  String get recurringEndDateNone => 'No end date';

  @override
  String get recurringFrequency => 'Repeat';

  @override
  String get recurringFrequencyDaily => 'Daily';

  @override
  String get recurringFrequencyMonthly => 'Monthly';

  @override
  String get recurringFrequencyWeekly => 'Weekly';

  @override
  String get recurringFrequencyYearly => 'Yearly';

  @override
  String recurringGenerated(Object count) {
    return '$count transactions created';
  }

  @override
  String get recurringNeverGenerated => 'Not created yet';

  @override
  String get recurringNextDue => 'Next due';

  @override
  String get recurringNoDue => 'No upcoming date';

  @override
  String get recurringPaymentMethod => 'Payment method';

  @override
  String get recurringSaved => 'Recurring transaction saved';

  @override
  String get recurringStartDate => 'Start date';

  @override
  String get recurringTitle => 'Recurring transactions';

  @override
  String get recurringTitleField => 'Title';

  @override
  String get recurringType => 'Type';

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
  String get savingsAddTitle => 'New savings goal';

  @override
  String get savingsAmount => 'Amount';

  @override
  String get savingsCompleted => 'Completed';

  @override
  String get savingsDeleteBody => 'This goal and its history will be deleted.';

  @override
  String get savingsDeleteTitle => 'Delete savings goal?';

  @override
  String get savingsDeposit => 'Add money';

  @override
  String get savingsDepositTitle => 'Add money to goal';

  @override
  String get savingsEditTitle => 'Edit savings goal';

  @override
  String get savingsEmptyBody =>
      'Create a goal to set money aside for something you want. Saving is not spending — your total balance does not change.';

  @override
  String get savingsEmptyTitle => 'No savings goals yet';

  @override
  String get savingsGoalDeleted => 'Savings goal deleted';

  @override
  String get savingsGoalSaved => 'Savings goal saved';

  @override
  String get savingsInfoBody =>
      'Money you move to a goal is set aside from your balance. It is not counted as an expense, and your total balance does not change.';

  @override
  String get savingsMovementDeposit => 'Deposit';

  @override
  String get savingsMovementWithdraw => 'Withdrawal';

  @override
  String get savingsMovementsEmpty => 'No deposits or withdrawals yet.';

  @override
  String get savingsMovementsTitle => 'History';

  @override
  String get savingsName => 'Goal name';

  @override
  String get savingsNote => 'Note (optional)';

  @override
  String get savingsRemaining => 'Remaining';

  @override
  String get savingsSaved => 'Saved';

  @override
  String get savingsTarget => 'Target amount';

  @override
  String get savingsTargetDate => 'Target date (optional)';

  @override
  String get savingsTargetDateNone => 'No target date';

  @override
  String get savingsTitle => 'Savings goals';

  @override
  String get savingsTotalSaved => 'Total saved';

  @override
  String get savingsWithdraw => 'Withdraw';

  @override
  String get savingsWithdrawTitle => 'Withdraw from goal';

  @override
  String get settingsBiometricEnabled => 'App lock enabled';

  @override
  String get settingsBiometricLock => 'Lock the app with biometrics';

  @override
  String get settingsBiometricLockBody =>
      'Ask for authentication every time the app opens.';

  @override
  String get settingsBiometricUnavailable =>
      'No biometrics or device lock is available on this device.';

  @override
  String get settingsCategories => 'Categories';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsDataManagement => 'Data management';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsPaymentMethods => 'Payment methods';

  @override
  String get settingsRecurring => 'Recurring transactions';

  @override
  String get settingsSavingsGoals => 'Savings goals';

  @override
  String get settingsSecurity => 'Security';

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
  String get statisticsAverageDaily => 'Average daily spending';

  @override
  String get statisticsCompareTitle => 'Compared to the previous period';

  @override
  String get statisticsDaily => 'Daily';

  @override
  String get statisticsEmptyBody =>
      'Charts and reports will appear here once you add transactions.';

  @override
  String get statisticsEmptyTitle => 'No data to analyze yet';

  @override
  String get statisticsIncomeVsExpense => 'Income vs expenses';

  @override
  String get statisticsMonthly => 'Monthly';

  @override
  String get statisticsNoPrevious => 'No previous period to compare with.';

  @override
  String get statisticsNoSavings => 'No savings goals yet.';

  @override
  String get statisticsNoTransactions => 'No transactions in this period.';

  @override
  String get statisticsTitle => 'Statistics';

  @override
  String get statisticsTopCategories => 'Top spending categories';

  @override
  String get statisticsTotalSavings => 'Total savings';

  @override
  String get statisticsWeekly => 'Weekly';

  @override
  String get statisticsYearly => 'Yearly';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get transactionAddCategory => 'New category';

  @override
  String get transactionAddTitle => 'Add transaction';

  @override
  String get transactionAmount => 'Amount';

  @override
  String get transactionCategory => 'Category';

  @override
  String get transactionDate => 'Date';

  @override
  String get transactionDescription => 'Description (optional)';

  @override
  String get transactionDetailsTitle => 'Transaction details';

  @override
  String get transactionEditTitle => 'Edit transaction';

  @override
  String get transactionNotes => 'Notes (optional)';

  @override
  String get transactionPaymentMethod => 'Payment method';

  @override
  String get transactionPaymentMethodNone => 'Not set';

  @override
  String get transactionTime => 'Time (optional)';

  @override
  String get transactionTimeNone => 'Not set';

  @override
  String get transactionTitleField => 'Title';

  @override
  String get transactionType => 'Type';

  @override
  String get transactionUnknownCategory => 'Unknown category';

  @override
  String get transactionsClearFilters => 'Clear filters';

  @override
  String get transactionsClosedPeriodWarning =>
      'This date is inside a closed period. The transaction is kept in that period and the period stays closed.';

  @override
  String get transactionsDeleteBody =>
      'This transaction will be permanently deleted.';

  @override
  String get transactionsDeleteTitle => 'Delete transaction?';

  @override
  String get transactionsDeleted => 'Transaction deleted';

  @override
  String get transactionsEmptyBody =>
      'Transactions you add will appear here, grouped by date.';

  @override
  String get transactionsEmptyTitle => 'No transactions yet';

  @override
  String get transactionsFilterAllPeriods => 'All periods';

  @override
  String get transactionsFilterCategory => 'Category';

  @override
  String get transactionsFilterDateFrom => 'From';

  @override
  String get transactionsFilterDateTo => 'To';

  @override
  String get transactionsFilterExpense => 'Expense';

  @override
  String get transactionsFilterIncome => 'Income';

  @override
  String get transactionsFilterPaymentMethod => 'Payment method';

  @override
  String get transactionsFilterPeriod => 'Period';

  @override
  String get transactionsFilterType => 'Type';

  @override
  String get transactionsNoPeriod =>
      'You need a financial period before adding transactions.';

  @override
  String get transactionsNoResults => 'No transactions match these filters';

  @override
  String get transactionsSaved => 'Transaction saved';

  @override
  String get transactionsSearchHint => 'Search by title or description';

  @override
  String get transactionsSort => 'Sort';

  @override
  String get transactionsSortAmountAsc => 'Lowest amount';

  @override
  String get transactionsSortAmountDesc => 'Highest amount';

  @override
  String get transactionsSortDateAsc => 'Oldest first';

  @override
  String get transactionsSortDateDesc => 'Newest first';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get transactionsUpdated => 'Transaction updated';
}
