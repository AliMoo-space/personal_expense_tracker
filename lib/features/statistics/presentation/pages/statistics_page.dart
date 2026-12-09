import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/services/finance_statistics.dart';
import '../../../../domain/services/transaction_stats.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/statistics_cubit.dart';
import '../cubit/statistics_state.dart';

/// Statistics & reports (Phase 4).
///
/// Everything is computed from the real transactions of the selected
/// financial period: a time series (daily / weekly / monthly /
/// yearly) of income vs. expenses, spending by category, a comparison
/// with the previous period, top spending categories, the average
/// daily spending, and the total amount saved across savings goals
/// (0 while there are no goals — goals themselves arrive in Phase 5).
/// Switching the period or the granularity recomputes every number.
class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final currencyCode = context.watch<SettingsCubit>().state.currencyCode;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.statisticsTitle)),
      body: BlocBuilder<StatisticsCubit, StatisticsState>(
        builder: (BuildContext context, StatisticsState state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.periods.isEmpty || state.selectedPeriod == null) {
            return EmptyState(
              icon: Icons.bar_chart_outlined,
              title: l10n.statisticsEmptyTitle,
              body: l10n.statisticsEmptyBody,
            );
          }
          final period = state.selectedPeriod!;
          final summary = state.summary;
          final now = DateTime.now();
          final end = period.endDate ?? now;
          final effectiveEnd = end.isAfter(now) ? now : end;
          final buckets = FinanceStatistics.bucketTransactions(
            transactions: state.transactions,
            start: period.startDate,
            end: effectiveEnd,
            granularity: state.granularity,
            locale: locale,
          );
          final averageDaily = FinanceStatistics.averageDailyExpense(
            transactions: state.transactions,
            start: period.startDate,
            end: effectiveEnd,
          );
          final byCategory = TransactionStats.expenseByCategory(
            state.transactions,
            state.categories,
          );
          final comparison = state.comparison;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: <Widget>[
              DropdownButtonFormField<int>(
                initialValue: state.selectedPeriodId,
                decoration: InputDecoration(
                  labelText: l10n.transactionsFilterPeriod,
                  border: const OutlineInputBorder(),
                ),
                items: <DropdownMenuItem<int>>[
                  for (final p in state.periods)
                    DropdownMenuItem<int>(value: p.id, child: Text(p.name)),
                ],
                onChanged: (int? value) {
                  if (value != null) {
                    context.read<StatisticsCubit>().selectPeriod(value);
                  }
                },
              ),
              const SizedBox(height: 12),
              SegmentedButton<TimeGranularity>(
                segments: <ButtonSegment<TimeGranularity>>[
                  ButtonSegment<TimeGranularity>(
                    value: TimeGranularity.daily,
                    label: Text(l10n.statisticsDaily),
                  ),
                  ButtonSegment<TimeGranularity>(
                    value: TimeGranularity.weekly,
                    label: Text(l10n.statisticsWeekly),
                  ),
                  ButtonSegment<TimeGranularity>(
                    value: TimeGranularity.monthly,
                    label: Text(l10n.statisticsMonthly),
                  ),
                  ButtonSegment<TimeGranularity>(
                    value: TimeGranularity.yearly,
                    label: Text(l10n.statisticsYearly),
                  ),
                ],
                selected: <TimeGranularity>{state.granularity},
                onSelectionChanged: (Set<TimeGranularity> selected) {
                  context.read<StatisticsCubit>().setGranularity(
                    selected.first,
                  );
                },
              ),
              const SizedBox(height: 16),
              if (summary == null || state.transactions.isEmpty)
                EmptyState(
                  icon: Icons.bar_chart_outlined,
                  title: l10n.statisticsNoTransactions,
                  body: l10n.statisticsEmptyBody,
                )
              else ...<Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _StatCard(
                        label: l10n.periodIncome,
                        minor: summary.totalIncomeMinor,
                        currencyCode: currencyCode,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatCard(
                        label: l10n.periodExpense,
                        minor: summary.totalExpenseMinor,
                        currencyCode: currencyCode,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatCard(
                        label: l10n.periodNet,
                        minor: summary.netMinor,
                        currencyCode: currencyCode,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.statisticsIncomeVsExpense,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 200,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: buckets.length * 56.0 < 320
                                  ? 320
                                  : buckets.length * 56.0,
                              child: _IncomeExpenseChart(
                                buckets: buckets,
                                currencyCode: currencyCode,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            _LegendDot(
                              color: Colors.green,
                              label: l10n.periodIncome,
                            ),
                            const SizedBox(width: 16),
                            _LegendDot(
                              color: Colors.red,
                              label: l10n.periodExpense,
                            ),
                          ],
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
                            l10n.statisticsTopCategories,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 180,
                            child: PieChart(
                              PieChartData(
                                sections: <PieChartSectionData>[
                                  for (final entry in byCategory)
                                    PieChartSectionData(
                                      value: Money.toMajor(
                                        entry.totalMinor,
                                      ),
                                      color: Color(entry.category.color),
                                      title:
                                          '${(entry.share * 100).round()}%',
                                      titleStyle: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                ],
                                sectionsSpace: 2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final entry in byCategory)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4,
                              ),
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    CategoryIcons.fromName(
                                      entry.category.icon,
                                    ),
                                    color: Color(entry.category.color),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(entry.category.name),
                                  ),
                                  Text(
                                    Money.format(
                                      entry.totalMinor,
                                      currencyCode: currencyCode,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text('${(entry.share * 100).round()}%'),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (byCategory.isNotEmpty) const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.statisticsCompareTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (comparison == null)
                          Text(l10n.statisticsNoPrevious)
                        else ...<Widget>[
                          _ComparisonRow(
                            label: l10n.periodIncome,
                            currentMinor:
                                comparison.current.totalIncomeMinor,
                            deltaMinor: comparison.incomeDeltaMinor,
                            changeRatio: comparison.incomeChangeRatio,
                            currencyCode: currencyCode,
                          ),
                          _ComparisonRow(
                            label: l10n.periodExpense,
                            currentMinor:
                                comparison.current.totalExpenseMinor,
                            deltaMinor: comparison.expenseDeltaMinor,
                            changeRatio: comparison.expenseChangeRatio,
                            currencyCode: currencyCode,
                          ),
                          const Divider(),
                          _ComparisonRow(
                            label: l10n.periodNet,
                            currentMinor: comparison.current.netMinor,
                            deltaMinor: comparison.netDeltaMinor,
                            changeRatio: null,
                            currencyCode: currencyCode,
                            bold: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.statisticsAverageDaily,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          Money.format(
                            averageDaily.round(),
                            currencyCode: currencyCode,
                          ),
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.statisticsTotalSavings,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        if (state.totalSavedMinor > 0)
                          Text(
                            Money.format(
                              state.totalSavedMinor,
                              currencyCode: currencyCode,
                            ),
                            style: Theme.of(context).textTheme.headlineSmall,
                          )
                        else
                          Text(l10n.statisticsNoSavings),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.minor,
    required this.currencyCode,
  });

  final String label;
  final int minor;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(
              Money.format(minor, currencyCode: currencyCode),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label),
      ],
    );
  }
}

class _IncomeExpenseChart extends StatelessWidget {
  const _IncomeExpenseChart({
    required this.buckets,
    required this.currencyCode,
  });

  final List<TimeBucket> buckets;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    return BarChart(
      BarChartData(
        barGroups: <BarChartGroupData>[
          for (var i = 0; i < buckets.length; i++)
            BarChartGroupData(
              x: i,
              barsSpace: 2,
              barRods: <BarChartRodData>[
                BarChartRodData(
                  toY: Money.toMajor(buckets[i].incomeMinor),
                  color: Colors.green,
                  width: 10,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(3),
                  ),
                ),
                BarChartRodData(
                  toY: Money.toMajor(buckets[i].expenseMinor),
                  color: Colors.red,
                  width: 10,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(3),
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
                if (index < 0 || index >= buckets.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    buckets[index].label,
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
                ) {
                  final bucket = buckets[groupIndex];
                  final amount = rodIndex == 0
                      ? bucket.incomeMinor
                      : bucket.expenseMinor;
                  return BarTooltipItem(
                    Money.format(amount, currencyCode: currencyCode),
                    TextStyle(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                    ),
                  );
                },
          ),
        ),
      ),
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.label,
    required this.currentMinor,
    required this.deltaMinor,
    required this.changeRatio,
    required this.currencyCode,
    this.bold = false,
  });

  final String label;
  final int currentMinor;
  final int deltaMinor;
  final double? changeRatio;
  final String currencyCode;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyLarge;
    final deltaSign = deltaMinor > 0
        ? '+'
        : '';
    final deltaText = changeRatio == null
        ? '$deltaSign${Money.format(deltaMinor, currencyCode: currencyCode)}'
        : '$deltaSign${Money.format(deltaMinor, currencyCode: currencyCode)} '
              '($deltaSign${(changeRatio! * 100).round()}%)';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: style),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                Money.format(currentMinor, currencyCode: currencyCode),
                style: style,
              ),
              Text(deltaText, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
