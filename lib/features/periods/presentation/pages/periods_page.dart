import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/utils/money.dart';
import '../../../../domain/entities/period_summary.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../presentation/cubit/periods_cubit.dart';
import '../cubit/periods_state.dart';

/// Financial history: every period with its income, expenses, net
/// movement and transaction count. Past periods stay reviewable
/// forever; nothing here is editable, so history is never rewritten.
class PeriodsPage extends StatelessWidget {
  const PeriodsPage({super.key});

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
      appBar: AppBar(title: Text(l10n.periodHistoryTitle)),
      body: BlocBuilder<PeriodsCubit, PeriodsState>(
        builder: (BuildContext context, PeriodsState state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final summaries = state.overview.allSummaries;
          if (summaries.isEmpty) {
            return EmptyState(
              icon: Icons.history_outlined,
              title: l10n.periodsEmptyTitle,
              body: l10n.periodsEmptyBody,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: summaries.length,
            itemBuilder: (BuildContext context, int index) {
              final summary = summaries[index];
              return _PeriodTile(
                summary: summary,
                currencyCode: currencyCode,
                l10n: l10n,
                dateFormat: dateFormat,
              );
            },
          );
        },
      ),
    );
  }
}

class _PeriodTile extends StatelessWidget {
  const _PeriodTile({
    required this.summary,
    required this.currencyCode,
    required this.l10n,
    required this.dateFormat,
  });

  final PeriodSummary summary;
  final String currencyCode;
  final AppLocalizations l10n;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    final period = summary.period;
    final range = period.endDate == null
        ? '${dateFormat.format(period.startDate)} — ${l10n.periodOpenEnded}'
        : '${dateFormat.format(period.startDate)} — '
              '${dateFormat.format(period.endDate!)}';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Text(
                    period.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Chip(
                  label: Text(
                    period.isActive ? l10n.periodActive : l10n.periodClosed,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(range),
            const SizedBox(height: 12),
            _Row(
              label: l10n.periodIncome,
              value: Money.format(
                summary.totalIncomeMinor,
                currencyCode: currencyCode,
              ),
            ),
            _Row(
              label: l10n.periodExpense,
              value: Money.format(
                summary.totalExpenseMinor,
                currencyCode: currencyCode,
              ),
            ),
            const Divider(),
            _Row(
              label: l10n.periodNet,
              value: Money.format(
                summary.netMinor,
                currencyCode: currencyCode,
              ),
              bold: true,
            ),
            const SizedBox(height: 4),
            Text(
              '${l10n.periodTransactionCount}: ${summary.transactionCount}',
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
