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
      'period_opening_balance_negative' =>
        l10n.errorPeriodOpeningBalanceNegative,
      'transaction_no_period_for_date' =>
        l10n.errorTransactionNoPeriodForDate,
      'transaction_amount_invalid' => l10n.errorTransactionAmountInvalid,
      'transaction_title_required' => l10n.errorTransactionTitleRequired,
      _ => l10n.errorGeneric,
    };
