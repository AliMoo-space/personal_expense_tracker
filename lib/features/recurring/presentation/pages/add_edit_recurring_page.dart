import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/entities/category.dart';
import '../../../../domain/entities/recurring_transaction.dart';
import '../../../../domain/entities/transaction.dart';
import '../../../../domain/repositories/recurring_repository.dart';
import '../../../categories/presentation/cubit/categories_cubit.dart';
import '../../../categories/presentation/cubit/categories_state.dart';
import '../../../payment_methods/presentation/cubit/payment_methods_cubit.dart';
import '../../../payment_methods/presentation/cubit/payment_methods_state.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../cubit/recurring_cubit.dart';
import '../cubit/recurring_state.dart';

/// Form to add or edit a recurring transaction.
///
/// Saving runs generation right away, so a rule whose start date
/// is in the past creates its due transactions immediately — and
/// returns how many were created, so the caller can refresh the
/// transaction list. Pops with the [GenerationResult] on success,
/// or null when cancelled.
class AddEditRecurringPage extends StatefulWidget {
  const AddEditRecurringPage({super.key, this.existing});

  final RecurringTransaction? existing;

  @override
  State<AddEditRecurringPage> createState() => _AddEditRecurringPageState();
}

class _AddEditRecurringPageState extends State<AddEditRecurringPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  TransactionType _type = TransactionType.expense;
  int? _categoryId;
  int? _paymentMethodId;
  RecurrenceFrequency _frequency = RecurrenceFrequency.monthly;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _type = existing.type;
      _titleController.text = existing.title;
      _amountController.text = Money.toMajor(
        existing.amountMinor,
      ).toStringAsFixed(2);
      _categoryId = existing.categoryId;
      _paymentMethodId = existing.paymentMethodId;
      _frequency = existing.frequency;
      _startDate = existing.startDate;
      _endDate = existing.endDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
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
        title: Text(
          isEdit ? l10n.recurringEditTitle : l10n.recurringAddTitle,
        ),
      ),
      body: BlocListener<RecurringCubit, RecurringState>(
        listener: (BuildContext context, RecurringState state) {
          if (state.errorCode != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(periodErrorMessage(l10n, state.errorCode!)),
              ),
            );
            context.read<RecurringCubit>().clearError();
          }
        },
        child: BlocBuilder<CategoriesCubit, CategoriesState>(
          builder: (BuildContext context, CategoriesState catState) {
            final categoryType = _type == TransactionType.income
                ? CategoryType.income
                : CategoryType.expense;
            final categories = catState.categories
                .where((c) => c.type == categoryType)
                .toList();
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
                            controller: _titleController,
                            decoration: InputDecoration(
                              labelText: l10n.recurringTitleField,
                              border: const OutlineInputBorder(),
                            ),
                            textInputAction: TextInputAction.next,
                            validator: (String? value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.errorRecurringTitleRequired;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _amountController,
                            decoration: InputDecoration(
                              labelText: l10n.recurringAmount,
                              border: const OutlineInputBorder(),
                            ),
                            keyboardType:
                                const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                            textInputAction: TextInputAction.next,
                            validator: (String? value) {
                              final minor = Money.tryParseMajorToMinor(
                                value ?? '',
                              );
                              if (minor == null || minor <= 0) {
                                return l10n.errorRecurringAmountInvalid;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int>(
                            key: ValueKey<int?>(dropdownCategoryId),
                            initialValue: dropdownCategoryId,
                            decoration: InputDecoration(
                              labelText: l10n.recurringCategory,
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
                                ? l10n.errorRecurringCategoryRequired
                                : null,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int?>(
                            initialValue: _paymentMethodId,
                            decoration: InputDecoration(
                              labelText: l10n.recurringPaymentMethod,
                              border: const OutlineInputBorder(),
                            ),
                            items: <DropdownMenuItem<int?>>[
                              DropdownMenuItem<int?>(
                                value: null,
                                child: Text(l10n.transactionPaymentMethodNone),
                              ),
                              for (final method in methods)
                                DropdownMenuItem<int?>(
                                  value: method.id,
                                  child: Text(method.name),
                                ),
                            ],
                            onChanged: (int? value) => setState(
                              () => _paymentMethodId = value,
                            ),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<RecurrenceFrequency>(
                            initialValue: _frequency,
                            decoration: InputDecoration(
                              labelText: l10n.recurringFrequency,
                              border: const OutlineInputBorder(),
                            ),
                            items: <DropdownMenuItem<RecurrenceFrequency>>[
                              for (final frequency
                                  in RecurrenceFrequency.values)
                                DropdownMenuItem<RecurrenceFrequency>(
                                  value: frequency,
                                  child: Text(
                                    _frequencyLabel(l10n, frequency),
                                  ),
                                ),
                            ],
                            onChanged: (RecurrenceFrequency? value) {
                              if (value != null) {
                                setState(() => _frequency = value);
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.recurringStartDate),
                            subtitle: Text(dateFormat.format(_startDate)),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.calendar_month_outlined,
                              ),
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _startDate,
                                  firstDate: DateTime.now().subtract(
                                    const Duration(days: 365 * 5),
                                  ),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 365 * 5),
                                  ),
                                );
                                if (picked != null) {
                                  setState(() => _startDate = picked);
                                }
                              },
                            ),
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.recurringEndDate),
                            subtitle: Text(
                              _endDate == null
                                  ? l10n.recurringEndDateNone
                                  : dateFormat.format(_endDate!),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                if (_endDate != null)
                                  IconButton(
                                    icon: const Icon(Icons.clear),
                                    tooltip: l10n.recurringEndDateNone,
                                    onPressed: () =>
                                        setState(() => _endDate = null),
                                  ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.calendar_month_outlined,
                                  ),
                                  onPressed: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate:
                                          _endDate ?? _startDate,
                                      firstDate: _startDate,
                                      lastDate: DateTime.now().add(
                                        const Duration(days: 365 * 10),
                                      ),
                                    );
                                    if (picked != null) {
                                      setState(() => _endDate = picked);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _save,
                            child: Text(l10n.commonSave),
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

  String _frequencyLabel(
    AppLocalizations l10n,
    RecurrenceFrequency frequency,
  ) => switch (frequency) {
    RecurrenceFrequency.daily => l10n.recurringFrequencyDaily,
    RecurrenceFrequency.weekly => l10n.recurringFrequencyWeekly,
    RecurrenceFrequency.monthly => l10n.recurringFrequencyMonthly,
    RecurrenceFrequency.yearly => l10n.recurringFrequencyYearly,
  };

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    final amountMinor = Money.tryParseMajorToMinor(
      _amountController.text,
    );
    if (amountMinor == null || amountMinor <= 0 || _categoryId == null) {
      return;
    }
    if (_endDate != null && _endDate!.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            periodErrorMessage(l10n, 'recurring_end_before_start'),
          ),
        ),
      );
      return;
    }
    final cubit = context.read<RecurringCubit>();
    final result = await cubit.saveRule(
      id: widget.existing?.id,
      type: _type,
      title: _titleController.text.trim(),
      amountMinor: amountMinor,
      categoryId: _categoryId!,
      paymentMethodId: _paymentMethodId,
      frequency: _frequency,
      startDate: _startDate,
      endDate: _endDate,
    );
    if (!mounted) return;
    if (result != null) {
      Navigator.of(context).pop<GenerationResult>(result);
    }
  }
}
