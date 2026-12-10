import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';
import '../../../common/widgets/app_snack_bar.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../domain/entities/category.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../transactions/presentation/cubit/transactions_cubit.dart';
import '../cubit/categories_cubit.dart';
import '../cubit/categories_state.dart';
import '../widgets/category_form_dialog.dart';

/// Manage categories, split into income and expense.
///
/// Deleting a category that transactions use moves those
/// transactions to a replacement category of the same type first
/// (chosen in the confirmation dialog); the move and the delete run
/// in one database transaction.
class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesTitle)),
      body: BlocListener<CategoriesCubit, CategoriesState>(
        listener: (BuildContext context, CategoriesState state) {
          if (state.errorCode != null) {
            showErrorSnackBar(
                context, periodErrorMessage(l10n, state.errorCode!));
            context.read<CategoriesCubit>().clearError();
          }
        },
        child: BlocBuilder<CategoriesCubit, CategoriesState>(
          builder: (BuildContext context, CategoriesState state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.categories.isEmpty) {
              return EmptyState(
                icon: Icons.category_outlined,
                title: l10n.categoriesEmptyTitle,
                body: l10n.categoriesEmptyBody,
                action: Column(
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: () => showCategoryFormDialog(
                        context,
                        type: CategoryType.expense,
                      ),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.categoriesAddExpense),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => showCategoryFormDialog(
                        context,
                        type: CategoryType.income,
                      ),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.categoriesAddIncome),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => showCategoryFormDialog(
                        context,
                        type: CategoryType.savings,
                      ),
                      icon: const Icon(Icons.savings_outlined),
                      label: Text(l10n.categoriesAddSavings),
                    ),
                  ],
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              children: <Widget>[
                _Section(
                  title: l10n.categoriesIncome,
                  categories: state.incomeCategories,
                  type: CategoryType.income,
                ),
                _Section(
                  title: l10n.categoriesExpense,
                  categories: state.expenseCategories,
                  type: CategoryType.expense,
                ),
                _Section(
                  title: l10n.categoriesSavings,
                  categories: state.savingsCategories,
                  type: CategoryType.savings,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.categories,
    required this.type,
  });

  final String title;
  final List<Category> categories;
  final CategoryType type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => showCategoryFormDialog(context, type: type),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.commonAdd),
              ),
            ],
          ),
        ),
        if (categories.isNotEmpty)
          Container(
            decoration: AppTheme.cardDecoration(context, radius: 18),
            clipBehavior: Clip.antiAlias,
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: <Widget>[
                  for (var i = 0; i < categories.length; i++) ...<Widget>[
                    _CategoryRow(category: categories[i]),
                    if (i < categories.length - 1)
                      const Divider(height: 1, indent: 68, endIndent: 16),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = Color(category.color);
    final usedBy = context
        .watch<TransactionsCubit>()
        .state
        .transactions
        .where((t) => t.categoryId == category.id)
        .length;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.20 : 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          CategoryIcons.fromName(category.icon),
          color: color,
          size: 20,
        ),
      ),
      title: Text(
        category.name,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: usedBy == 0
          ? null
          : Text(
              l10n.categoriesUsedBy(usedBy),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            tooltip: l10n.commonEdit,
            onPressed: () => showCategoryFormDialog(
              context,
              type: category.type,
              existing: category,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            tooltip: l10n.commonDelete,
            onPressed: () => _confirmDelete(context, usedBy),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, int usedBy) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<CategoriesCubit>();
    int? moveToId;
    final targets = cubit.state.moveTargetsFor(category);
    if (usedBy > 0 && targets.isEmpty) {
      // No replacement exists yet, and there is no seeded "Other"
      // to fall back to: deleting would orphan the transactions.
      // Block the delete and send the user to create a replacement
      // first — the dialog's action opens the category form for the
      // same type, and the delete can be retried after that.
      final createFirst = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) => AlertDialog(
          title: Text(l10n.categoriesDeleteTitle),
          content: Text(
            l10n.categoriesDeleteNeedsReplacement(usedBy),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.categoriesAddTitle),
            ),
          ],
        ),
      );
      if (createFirst == true && context.mounted) {
        await showCategoryFormDialog(context, type: category.type);
      }
      return;
    }
    moveToId = targets.isEmpty ? null : targets.first.id;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) =>
            AlertDialog(
          title: Text(l10n.categoriesDeleteTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                usedBy > 0
                    ? l10n.categoriesDeleteWithTransactions(usedBy)
                    : l10n.categoriesDeleteBody,
              ),
              if (usedBy > 0) ...<Widget>[
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  key: ValueKey<int?>(moveToId),
                  initialValue: moveToId,
                  decoration: InputDecoration(
                    labelText: l10n.categoriesMoveTo,
                  ),
                  items: <DropdownMenuItem<int>>[
                    for (final target in targets)
                      DropdownMenuItem<int>(
                        value: target.id,
                        child: Text(target.name),
                      ),
                  ],
                  onChanged: (int? value) =>
                      setDialogState(() => moveToId = value),
                ),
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
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final ok = await cubit.deleteCategory(
      category.id,
      moveTransactionsToId: moveToId,
    );
    if (!context.mounted) return;
    if (ok) {
      // Transactions may have moved to another category.
      await context.read<TransactionsCubit>().load();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.categoriesDeleted)),
        );
      }
    }
  }
}
