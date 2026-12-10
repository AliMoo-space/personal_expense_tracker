import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';
import '../../../common/widgets/app_snack_bar.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/entities/category.dart';
import '../../../../domain/entities/recurring_transaction.dart';
import '../../../../domain/entities/transaction.dart';
import '../../../../domain/repositories/recurring_repository.dart';
import '../../../../domain/services/recurrence_rules.dart';
import '../../../categories/presentation/cubit/categories_cubit.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../transactions/presentation/cubit/transactions_cubit.dart';
import '../cubit/recurring_cubit.dart';
import '../cubit/recurring_state.dart';
import 'add_edit_recurring_page.dart';

/// Recurring transactions (Phase 5).
///
/// Each rule is a ledger row separated by a hairline: title,
/// repeat and next due date, amount in tabular figures (green for
/// income, coral for expenses), and an active switch. Tapping a
/// row edits the rule. Generation itself is idempotent — the same
/// due date is never created twice — and runs at app startup and
/// whenever a rule is saved or resumed.
class RecurringPage extends StatelessWidget {
  const RecurringPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencyCode = context.watch<SettingsCubit>().state.currencyCode;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.recurringTitle),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.recurringAddTitle,
            onPressed: () => _addRule(context),
          ),
        ],
      ),
      body: BlocBuilder<RecurringCubit, RecurringState>(
        builder: (BuildContext context, RecurringState state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.rules.isEmpty) {
            return Column(
              children: <Widget>[
                Expanded(
                  child: EmptyState(
                    icon: Icons.event_repeat_outlined,
                    title: l10n.recurringEmptyTitle,
                    body: l10n.recurringEmptyBody,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    onPressed: () => _addRule(context),
                    child: Text(l10n.recurringAddTitle),
                  ),
                ),
              ],
            );
          }
          final categories = context.watch<CategoriesCubit>().state.categories;
          final locale = Localizations.localeOf(context).languageCode;
          final dateFormat = DateFormat.yMMMd(locale);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: <Widget>[
              for (final rule in state.rules)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _RuleRow(
                    rule: rule,
                    categories: categories,
                    currencyCode: currencyCode,
                    dateFormat: dateFormat,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addRule(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await Navigator.of(context).push<GenerationResult?>(
      MaterialPageRoute<GenerationResult?>(
        builder: (_) => const AddEditRecurringPage(),
      ),
    );
    if (result == null || !context.mounted) return;
    await _afterGeneration(context, result, l10n);
  }

  /// After a save/resume generated transactions, refresh the
  /// transaction list (the shell listener then refreshes periods,
  /// budgets and statistics) and say how many were created.
  static Future<void> _afterGeneration(
    BuildContext context,
    GenerationResult result,
    AppLocalizations l10n,
  ) async {
    if (result.generated > 0) {
      await context.read<TransactionsCubit>().load();
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.generated > 0
              ? l10n.recurringGenerated(result.generated)
              : l10n.recurringSaved,
        ),
      ),
    );
  }
}

/// One recurring rule as a ledger row.
class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.rule,
    required this.categories,
    required this.currencyCode,
    required this.dateFormat,
  });

  final RecurringTransaction rule;
  final List<Category> categories;
  final String currencyCode;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final category =
        categories.where((c) => c.id == rule.categoryId).firstOrNull;
    final isIncome = rule.type == TransactionType.income;
    final amountColor = isIncome
        ? AppTheme.incomeOf(context)
        : theme.colorScheme.error;
    final badgeColor = category == null
        ? theme.colorScheme.primary
        : Color(category.color);
    final nextDue = RecurrenceRules.nextDueAfter(
      startDate: rule.startDate,
      frequency: rule.frequency,
      from: rule.lastGeneratedDate ??
          rule.startDate.subtract(const Duration(days: 1)),
      endDate: rule.endDate,
    );
    return Container(
      decoration: AppTheme.cardDecoration(context, radius: 18),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () async {
            final result = await Navigator.of(context).push<GenerationResult?>(
              MaterialPageRoute<GenerationResult?>(
                builder: (_) => AddEditRecurringPage(existing: rule),
              ),
            );
            if (result == null || !context.mounted) return;
            await RecurringPage._afterGeneration(context, result, l10n);
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: isDark ? 0.20 : 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    CategoryIcons.fromName(category?.icon ?? 'more_horiz'),
                    color: badgeColor,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        rule.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${_frequencyLabel(l10n, rule.frequency)} · '
                        '${l10n.recurringNextDue}: '
                        '${nextDue == null ? l10n.recurringNoDue : AppDates.format(dateFormat, nextDue)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (rule.endDate != null)
                        Text(
                          '${l10n.recurringEndDate}: '
                          '${AppDates.format(dateFormat, rule.endDate!)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      '${isIncome ? '+' : '−'}'
                      '${Money.format(rule.amountMinor, currencyCode: currencyCode)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: amountColor,
                        fontWeight: FontWeight.w700,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                    Switch(
                      value: rule.isActive,
                      onChanged: (bool value) async {
                        final cubit = context.read<RecurringCubit>();
                        final result = await cubit.setActive(rule.id, value);
                        if (!context.mounted || result == null) {
                          if (context.mounted) {
                            showErrorSnackBar(
                              context,
                              periodErrorMessage(
                                l10n,
                                cubit.state.errorCode ?? 'error_generic',
                              ),
                            );
                          }
                          return;
                        }
                        await RecurringPage._afterGeneration(
                          context,
                          result,
                          l10n,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _frequencyLabel(
    AppLocalizations l10n,
    RecurrenceFrequency frequency,
  ) =>
      switch (frequency) {
        RecurrenceFrequency.daily => l10n.recurringFrequencyDaily,
        RecurrenceFrequency.weekly => l10n.recurringFrequencyWeekly,
        RecurrenceFrequency.monthly => l10n.recurringFrequencyMonthly,
        RecurrenceFrequency.yearly => l10n.recurringFrequencyYearly,
      };
}
