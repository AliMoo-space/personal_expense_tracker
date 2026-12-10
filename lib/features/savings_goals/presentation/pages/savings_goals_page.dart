import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/entities/savings_goal.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/savings_goals_cubit.dart';
import '../cubit/savings_goals_state.dart';
import '../widgets/savings_goal_form_dialog.dart';
import 'savings_goal_details_page.dart';

/// Savings goals (Phase 5).
///
/// Layout follows the frontend-design direction: the total saved
/// amount is the one big figure at the top; goals are listed as
/// ledger rows separated by hairlines, not identical cards; money
/// figures use tabular figures. Saving is setting money aside —
/// the info line says so plainly, and no goal movement ever
/// counts as an expense.
class SavingsGoalsPage extends StatelessWidget {
  const SavingsGoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencyCode = context.watch<SettingsCubit>().state.currencyCode;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.savingsTitle),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.savingsAddTitle,
            onPressed: () => _addGoal(context),
          ),
        ],
      ),
      body: BlocBuilder<SavingsGoalsCubit, SavingsGoalsState>(
        builder: (BuildContext context, SavingsGoalsState state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.goals.isEmpty) {
            return Column(
              children: <Widget>[
                Expanded(
                  child: EmptyState(
                    icon: Icons.savings_outlined,
                    title: l10n.savingsEmptyTitle,
                    body: l10n.savingsEmptyBody,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    onPressed: () => _addGoal(context),
                    child: Text(l10n.savingsAddTitle),
                  ),
                ),
              ],
            );
          }
          final locale = Localizations.localeOf(context).languageCode;
          final dateFormat = DateFormat.yMMMd(locale);
          final primary = Theme.of(context).colorScheme.primary;
          final income = AppTheme.incomeOf(context);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: <Widget>[
              Text(
                l10n.savingsTotalSaved,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                Money.format(state.totalSavedMinor, currencyCode: currencyCode),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: income,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.savingsInfoBody,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              for (final goal in state.goals) ...<Widget>[
                _GoalRow(
                  goal: goal,
                  currencyCode: currencyCode,
                  dateFormat: dateFormat,
                  primary: primary,
                  income: income,
                ),
                const Divider(height: 1),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _addGoal(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final saved = await showSavingsGoalFormDialog(context);
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.savingsGoalSaved)));
    }
  }
}

/// One goal as a ledger row: icon, name and target date, saved and
/// target amounts, and a progress bar. Tapping opens the details.
class _GoalRow extends StatelessWidget {
  const _GoalRow({
    required this.goal,
    required this.currencyCode,
    required this.dateFormat,
    required this.primary,
    required this.income,
  });

  final SavingsGoal goal;
  final String currencyCode;
  final DateFormat dateFormat;
  final Color primary;
  final Color income;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final percent = (goal.progressRatio * 100).round();
    return InkWell(
      onTap: () async {
        await context.read<SavingsGoalsCubit>().selectGoal(goal);
        if (!context.mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SavingsGoalDetailsPage(goal: goal),
          ),
        );
        if (context.mounted) {
          context.read<SavingsGoalsCubit>().clearSelection();
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest,
                  child: Icon(
                    CategoryIcons.fromName(goal.icon ?? 'savings'),
                    color: primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        goal.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        goal.targetDate == null
                            ? l10n.savingsTargetDateNone
                            : AppDates.format(dateFormat, goal.targetDate!),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (goal.isCompleted)
                  Text(
                    l10n.savingsCompleted,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: income,
                          fontWeight: FontWeight.bold,
                        ),
                  )
                else
                  Text(
                    '$percent%',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: goal.progressRatio,
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
              backgroundColor: primary.withValues(alpha: 0.15),
              color: goal.isCompleted ? income : primary,
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  '${l10n.savingsSaved}: '
                  '${Money.format(goal.savedMinor, currencyCode: currencyCode)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                ),
                Text(
                  '${l10n.savingsTarget}: '
                  '${Money.format(goal.targetMinor, currencyCode: currencyCode)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
