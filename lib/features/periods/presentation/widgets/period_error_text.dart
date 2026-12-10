import 'package:personal_expense_tracker/l10n/app_localizations.dart';

/// Maps a domain failure code to the localized message shown to the
/// user. Unknown codes fall back to the generic error message.
String periodErrorMessage(AppLocalizations l10n, String code) =>
    switch (code) {
      'period_end_before_start' => l10n.errorPeriodEndBeforeStart,
      'period_overlaps_existing' => l10n.errorPeriodOverlapsExisting,
      'period_new_start_before_previous_end' =>
        l10n.errorPeriodNewStartBeforePreviousEnd,
      'period_already_exists' => l10n.errorPeriodAlreadyExists,
      'period_no_active' => l10n.errorPeriodNoActive,
      'period_not_found' => l10n.errorPeriodNotFound,
      'period_has_transactions' => l10n.errorPeriodHasTransactions,
      'period_name_required' => l10n.errorPeriodNameRequired,
      'period_name_too_long' => l10n.errorPeriodNameTooLong,
      'period_opening_balance_negative' =>
        l10n.errorPeriodOpeningBalanceNegative,
      'period_closed_opening_balance_immutable' =>
        l10n.errorPeriodClosedOpeningBalanceImmutable,
      'amount_too_large' => l10n.errorAmountTooLarge,
      'period_budget_negative' => l10n.errorPeriodBudgetNegative,
      'period_closed_budget_immutable' =>
        l10n.errorPeriodClosedBudgetImmutable,
      'period_close_before_last_transaction' =>
        l10n.errorPeriodCloseBeforeLastTransaction,
      'transaction_no_period_for_date' =>
        l10n.errorTransactionNoPeriodForDate,
      'transaction_amount_invalid' => l10n.errorTransactionAmountInvalid,
      'transaction_title_required' => l10n.errorTransactionTitleRequired,
      'transaction_not_found' => l10n.errorTransactionNotFound,
      'transaction_category_required' =>
        l10n.errorTransactionCategoryRequired,
      'category_name_required' => l10n.errorCategoryNameRequired,
      'category_already_exists' => l10n.errorCategoryAlreadyExists,
      'category_not_found' => l10n.errorCategoryNotFound,
      'category_has_transactions' => l10n.errorCategoryHasTransactions,
      'category_move_target_invalid' =>
        l10n.errorCategoryMoveTargetInvalid,
      'payment_method_name_required' =>
        l10n.errorPaymentMethodNameRequired,
      'payment_method_already_exists' =>
        l10n.errorPaymentMethodAlreadyExists,
      'payment_method_not_found' => l10n.errorPaymentMethodNotFound,
      'budget_limit_invalid' => l10n.errorBudgetLimitInvalid,
      'budget_not_found' => l10n.errorBudgetNotFound,
      'savings_name_required' => l10n.errorSavingsNameRequired,
      'savings_target_invalid' => l10n.errorSavingsTargetInvalid,
      'savings_amount_invalid' => l10n.errorSavingsAmountInvalid,
      'savings_not_found' => l10n.errorSavingsNotFound,
      'savings_insufficient' => l10n.errorSavingsInsufficient,
      'recurring_not_found' => l10n.errorRecurringNotFound,
      'recurring_title_required' => l10n.errorRecurringTitleRequired,
      'recurring_amount_invalid' => l10n.errorRecurringAmountInvalid,
      'recurring_end_before_start' => l10n.errorRecurringEndBeforeStart,
      'recurring_category_required' =>
        l10n.errorRecurringCategoryRequired,
      'backup_invalid' => l10n.errorBackupInvalid,
      'backup_unsupported_version' => l10n.errorBackupVersion,
      'backup_broken_reference' => l10n.errorBackupReference,
      'backup_file_error' => l10n.errorBackupFile,
      _ => l10n.errorGeneric,
    };
