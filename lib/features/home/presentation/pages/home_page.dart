import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/services/budget_math.dart';
import '../../../../domain/services/transaction_stats.dart';
import '../../../budgets/presentation/cubit/budgets_cubit.dart';
import '../../../budgets/presentation/cubit/budgets_state.dart';
import '../../../categories/presentation/cubit/categories_cubit.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../common/widgets/ledger_section.dart';
import '../../../periods/presentation/cubit/periods_cubit.dart';
import '../../../periods/presentation/cubit/periods_state.dart';
import '../../../periods/presentation/pages/periods_page.dart';
import '../../../periods/presentation/pages/reset_period_page.dart';
import '../../../periods/presentation/pages/start_first_period_page.dart';
import '../../../savings_goals/presentation/cubit/savings_goals_cubit.dart';
import '../../../savings_goals/presentation/cubit/savings_goals_state.dart';
import '../../../savings_goals/presentation/pages/savings_goals_page.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../transactions/presentation/cubit/transactions_cubit.dart';
import '../../../transactions/presentation/pages/add_edit_transaction_page.dart';
import '../../../transactions/presentation/widgets/transaction_tile.dart';
import '../../../transactions/presentation/pages/transaction_details_page.dart';

/// Home dashboard (Phase 3, restyled in Phase 7, redesigned after
/// first real use in Dec 2026).
///
/// Every number depends on the currently active financial period:
/// total real balance (never zeroed by a reset), the period's income,
/// expenses and net movement, a chart of the period's expenses, the
/// expenses by category, and the most recent transactions — all from
/// real data, updating automatically after any add/edit/delete. The
/// budget summary (Phase 4) shows the active period's overall budget
/// when one exists, and stays hidden otherwise.
///
/// First run (no period yet) shows a designed welcome with one line
/// explaining the idea and a large button to start the first period.
/// A period with no transactions yet shows a designed zero state
/// (opening balance visible, invitation to add the first
/// transaction) instead of an empty chart and list.
///
/// Layout follows the frontend-design direction: the balance is the
/// one big figure (brass, tabular figures); sections are separated by
/// hairlines and spacing, not identical cards.
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.onViewAllTransactions, this.onViewBudgets});

  /// Switches the shell to the Transactions tab.
  final VoidCallback? onViewAllTransactions;

  /// Switches the shell to the Budgets tab.
  final VoidCallback? onViewBudgets;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final dateFormat = DateFormat.yMMMd(locale);
    final currencyCode = context
        .watch<SettingsCubit>()
        .state
        .currencyCode;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeTitle)),
      body: BlocBuilder<PeriodsCubit, PeriodsState>(
        builder: (BuildContext context, PeriodsState state) {
          final txCubit = context.watch<TransactionsCubit>();
          if (state.isLoading || txCubit.state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final overview = state.overview;
          final active = overview.activePeriod;
          final summary = overview.activeSummary;
          if (active == null || summary == null) {
            return EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: l10n.homeWelcomeTitle,
              body: l10n.homeWelcomeBody,
              action: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const StartFirstPeriodPage(),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_outlined),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(l10n.homeStartPeriodButton),
                ),
              ),
            );
          }
          final categories = context
              .watch<CategoriesCubit>()
              .state
              .categories;
          final periodTx = txCubit.transactionsForPeriod(active.id);
          final bars = txCubit.expenseBarsForPeriod(
            active.id,
            active.startDate,
            active.endDate,
          );
          final byCategory = TransactionStats.expenseByCategory(
            periodTx,
            categories,
          );
          final recent = txCubit.recentForPeriod(active.id);
          final hasExpenses = bars.any((b) => b.totalMinor > 0);
          final range = active.endDate == null
              ? '${dateFormat.format(active.startDate)} — '
                    '${l10n.periodOpenEnded}'
              : '${dateFormat.format(active.startDate)} — '
                    '${dateFormat.format(active.endDate!)}';
          final brass = Theme.of(context).colorScheme.secondary;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.totalBalance,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Money.format(
                      overview.totalBalanceMinor,
                      currencyCode: currencyCode,
                    ),
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: brass,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    active.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(range),
                  const SizedBox(height: 12),
                  _AmountRow(
                    label: l10n.periodOpeningBalance,
                    minor: summary.period.openingBalanceMinor,
                    currencyCode: currencyCode,
                  ),
                  _AmountRow(
                    label: l10n.periodIncome,
                    minor: summary.totalIncomeMinor,
                    currencyCode: currencyCode,
                  ),
                  _AmountRow(
                    label: l10n.periodExpense,
                    minor: summary.totalExpenseMinor,
                    currencyCode: currencyCode,
                  ),
                  const Divider(),
                  _AmountRow(
                    label: l10n.periodNet,
                    minor: summary.netMinor,
                    currencyCode: currencyCode,
                    bold: true,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.periodTransactionCount}: '
                    '${summary.transactionCount}',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),
              BlocBuilder<BudgetsCubit, BudgetsState>(
                builder: (BuildContext context, BudgetsState budgetsState) {
                  final overall = budgetsState.overallProgress;
                  if (overall == null ||
                      overall.budget.periodId != active.id) {
                    return const SizedBox.shrink();
                  }
                  final percent = (overall.usageRatio * 100).round();
                  final color = switch (overall.status) {
                    BudgetStatus.overLimit =>
                      Theme.of(context).colorScheme.error,
                    BudgetStatus.nearLimit => brass,
                    BudgetStatus.onTrack =>
                      Theme.of(context).colorScheme.primary,
                  };
                  return Column(
                    children: <Widget>[
                      InkWell(
                        onTap: onViewBudgets,
                        child: LedgerSection(
                          title: l10n.homeBudgetTitle,
                          trailing: Text(
                            '$percent%',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: color,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              LinearProgressIndicator(
                                value: overall.usageRatio.clamp(0.0, 1.0),
                                backgroundColor: color.withValues(alpha: 0.15),
                                color: color,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    '${l10n.budgetsSpent}: '
                                    '${Money.format(overall.spentMinor, currencyCode: currencyCode)}',
                                  ),
                                  Text(
                                    '${l10n.budgetsRemaining}: '
                                    '${Money.format(overall.remainingMinor, currencyCode: currencyCode)}',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                },
              ),
              BlocBuilder<SavingsGoalsCubit, SavingsGoalsState>(
                builder:
                    (BuildContext context, SavingsGoalsState savingsState) {
                      if (savingsState.goals.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      final pine = Theme.of(
                        context,
                      ).colorScheme.primary;
                      return Column(
                        children: <Widget>[
                          InkWell(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const SavingsGoalsPage(),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: <Widget>[
                                  Icon(Icons.savings_outlined, color: pine),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      l10n.homeSavingsTitle,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                  ),
                                  Text(
                                    Money.format(
                                      savingsState.totalSavedMinor,
                                      currencyCode: currencyCode,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: pine,
                                          fontFeatures:
                                              AppTheme.tabularFigures,
                                        ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Divider(height: 1),
                          const SizedBox(height: 16),
                        ],
                      );
                    },
              ),
              if (periodTx.isEmpty)
                _ZeroTransactions(
                  openingBalanceMinor: summary.period.openingBalanceMinor,
                  currencyCode: currencyCode,
                )
              else ...<Widget>[
                LedgerSection(
                  title: l10n.homeExpensesChart,
                  child: !hasExpenses
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text(l10n.homeNoExpensesYet),
                          ),
                        )
                      : SizedBox(
                          height: 180,
                          child: _ExpensesChart(
                            bars: bars,
                            currencyCode: currencyCode,
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                if (byCategory.isNotEmpty)
                  LedgerSection(
                    title: l10n.homeExpensesByCategory,
                    child: Column(
                      children: <Widget>[
                        for (final entry in byCategory)
                          _CategoryExpenseRow(
                            entry: entry,
                            currencyCode: currencyCode,
                          ),
                      ],
                    ),
                  ),
                if (byCategory.isNotEmpty) const SizedBox(height: 16),
                LedgerSection(
                  title: l10n.homeRecentTransactions,
                  trailing: TextButton(
                    onPressed: onViewAllTransactions,
                    child: Text(l10n.homeViewAll),
                  ),
                  child: Column(
                    children: <Widget>[
                      for (final transaction in recent)
                        TransactionTile(
                          transaction: transaction,
                          category: categories
                              .where(
                                (c) => c.id == transaction.categoryId,
                              )
                              .firstOrNull,
                          paymentMethod: null,
                          currencyCode: currencyCode,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => TransactionDetailsPage(
                                transaction: transaction,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ResetPeriodPage(),
                  ),
                ),
                icon: const Icon(Icons.restart_alt_outlined),
                label: Text(l10n.homeResetButton),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PeriodsPage(),
                  ),
                ),
                icon: const Icon(Icons.history_outlined),
                label: Text(l10n.homeHistoryButton),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Designed zero state for a period that has no transactions yet:
/// the opening balance is shown in the period summary above, and
/// this block invites the user to add the first transaction instead
/// of leaving an empty chart and an empty list.
class _ZeroTransactions extends StatelessWidget {
  const _ZeroTransactions({
    required this.openingBalanceMinor,
    required this.currencyCode,
  });

  final int openingBalanceMinor;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.receipt_long_outlined,
            size: 56,
            color: theme.colorScheme.primary.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.homeZeroTransactionsTitle,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.homeZeroTransactionsBody(
              Money.format(openingBalanceMinor, currencyCode: currencyCode),
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AddEditTransactionPage(),
              ),
            ),
            icon: const Icon(Icons.add),
            label: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(l10n.homeAddFirstTransaction),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.minor,
    required this.currencyCode,
    this.bold = false,
  });

  final String label;
  final int minor;
  final String currencyCode;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(child: Text(label, style: style)),
          Text(
            Money.format(minor, currencyCode: currencyCode),
            style: style?.copyWith(fontFeatures: AppTheme.tabularFigures),
          ),
        ],
      ),
    );
  }
}

class _ExpensesChart extends StatelessWidget {
  const _ExpensesChart({required this.bars, required this.currencyCode});

  final List<ExpenseBarPoint> bars;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return BarChart(
      BarChartData(
        barGroups: <BarChartGroupData>[
          for (var i = 0; i < bars.length; i++)
            BarChartGroupData(
              x: i,
              barRods: <BarChartRodData>[
                BarChartRodData(
                  toY: Money.toMajor(bars[i].totalMinor),
                  color: color,
                  width: 12,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            ),
        ],
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, TitleMeta meta) {
                final index = value.toInt();
                if (index < 0 || index >= bars.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    bars[index].label,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                );
              },
            ),
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem:
                (
                  BarChartGroupData group,
                  int groupIndex,
                  BarChartRodData rod,
                  int rodIndex,
                ) => BarTooltipItem(
                  Money.format(bars[groupIndex].totalMinor,
                      currencyCode: currencyCode),
                  TextStyle(
                    color: Theme.of(context).colorScheme.onInverseSurface,
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

class _CategoryExpenseRow extends StatelessWidget {
  const _CategoryExpenseRow({required this.entry, required this.currencyCode});

  final CategoryExpense entry;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final color = Color(entry.category.color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                CategoryIcons.fromName(entry.category.icon),
                color: color,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(entry.category.name)),
              Text(
                Money.format(entry.totalMinor, currencyCode: currencyCode),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              Text('${(entry.share * 100).round()}%'),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: entry.share,
            backgroundColor: color.withValues(alpha: 0.15),
            color: color,
          ),
        ],
      ),
    );
  }
}
