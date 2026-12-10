import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';
import '../../../common/widgets/app_snack_bar.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/entities/savings_goal.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/savings_goals_cubit.dart';
import '../cubit/savings_goals_state.dart';
import '../widgets/goal_movement_dialog.dart';
import '../widgets/savings_goal_form_dialog.dart';

/// Details of one savings goal: the saved amount as the big
/// figure, deposit/withdraw actions, and the documented history
/// of movements. The saved amount is never edited directly.
class SavingsGoalDetailsPage extends StatelessWidget {
  const SavingsGoalDetailsPage({super.key, required this.goal});

  final SavingsGoal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencyCode = context.watch<SettingsCubit>().state.currencyCode;
    return Scaffold(
      appBar: AppBar(
        title: Text(goal.name),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.commonEdit,
            onPressed: () => _editGoal(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outlined),
            tooltip: l10n.commonDelete,
            onPressed: () => _deleteGoal(context),
          ),
        ],
      ),
      body: BlocBuilder<SavingsGoalsCubit, SavingsGoalsState>(
        builder: (BuildContext context, SavingsGoalsState state) {
          if (state.isLoading && state.selectedGoal == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final current = state.selectedGoal ?? goal;
          final locale = Localizations.localeOf(context).languageCode;
          final dateFormat = DateFormat.yMMMd(locale);
          final timeFormat = DateFormat.Hm(locale);
          final primary = Theme.of(context).colorScheme.primary;
          final income = AppTheme.incomeOf(context);
          final coral = Theme.of(context).colorScheme.error;
          final percent = (current.progressRatio * 100).round();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: <Widget>[
              Row(
                children: <Widget>[
                  CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    child: Icon(
                      CategoryIcons.fromName(current.icon ?? 'savings'),
                      color: primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      current.targetDate == null
                          ? l10n.savingsTargetDateNone
                          : AppDates.format(dateFormat, current.targetDate!),
                    ),
                  ),
                  if (current.isCompleted)
                    Text(
                      l10n.savingsCompleted,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: income,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                l10n.savingsSaved,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                Money.format(current.savedMinor, currencyCode: currencyCode),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: income,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: current.progressRatio,
                minHeight: 6,
                borderRadius: BorderRadius.circular(4),
                backgroundColor: primary.withValues(alpha: 0.15),
                color: current.isCompleted ? income : primary,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    '${l10n.savingsTarget}: '
                    '${Money.format(current.targetMinor, currencyCode: currencyCode)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                  ),
                  Text(
                    '$percent% · ${l10n.savingsRemaining}: '
                    '${Money.format(current.remainingMinor, currencyCode: currencyCode)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _move(
                        context,
                        current,
                        GoalMovementType.deposit,
                      ),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.savingsDeposit),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _move(
                        context,
                        current,
                        GoalMovementType.withdraw,
                      ),
                      icon: const Icon(Icons.remove),
                      label: Text(l10n.savingsWithdraw),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Text(
                l10n.savingsMovementsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (state.movements.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(l10n.savingsMovementsEmpty),
                )
              else
                for (final movement in state.movements) ...<Widget>[
                  _MovementRow(
                    movement: movement,
                    currencyCode: currencyCode,
                    dateFormat: dateFormat,
                    timeFormat: timeFormat,
                    income: income,
                    coral: coral,
                  ),
                  const Divider(height: 1),
                ],
              const SizedBox(height: 16),
              Text(
                l10n.savingsInfoBody,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _move(
    BuildContext context,
    SavingsGoal current,
    GoalMovementType type,
  ) async {
    await showGoalMovementDialog(context, goal: current, type: type);
  }

  Future<void> _editGoal(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<SavingsGoalsCubit>();
    final current = cubit.state.selectedGoal ?? goal;
    final saved = await showSavingsGoalFormDialog(
      context,
      existing: current,
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.savingsGoalSaved)));
    }
  }

  Future<void> _deleteGoal(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.savingsDeleteTitle),
        content: Text(l10n.savingsDeleteBody),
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
    final cubit = context.read<SavingsGoalsCubit>();
    final ok = await cubit.deleteGoal(goal.id);
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.savingsGoalDeleted)));
      Navigator.of(context).pop();
    } else {
      showErrorSnackBar(
        context,
        periodErrorMessage(
          l10n,
          cubit.state.errorCode ?? 'error_generic',
        ),
      );
    }
  }
}

/// One movement row: type, amount (green for deposits, coral for
/// withdrawals), note and date.
class _MovementRow extends StatelessWidget {
  const _MovementRow({
    required this.movement,
    required this.currencyCode,
    required this.dateFormat,
    required this.timeFormat,
    required this.income,
    required this.coral,
  });

  final GoalMovement movement;
  final String currencyCode;
  final DateFormat dateFormat;
  final DateFormat timeFormat;
  final Color income;
  final Color coral;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDeposit = movement.type == GoalMovementType.deposit;
    final color = isDeposit ? income : coral;
    final sign = isDeposit ? '+' : '−';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Icon(
            isDeposit ? Icons.add_circle_outline : Icons.remove_circle_outline,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isDeposit
                      ? l10n.savingsMovementDeposit
                      : l10n.savingsMovementWithdraw,
                ),
                if (movement.note != null) Text(movement.note!),
                Text(
                  '${AppDates.format(dateFormat, movement.createdAt)} · '
                  '${AppDates.format(timeFormat, movement.createdAt)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            '$sign${Money.format(movement.amountMinor, currencyCode: currencyCode)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontFeatures: AppTheme.tabularFigures,
                ),
          ),
        ],
      ),
    );
  }
}
