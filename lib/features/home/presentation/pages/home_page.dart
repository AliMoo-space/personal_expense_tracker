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
import '../../../transactions/presentation/widgets/transaction_tile.dart';
import '../../../transactions/presentation/pages/transaction_details_page.dart';

/// Home dashboard (Phase 3).
///
/// Every number depends on the currently active financial period:
/// total real balance (never zeroed by a reset), the period's income,
/// expenses and net movement, a chart of the period's expenses, the
/// expenses by category, and the most recent transactions — all from
/// real data, updating automatically after any add/edit/delete. The
/// budget summary (Phase 4) shows the active period's overall budget
/// when one exists, and stays hidden otherwise.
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
            return Column(
              children: <Widget>[
                Expanded(
                  child: EmptyState(
                    icon: Icons.account_balance_wallet_outlined,
                    title: l10n.homeEmptyTitle,
                    body: l10n.homeEmptyBody,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const StartFirstPeriodPage(),
                      ),
                    ),
                    child: Text(l10n.homeStartPeriodButton),
                  ),
                ),
              ],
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
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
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
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        active.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(range),
                      const SizedBox(height: 12),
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
                ),
              ),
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
                    BudgetStatus.nearLimit => Colors.orange,
                    BudgetStatus.onTrack =>
                      Theme.of(context).colorScheme.primary,
                  };
                  return Card(
                    child: InkWell(
                      onTap: onViewBudgets,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  l10n.homeBudgetTitle,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                Text('$percent%'),
                              ],
                            ),
                            const SizedBox(height: 8),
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
                  );
                },
              ),
              const SizedBox(height: 16),
              BlocBuilder<SavingsGoalsCubit, SavingsGoalsState>(
                builder:
                    (BuildContext context, SavingsGoalsState savingsState) {
                      if (savingsState.goals.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      final pine = Theme.of(
                        context,
                      ).colorScheme.primary;
                      return InkWell(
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
                      );
                    },
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.homeExpensesChart,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      if (!hasExpenses)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text(l10n.homeNoExpensesYet),
                          ),
                        )
                      else
                        SizedBox(
                          height: 180,
                          child: _ExpensesChart(
                            bars: bars,
                            currencyCode: currencyCode,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (byCategory.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.homeExpensesByCategory,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        for (final entry in byCategory)
                          _CategoryExpenseRow(
                            entry: entry,
                            currencyCode: currencyCode,
                          ),
                      ],
                    ),
                  ),
                ),
              if (byCategory.isNotEmpty) const SizedBox(height: 16),
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            l10n.homeRecentTransactions,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (recent.isNotEmpty)
                            TextButton(
                              onPressed: onViewAllTransactions,
                              child: Text(l10n.homeViewAll),
                            ),
                        ],
                      ),
                    ),
                    if (recent.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Text(l10n.homeNoTransactionsYet),
                      )
                    else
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
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              const SizedBox(height: 16),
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
          Text(label, style: style),
          Text(
            Money.format(minor, currencyCode: currencyCode),
            style: style,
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
