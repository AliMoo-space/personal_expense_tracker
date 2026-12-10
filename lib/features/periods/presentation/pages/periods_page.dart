import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/entities/period_summary.dart';
import '../../../budgets/presentation/cubit/budgets_cubit.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../statistics/presentation/cubit/statistics_cubit.dart';
import '../../../transactions/presentation/cubit/transactions_cubit.dart';
import '../../presentation/cubit/periods_cubit.dart';
import '../cubit/periods_state.dart';
import '../widgets/period_error_text.dart';
import '../widgets/rename_period_dialog.dart';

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
    final currencyCode = context.watch<SettingsCubit>().state.currencyCode;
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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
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
        ? '${AppDates.format(dateFormat, period.startDate)} — ${l10n.periodOpenEnded}'
        : '${AppDates.format(dateFormat, period.startDate)} — '
            '${AppDates.format(dateFormat, period.endDate!)}';
    return Column(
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
                style: TextStyle(
                  color: period.isActive
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight:
                      period.isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              backgroundColor: period.isActive
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              side: BorderSide.none,
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (String value) {
                if (value == 'rename') {
                  _renamePeriod(context);
                } else if (value == 'delete') {
                  _deletePeriod(context);
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'rename',
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.edit_outlined),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l10n.periodRenameTitle)),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.delete_outline),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l10n.commonDelete)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          range,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 12),
        _Row(
          label: l10n.periodIncome,
          value: Money.format(
            summary.totalIncomeMinor,
            currencyCode: currencyCode,
          ),
          color: AppTheme.incomeOf(context),
        ),
        _Row(
          label: l10n.periodExpense,
          value: Money.format(
            summary.totalExpenseMinor,
            currencyCode: currencyCode,
          ),
          color: Theme.of(context).colorScheme.error,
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
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1),
      ],
    );
  }

  /// Renames the period (name only — dates are never edited).
  Future<void> _renamePeriod(BuildContext context) async {
    final newName = await showRenamePeriodDialog(
      context,
      currentName: summary.period.name,
    );
    if (newName == null || !context.mounted) return;
    final cubit = context.read<PeriodsCubit>();
    final ok = await cubit.renamePeriod(
      periodId: summary.period.id,
      name: newName,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? l10n.periodRenamed
              : periodErrorMessage(
                  l10n,
                  cubit.state.errorCode ?? 'error_generic',
                ),
        ),
      ),
    );
  }

  /// Deletes the period, in two steps. A period with transactions
  /// cannot be deleted at all: the dialog explains why instead of
  /// offering a confirm button, because transactions are never
  /// deleted with a period. An empty period gets a confirmation
  /// dialog naming exactly what goes (the period and its budgets),
  /// and an active period additionally warns that the app will be
  /// left with no active period.
  Future<void> _deletePeriod(BuildContext context) async {
    final period = summary.period;
    if (summary.transactionCount > 0) {
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) => AlertDialog(
          title: Text(l10n.periodDeleteBlockedTitle),
          content: Text(
            l10n.periodDeleteBlockedBody(summary.transactionCount),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.commonClose),
            ),
          ],
        ),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.periodDeleteTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.periodDeleteBody),
            if (period.isActive) ...<Widget>[
              const SizedBox(height: 12),
              Text(l10n.periodDeleteActiveNote),
            ],
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final cubit = context.read<PeriodsCubit>();
    final ok = await cubit.deletePeriod(period.id);
    if (!context.mounted) return;
    if (ok) {
      // Budgets, statistics and transactions cache the period list
      // and the selected period; reload them so no screen keeps
      // showing the deleted period. The cubits are read before the
      // awaits so no BuildContext is used across an async gap.
      final budgetsCubit = context.read<BudgetsCubit>();
      final statisticsCubit = context.read<StatisticsCubit>();
      final transactionsCubit = context.read<TransactionsCubit>();
      await budgetsCubit.load();
      await statisticsCubit.load();
      await transactionsCubit.load();
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? l10n.periodDeleted
              : periodErrorMessage(
                  l10n,
                  cubit.state.errorCode ?? 'error_generic',
                ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.bold = false,
    this.color,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontFeatures: AppTheme.tabularFigures,
            )
        : Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontFeatures: AppTheme.tabularFigures,
            );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(child: Text(label, style: style)),
          Text(value, style: style?.copyWith(color: color)),
        ],
      ),
    );
  }
}
