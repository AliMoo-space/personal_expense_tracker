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
  String get categoriesAddTitle => 'New category';

  @override
  String get categoriesColor => 'Color';

  @override
  String get categoriesDeleteBody => 'This category will be deleted.';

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
      'Categories will appear here once they are seeded.';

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
  String get currencyNameEGP => 'Egyptian Pound (EGP)';

  @override
  String get currencyNameEUR => 'Euro (EUR)';

  @override
  String get currencyNameGBP => 'British Pound (GBP)';

  @override
  String get currencyNameUSD => 'US Dollar (USD)';

  @override
  String get errorBudgetLimitInvalid => 'The budget limit is not valid';

  @override
  String get errorBudgetNotFound => 'Budget not found';

  @override
  String get errorCategoryAlreadyExists =>
      'A category with this name already exists';

  @override
  String get errorCategoryHasTransactions =>
      'This category is used by transactions. Move them to another category first.';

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
  String get errorTransactionCategoryRequired => 'Choose a category';

  @override
  String get errorTransactionNoPeriodForDate =>
      'No financial period covers this date';

  @override
  String get errorTransactionNotFound => 'Transaction not found';

  @override
  String get errorTransactionTitleRequired => 'A title is required';

  @override
  String get homeBudgetTitle => 'Budget';

  @override
  String get homeEmptyBody =>
      'Start your first financial period to see your balance, income and expenses here.';

  @override
  String get homeEmptyTitle => 'No financial period yet';

  @override
  String get homeExpensesByCategory => 'Expenses by category';

  @override
  String get homeExpensesChart => 'Expenses';

  @override
  String get homeHistoryButton => 'Financial history';

  @override
  String get homeNoExpensesYet => 'No expenses in this period yet';

  @override
  String get homeNoTransactionsYet => 'No transactions in this period yet';

  @override
  String get homeRecentTransactions => 'Recent transactions';

  @override
  String get homeResetButton => 'Reset financial period';

  @override
  String get homeStartPeriodButton => 'Start your first financial period';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeViewAll => 'View all';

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
      'Payment methods will appear here once they are seeded.';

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
  String get settingsCategories => 'Categories';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsPaymentMethods => 'Payment methods';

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
  String get totalBalance => 'Total balance';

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
