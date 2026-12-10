import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';
import '../../../common/widgets/app_snack_bar.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/digits.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/entities/budget.dart';
import '../../../categories/presentation/cubit/categories_cubit.dart';
import '../../../categories/presentation/cubit/categories_state.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../cubit/budgets_cubit.dart';

/// Dialog to add or edit a budget: an overall budget for the whole
/// period, or a budget for one expense category. The limit is a
/// positive amount. When editing, the category is fixed — only the
/// limit changes. Returns true when the budget was saved.
Future<bool?> showBudgetFormDialog(
  BuildContext context, {
  Budget? existing,
}) =>
    showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) =>
          _BudgetFormDialog(existing: existing),
    );

class _BudgetFormDialog extends StatefulWidget {
  const _BudgetFormDialog({this.existing});

  final Budget? existing;

  @override
  State<_BudgetFormDialog> createState() => _BudgetFormDialogState();
}

class _BudgetFormDialogState extends State<_BudgetFormDialog> {
  final _amountController = TextEditingController();

  /// Null means an overall budget for the whole period.
  int? _categoryId;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.existing?.categoryId;
    if (widget.existing != null) {
      _amountController.text = Money.toMajor(
        widget.existing!.limitMinor,
      ).toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEdit = widget.existing != null;
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (BuildContext context, CategoriesState state) {
        final expenseCategories = state.expenseCategories;
        final selectedCategory = _categoryId == null
            ? null
            : expenseCategories.where((c) => c.id == _categoryId).firstOrNull;
        return AlertDialog(
          title: Text(
            isEdit ? l10n.budgetsEditTitle : l10n.budgetsAddTitle,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (isEdit)
                  Text(
                    selectedCategory?.name ?? l10n.budgetsOverall,
                    style: Theme.of(context).textTheme.titleMedium,
                  )
                else
                  DropdownButtonFormField<int?>(
                    initialValue: _categoryId,
                    decoration: InputDecoration(
                      labelText: l10n.transactionCategory,
                    ),
                    items: <DropdownMenuItem<int?>>[
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text(l10n.budgetsOverall),
                      ),
                      for (final category in expenseCategories)
                        DropdownMenuItem<int?>(
                          value: category.id,
                          child: Text(category.name),
                        ),
                    ],
                    onChanged: (int? value) =>
                        setState(() => _categoryId = value),
                  ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                  decoration: InputDecoration(
                    labelText: l10n.budgetsLimit,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: const <TextInputFormatter>[
                    DigitNormalizingFormatter(),
                  ],
                  textInputAction: TextInputAction.done,
                  autofocus: true,
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () async {
                final limitMinor = Money.tryParseMajorToMinor(
                  _amountController.text,
                );
                if (limitMinor == null || limitMinor <= 0) {
                  showErrorSnackBar(
                    context,
                    periodErrorMessage(l10n, 'budget_limit_invalid'),
                  );
                  return;
                }
                final cubit = context.read<BudgetsCubit>();
                final ok = await cubit.setBudget(
                  categoryId: _categoryId,
                  limitMinor: limitMinor,
                );
                if (!context.mounted) return;
                if (ok) {
                  Navigator.of(context).pop(true);
                } else {
                  showErrorSnackBar(
                    context,
                    periodErrorMessage(
                      l10n,
                      cubit.state.errorCode ?? 'error_generic',
                    ),
                  );
                }
              },
              child: Text(l10n.commonSave),
            ),
          ],
        );
      },
    );
  }
}
