import 'package:equatable/equatable.dart';

import 'financial_period.dart';

/// Income, expenses and net movement of one financial period.
///
/// All amounts are minor units. [netMinor] is the period's own movement
/// only — it starts at 0 for every new period and never includes the
/// carried-over opening balance. The real, accumulated balance at the
/// end of the period is [closingBalanceMinor].
class PeriodSummary extends Equatable {
  const PeriodSummary({
    required this.period,
    required this.totalIncomeMinor,
    required this.totalExpenseMinor,
    required this.transactionCount,
  });

  final FinancialPeriod period;
  final int totalIncomeMinor;
  final int totalExpenseMinor;
  final int transactionCount;

  /// Income minus expenses for this period only.
  int get netMinor => totalIncomeMinor - totalExpenseMinor;

  /// Opening balance + net movement: the real balance when the period
  /// ends (or right now, while it is still active).
  int get closingBalanceMinor => period.openingBalanceMinor + netMinor;

  @override
  List<Object?> get props => <Object?>[
    period,
    totalIncomeMinor,
    totalExpenseMinor,
    transactionCount,
  ];
}
