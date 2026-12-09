import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/entities/budget_progress.dart';
import '../../../../domain/entities/category.dart';
import '../../../../domain/services/budget_math.dart';
import '../../../categories/presentation/cubit/categories_cubit.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/budgets_cubit.dart';
import '../cubit/budgets_state.dart';
import '../widgets/budget_form_dialog.dart';

/// Budgets (Phase 4).
///
/// Budgets belong to a financial period, never to the calendar month.
/// Each period can have one overall budget and one budget per expense
/// category. Every card shows the spent amount, what is left and the
/// usage percentage, with a visual warning when the budget is nearly
/// used up and a stronger one when it is exceeded. Budgets of closed
/// periods are kept as read-only history and are never changed by a
/// later reset.
class BudgetsPage extends StatelessWidget {
  const BudgetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencyCode = context.watch<SettingsCubit>().state.currencyCode;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.budgetsTitle),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.budgetsAddTitle,
            onPressed: () => _addBudget(context),
          ),
        ],
      ),
      body: BlocBuilder<BudgetsCubit, BudgetsState>(
        builder: (BuildContext context, BudgetsState state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.periods.isEmpty) {
            return EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: l10n.budgetsEmptyTitle,
              body: l10n.budgetsEmptyBody,
            );
          }
          final categories = context
              .watch<CategoriesCubit>()
              .state
              .categories;
          final selected = state.selectedPeriod;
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
                  for (final period in state.periods)
                    DropdownMenuItem<int>(
                      value: period.id,
                      child: Text(period.name),
                    ),
                ],
                onChanged: (int? value) {
                  if (value != null) {
                    context.read<BudgetsCubit>().selectPeriod(value);
                  }
                },
              ),
              const SizedBox(height: 16),
              if (selected != null && state.progress.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.budgetsNoBudgets,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(l10n.budgetsNoBudgetsBody),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => _addBudget(context),
                          child: Text(l10n.budgetsAddTitle),
                        ),
                      ],
                    ),
                  ),
                )
              else
                for (final progress in state.progress)
                  _BudgetCard(
                    progress: progress,
                    categories: categories,
                    currencyCode: currencyCode,
                  ),
              if (state.history.isNotEmpty) ...<Widget>[
                const SizedBox(height: 24),
                Text(
                  l10n.budgetsHistoryTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final entry in state.history)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            entry.period.name,
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          for (final progress in entry.progress)
                            _BudgetRow(
                              progress: progress,
                              categories: categories,
                              currencyCode: currencyCode,
                              editable: false,
                            ),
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

  Future<void> _addBudget(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final saved = await showBudgetFormDialog(context);
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.budgetsSaved)));
    }
  }
}

/// A budget card for the selected period, with edit and delete.
class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.progress,
    required this.categories,
    required this.currencyCode,
  });

  final BudgetProgress progress;
  final List<Category> categories;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _BudgetRow(
          progress: progress,
          categories: categories,
          currencyCode: currencyCode,
          editable: true,
        ),
      ),
    );
  }
}

/// The shared content of a budget row: name, spent/limit, remaining,
/// usage percentage and progress bar, with a status label and — for
/// the selected period — edit and delete actions.
class _BudgetRow extends StatelessWidget {
  const _BudgetRow({
    required this.progress,
    required this.categories,
    required this.currencyCode,
    required this.editable,
  });

  final BudgetProgress progress;
  final List<Category> categories;
  final String currencyCode;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final budget = progress.budget;
    final category = budget.categoryId == null
        ? null
        : categories
              .where((c) => c.id == budget.categoryId)
              .firstOrNull;
    final name = budget.isOverall
        ? l10n.budgetsOverall
        : (category?.name ?? l10n.transactionUnknownCategory);
    final percent = (progress.usageRatio * 100).round();
    final color = switch (progress.status) {
      BudgetStatus.overLimit => Theme.of(context).colorScheme.error,
      BudgetStatus.nearLimit => Colors.orange,
      BudgetStatus.onTrack => Theme.of(context).colorScheme.primary,
    };
    final statusText = switch (progress.status) {
      BudgetStatus.overLimit => l10n.budgetsOverLimit,
      BudgetStatus.nearLimit => l10n.budgetsNearLimit,
      BudgetStatus.onTrack => l10n.budgetsOnTrack,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (category != null)
                Icon(
                  CategoryIcons.fromName(category.icon),
                  color: Color(category.color),
                  size: 20,
                )
              else
                Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                statusText,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (editable) ...<Widget>[
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: l10n.commonEdit,
                  onPressed: () => _editBudget(context),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outlined),
                  tooltip: l10n.commonDelete,
                  onPressed: () => _deleteBudget(context),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                '${l10n.budgetsSpent}: '
                '${Money.format(progress.spentMinor, currencyCode: currencyCode)}',
              ),
              Text(
                '${l10n.budgetsLimit}: '
                '${Money.format(budget.limitMinor, currencyCode: currencyCode)}',
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: progress.usageRatio.clamp(0.0, 1.0),
            backgroundColor: color.withValues(alpha: 0.15),
            color: color,
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('$percent%'),
              Text(
                '${l10n.budgetsRemaining}: '
                '${Money.format(progress.remainingMinor, currencyCode: currencyCode)}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _editBudget(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final saved = await showBudgetFormDialog(
      context,
      existing: progress.budget,
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.budgetsSaved)));
    }
  }

  Future<void> _deleteBudget(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.budgetsDeleteTitle),
        content: Text(l10n.budgetsDeleteBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final cubit = context.read<BudgetsCubit>();
    final ok = await cubit.deleteBudget(progress.budget.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? l10n.budgetsDeleted
              : periodErrorMessage(
                  l10n,
                  cubit.state.errorCode ?? 'error_generic',
                ),
        ),
      ),
    );
  }
}
