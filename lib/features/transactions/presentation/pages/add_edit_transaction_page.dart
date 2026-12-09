import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/entities/category.dart';
import '../../../../domain/entities/transaction.dart';
import '../../../categories/presentation/cubit/categories_cubit.dart';
import '../../../categories/presentation/cubit/categories_state.dart';
import '../../../categories/presentation/widgets/category_form_dialog.dart';
import '../../../payment_methods/presentation/cubit/payment_methods_cubit.dart';
import '../../../payment_methods/presentation/cubit/payment_methods_state.dart';
import '../../../payment_methods/presentation/widgets/payment_method_form_dialog.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';

/// One form for adding and editing a transaction.
///
/// Validation: the amount must be a valid positive number, a title
/// and a category are required. The period is derived from the date
/// by the repository; a date inside a closed period is kept in that
/// period with a warning (the period is never reopened), and a date
/// with no period at all is rejected with a clear message. Pops with
/// `true` when the transaction was saved.
class AddEditTransactionPage extends StatefulWidget {
  const AddEditTransactionPage({super.key, this.existing});

  /// Null for "add", set for "edit".
  final Transaction? existing;

  @override
  State<AddEditTransactionPage> createState() =>
      _AddEditTransactionPageState();
}

class _AddEditTransactionPageState extends State<AddEditTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();

  late TransactionType _type;
  int? _categoryId;
  int? _paymentMethodId;
  DateTime _date = DateTime.now();
  TimeOfDay? _time;

  /// The category type matching the selected transaction type.
  CategoryType get _categoryType => _type == TransactionType.income
      ? CategoryType.income
      : CategoryType.expense;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing == null) {
      _type = TransactionType.expense;
    } else {
      _type = existing.type;
      _amountController.text = Money.toMajor(
        existing.amountMinor,
      ).toStringAsFixed(2);
      _titleController.text = existing.title;
      _descriptionController.text = existing.description ?? '';
      _notesController.text = existing.notes ?? '';
      _categoryId = existing.categoryId;
      _paymentMethodId = existing.paymentMethodId;
      _date = existing.date;
      if (existing.time != null) {
        final parts = existing.time!.split(':');
        if (parts.length == 2) {
          final hour = int.tryParse(parts[0]);
          final minute = int.tryParse(parts[1]);
          if (hour != null && minute != null) {
            _time = TimeOfDay(hour: hour, minute: minute);
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final dateFormat = DateFormat.yMMMd(locale);
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? l10n.transactionEditTitle : l10n.transactionAddTitle),
      ),
      body: BlocListener<TransactionsCubit, TransactionsState>(
        listener: (BuildContext context, TransactionsState state) {
          if (state.errorCode != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(periodErrorMessage(l10n, state.errorCode!)),
              ),
            );
            context.read<TransactionsCubit>().clearError();
          }
        },
        child: BlocBuilder<CategoriesCubit, CategoriesState>(
          builder: (BuildContext context, CategoriesState catState) {
            final categories = catState.categories
                .where((c) => c.type == _categoryType)
                .toList();
            // The selection may be stale (type switched, category
            // deleted): show no selection instead of a wrong one.
            final categoryIds = categories.map((c) => c.id).toSet();
            final dropdownCategoryId =
                _categoryId != null && categoryIds.contains(_categoryId)
                ? _categoryId
                : null;
            return BlocBuilder<PaymentMethodsCubit, PaymentMethodsState>(
              builder:
                  (BuildContext context, PaymentMethodsState pmState) {
                    final methods = pmState.activeMethods;
                    return Form(
                      key: _formKey,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                        children: <Widget>[
                          SegmentedButton<TransactionType>(
                            segments: <ButtonSegment<TransactionType>>[
                              ButtonSegment<TransactionType>(
                                value: TransactionType.expense,
                                label: Text(l10n.transactionsFilterExpense),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              ButtonSegment<TransactionType>(
                                value: TransactionType.income,
                                label: Text(l10n.transactionsFilterIncome),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                            selected: <TransactionType>{_type},
                            onSelectionChanged:
                                (Set<TransactionType> selected) {
                                  setState(() {
                                    _type = selected.first;
                                    _categoryId = null;
                                  });
                                },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _amountController,
                            decoration: InputDecoration(
                              labelText: l10n.transactionAmount,
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(
                                Icons.attach_money_outlined,
                              ),
                            ),
                            keyboardType:
                                const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                            textInputAction: TextInputAction.next,
                            validator: (String? value) {
                              final minor =
                                  Money.tryParseMajorToMinor(value ?? '');
                              if (minor == null || minor <= 0) {
                                return l10n.errorTransactionAmountInvalid;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _titleController,
                            decoration: InputDecoration(
                              labelText: l10n.transactionTitleField,
                              border: const OutlineInputBorder(),
                            ),
                            textInputAction: TextInputAction.next,
                            validator: (String? value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.errorTransactionTitleRequired;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int>(
                            key: ValueKey<int?>(dropdownCategoryId),
                            initialValue: dropdownCategoryId,
                            decoration: InputDecoration(
                              labelText: l10n.transactionCategory,
                              border: const OutlineInputBorder(),
                            ),
                            items: <DropdownMenuItem<int>>[
                              for (final category in categories)
                                DropdownMenuItem<int>(
                                  value: category.id,
                                  child: Row(
                                    children: <Widget>[
                                      Icon(
                                        CategoryIcons.fromName(
                                          category.icon,
                                        ),
                                        color: Color(category.color),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(category.name),
                                    ],
                                  ),
                                ),
                            ],
                            onChanged: (int? value) =>
                                setState(() => _categoryId = value),
                            validator: (int? value) => value == null
                                ? l10n.errorTransactionCategoryRequired
                                : null,
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              onPressed: () async {
                                final created =
                                    await showCategoryFormDialog(
                                      context,
                                      type: _categoryType,
                                    );
                                if (created == true && context.mounted) {
                                  // CategoriesCubit already reloaded;
                                  // pick the newly created category of
                                  // this type (highest id).
                                  final fresh = context
                                      .read<CategoriesCubit>()
                                      .state
                                      .categories
                                      .where((c) => c.type == _categoryType)
                                      .toList();
                                  if (fresh.isNotEmpty) {
                                    final newest = fresh.reduce(
                                      (a, b) => a.id > b.id ? a : b,
                                    );
                                    setState(
                                      () => _categoryId = newest.id,
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.add),
                              label: Text(l10n.transactionAddCategory),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _descriptionController,
                            decoration: InputDecoration(
                              labelText: l10n.transactionDescription,
                              border: const OutlineInputBorder(),
                            ),
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 16),
                          ListTile(
                            title: Text(l10n.transactionDate),
                            subtitle: Text(dateFormat.format(_date)),
                            trailing: const Icon(
                              Icons.calendar_today_outlined,
                            ),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _date,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                setState(
                                  () =>
                                      _date = AppDates.startOfDay(picked),
                                );
                              }
                            },
                          ),
                          ListTile(
                            title: Text(l10n.transactionTime),
                            subtitle: Text(
                              _time == null
                                  ? l10n.transactionTimeNone
                                  : _time!.format(context),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                if (_time != null)
                                  IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () =>
                                        setState(() => _time = null),
                                  ),
                                const Icon(Icons.access_time_outlined),
                              ],
                            ),
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime:
                                    _time ?? TimeOfDay.now(),
                              );
                              if (picked != null) {
                                setState(() => _time = picked);
                              }
                            },
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<int?>(
                            key: ValueKey<int?>(_paymentMethodId),
                            initialValue: _paymentMethodId,
                            decoration: InputDecoration(
                              labelText: l10n.transactionPaymentMethod,
                              border: const OutlineInputBorder(),
                            ),
                            items: <DropdownMenuItem<int?>>[
                              DropdownMenuItem<int?>(
                                child: Text(
                                  l10n.transactionPaymentMethodNone,
                                ),
                              ),
                              for (final method in methods)
                                DropdownMenuItem<int?>(
                                  value: method.id,
                                  child: Text(method.name),
                                ),
                            ],
                            onChanged: (int? value) =>
                                setState(() => _paymentMethodId = value),
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              onPressed: () async {
                                final created =
                                    await showPaymentMethodFormDialog(
                                      context,
                                    );
                                if (created == true && context.mounted) {
                                  // PaymentMethodsCubit already
                                  // reloaded; pick the newly created
                                  // method (highest id).
                                  final fresh = context
                                      .read<PaymentMethodsCubit>()
                                      .state
                                      .methods;
                                  if (fresh.isNotEmpty) {
                                    final newest = fresh.reduce(
                                      (a, b) => a.id > b.id ? a : b,
                                    );
                                    setState(
                                      () =>
                                          _paymentMethodId = newest.id,
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.add),
                              label: Text(l10n.paymentMethodsAddTitle),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _notesController,
                            decoration: InputDecoration(
                              labelText: l10n.transactionNotes,
                              border: const OutlineInputBorder(),
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 24),
                          BlocBuilder<
                            TransactionsCubit,
                            TransactionsState
                          >(
                            builder:
                                (
                                  BuildContext context,
                                  TransactionsState txState,
                                ) {
                                  return FilledButton(
                                    onPressed: txState.isSaving
                                        ? null
                                        : () => _save(context),
                                    child: txState.isSaving
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Text(l10n.commonSave),
                                  );
                                },
                          ),
                        ],
                      ),
                    );
                  },
            );
          },
        ),
      ),
    );
  }

  Future<void> _save(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    final amountMinor =
        Money.tryParseMajorToMinor(_amountController.text) ?? 0;
    final cubit = context.read<TransactionsCubit>();
    final time = _time == null
        ? null
        : '${_time!.hour.toString().padLeft(2, '0')}:'
              '${_time!.minute.toString().padLeft(2, '0')}';
    final description = _descriptionController.text.trim();
    final notes = _notesController.text.trim();
    final result = widget.existing == null
        ? await cubit.addTransaction(
            type: _type,
            amountMinor: amountMinor,
            categoryId: _categoryId!,
            title: _titleController.text.trim(),
            date: _date,
            description: description.isEmpty ? null : description,
            time: time,
            paymentMethodId: _paymentMethodId,
            notes: notes.isEmpty ? null : notes,
          )
        : await cubit.updateTransaction(
            id: widget.existing!.id,
            type: _type,
            amountMinor: amountMinor,
            categoryId: _categoryId!,
            title: _titleController.text.trim(),
            date: _date,
            description: description.isEmpty ? null : description,
            time: time,
            paymentMethodId: _paymentMethodId,
            notes: notes.isEmpty ? null : notes,
          );
    if (!context.mounted) return;
    if (result == null) return; // Error already shown by the listener.
    if (result.wasClosedPeriod) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.transactionsClosedPeriodWarning)),
      );
    }
    Navigator.of(context).pop(true);
  }
}
