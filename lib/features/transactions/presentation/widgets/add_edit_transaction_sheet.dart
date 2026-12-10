import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/digits.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/entities/category.dart';
import '../../../../domain/entities/payment_method.dart';
import '../../../../domain/entities/transaction.dart';
import '../../../../domain/services/period_rules.dart';
import '../../../categories/presentation/cubit/categories_cubit.dart';
import '../../../categories/presentation/cubit/categories_state.dart';
import '../../../categories/presentation/widgets/category_form_dialog.dart';
import '../../../common/widgets/type_toggle.dart';
import '../../../payment_methods/presentation/cubit/payment_methods_cubit.dart';
import '../../../payment_methods/presentation/cubit/payment_methods_state.dart';
import '../../../payment_methods/presentation/widgets/payment_method_form_dialog.dart';
import '../../../periods/presentation/cubit/periods_cubit.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';
import 'suggested_categories_dialog.dart';

/// Opens the Add / Edit transaction modal above the current screen without
/// losing the underlying screen's state.
///
/// Uses an expandable Modal Bottom Sheet on phones (`width < 600`) and a
/// centered Dialog on wider screens (`width >= 600`). Returns `true` when
/// the transaction was saved successfully.
Future<bool?> showAddEditTransactionSheet(
  BuildContext context, {
  Transaction? existing,
}) {
  final width = MediaQuery.sizeOf(context).width;
  if (width >= 600) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 520,
            maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.9,
          ),
          child: AddEditTransactionSheet(
            existing: existing,
            isBottomSheet: false,
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final theme = Theme.of(sheetContext);
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.92;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Material(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            clipBehavior: Clip.antiAlias,
            child: AddEditTransactionSheet(
              existing: existing,
              isBottomSheet: true,
            ),
          ),
        ),
      );
    },
  );
}

/// Fast, Soft-Minimal form for adding or editing a transaction.
///
/// Ideal add flow takes 5 steps:
/// 1. Open modal
/// 2. Choose Expense (default) / Income
/// 3. Enter amount
/// 4. Pick category from compact grid
/// 5. Tap "Save transaction"
///
/// Optional details (title, description, date, time, payment method, notes)
/// live inside a collapsible "Additional details" section. When the title is
/// left empty, the selected category's name is used as the transaction title.
class AddEditTransactionSheet extends StatefulWidget {
  const AddEditTransactionSheet({
    super.key,
    this.existing,
    this.isBottomSheet = true,
  });

  /// Null for "add", set for "edit".
  final Transaction? existing;
  final bool isBottomSheet;

  @override
  State<AddEditTransactionSheet> createState() =>
      _AddEditTransactionSheetState();
}

class _AddEditTransactionSheetState extends State<AddEditTransactionSheet> {
  static const int _compactCategoryLimit = 8;

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();

  late TransactionType _type;
  int? _categoryId;
  int? _paymentMethodId;
  late DateTime _date;
  TimeOfDay? _time;

  bool _showAdditionalDetails = false;
  bool _showAllCategories = false;
  bool _showCategoryError = false;
  bool _submitting = false;
  String? _inlineError;

  bool get _isEdit => widget.existing != null;

  CategoryType get _categoryType => switch (_type) {
    TransactionType.income => CategoryType.income,
    TransactionType.expense => CategoryType.expense,
    TransactionType.savings => CategoryType.savings,
  };

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing == null) {
      _type = TransactionType.expense;
      final now = DateTime.now();
      final today = AppDates.startOfDay(now);
      final overview = context.read<PeriodsCubit>().state.overview;
      final activePeriod = overview.activePeriod;
      final hasClosedEndingToday = overview.allSummaries.any(
        (s) =>
            !s.period.isActive &&
            s.period.endDate != null &&
            AppDates.startOfDay(s.period.endDate!) == today,
      );
      _date =
          activePeriod != null &&
              hasClosedEndingToday &&
              today.isBefore(AppDates.startOfDay(activePeriod.startDate))
          ? AppDates.startOfDay(activePeriod.startDate)
          : now;
      _showAdditionalDetails = false;
    } else {
      _type = existing.type;
      _amountController.text = _formatEditableAmount(existing.amountMinor);
      _titleController.text = existing.title;
      _descriptionController.text = existing.description ?? '';
      _notesController.text = existing.notes ?? '';
      _categoryId = existing.categoryId;
      _paymentMethodId = existing.paymentMethodId;
      _date = existing.date;
      _time = _parseStoredTime(existing.time);
      _showAdditionalDetails = true;
    }
  }

  String _formatEditableAmount(int amountMinor) {
    if (amountMinor % Money.minorUnitsPerMajor == 0) {
      return '${amountMinor ~/ Money.minorUnitsPerMajor}';
    }
    return Money.toMajor(amountMinor).toStringAsFixed(2);
  }

  TimeOfDay? _parseStoredTime(String? raw) {
    if (raw == null) return null;
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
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
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final dateFormat = DateFormat.yMMMd(locale);
    final currencyCode = context.watch<SettingsCubit>().state.currencyCode;
    final allTransactions = context
        .watch<TransactionsCubit>()
        .state
        .transactions;

    return BlocListener<TransactionsCubit, TransactionsState>(
      listenWhen: (TransactionsState previous, TransactionsState current) =>
          current.errorCode != null && current.errorCode != previous.errorCode,
      listener: (BuildContext context, TransactionsState state) {
        if (state.errorCode != null) {
          setState(() {
            _inlineError = periodErrorMessage(l10n, state.errorCode!);
          });
          context.read<TransactionsCubit>().clearError();
        }
      },
      child: BlocBuilder<CategoriesCubit, CategoriesState>(
        builder: (BuildContext context, CategoriesState catState) {
          final categories = _sortedCategories(
            catState.categories
                .where((Category c) => c.type == _categoryType)
                .toList(),
            allTransactions,
          );
          final categoryIds = categories.map((Category c) => c.id).toSet();
          final selectedCategoryId =
              _categoryId != null && categoryIds.contains(_categoryId)
              ? _categoryId
              : null;

          return BlocBuilder<PaymentMethodsCubit, PaymentMethodsState>(
            builder: (BuildContext context, PaymentMethodsState pmState) {
              final methods = pmState.activeMethods;
              final validMethodId =
                  _paymentMethodId != null &&
                      methods.any((m) => m.id == _paymentMethodId)
                  ? _paymentMethodId
                  : null;

              return SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (widget.isBottomSheet)
                      Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 2),
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              _isEdit
                                  ? l10n.transactionEditTitle
                                  : l10n.transactionAddTitle,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            tooltip: l10n.commonClose,
                            onPressed: () => Navigator.of(context).pop(false),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Flexible(
                      child: Form(
                        key: _formKey,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              if (_inlineError != null) ...<Widget>[
                                _InlineErrorBanner(message: _inlineError!),
                                const SizedBox(height: 12),
                              ],
                              TypeToggle(
                                selected: _type,
                                onChanged: (TransactionType type) {
                                  if (type == _type) return;
                                  setState(() {
                                    _type = type;
                                    _categoryId = null;
                                    _showCategoryError = false;
                                    _showAllCategories = false;
                                    _inlineError = null;
                                  });
                                },
                                expenseLabel: l10n.transactionsFilterExpense,
                                incomeLabel: l10n.transactionsFilterIncome,
                                savingsLabel: l10n.transactionsFilterSavings,
                              ),
                              if (_type == TransactionType.savings) ...<Widget>[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primaryContainer
                                        .withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.28),
                                    ),
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      Icon(
                                        Icons.savings_outlined,
                                        size: 18,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          l10n.transactionSavingsHint,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onPrimaryContainer,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              _AmountField(
                                controller: _amountController,
                                currencyCode: currencyCode,
                                type: _type,
                                label: l10n.transactionAmount,
                                invalidMessage:
                                    l10n.errorTransactionAmountInvalid,
                                onChanged: () {
                                  if (_inlineError != null) {
                                    setState(() => _inlineError = null);
                                  }
                                },
                              ),
                              const SizedBox(height: 18),
                              _CategorySection(
                                categories: categories,
                                selectedCategoryId: selectedCategoryId,
                                showAll: _showAllCategories,
                                compactLimit: _compactCategoryLimit,
                                showError: _showCategoryError,
                                type: _type,
                                onSelect: (int id) {
                                  setState(() {
                                    _categoryId = id;
                                    _showCategoryError = false;
                                    _inlineError = null;
                                  });
                                },
                                onToggleShowAll: () {
                                  setState(() {
                                    _showAllCategories = !_showAllCategories;
                                  });
                                },
                                onCreateCategory: () =>
                                    _openCreateCategory(context),
                                onAddSuggested: () =>
                                    _openSuggestedCategories(context),
                              ),
                              const SizedBox(height: 16),
                              _AdditionalDetailsSection(
                                expanded: _showAdditionalDetails,
                                onToggle: () => setState(
                                  () => _showAdditionalDetails =
                                      !_showAdditionalDetails,
                                ),
                                dateLabel: AppDates.format(dateFormat, _date),
                                timeLabel: _time == null
                                    ? l10n.transactionTimeNone
                                    : Digits.normalize(_time!.format(context)),
                                hasTime: _time != null,
                                titleController: _titleController,
                                descriptionController: _descriptionController,
                                notesController: _notesController,
                                paymentMethods: methods,
                                selectedPaymentMethodId: validMethodId,
                                onPickDate: () => _pickDate(context),
                                onPickTime: () => _pickTime(context),
                                onClearTime: () => setState(() => _time = null),
                                onPaymentMethodChanged: (int? value) =>
                                    setState(() => _paymentMethodId = value),
                                onCreatePaymentMethod: () =>
                                    _openCreatePaymentMethod(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: BlocBuilder<TransactionsCubit, TransactionsState>(
                        builder:
                            (BuildContext context, TransactionsState txState) {
                              final busy = txState.isSaving || _submitting;
                              return SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: FilledButton(
                                  onPressed: busy
                                      ? null
                                      : () => _save(
                                          context,
                                          categories,
                                          selectedCategoryId,
                                        ),
                                  child: busy
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(l10n.transactionSaveButton),
                                ),
                              );
                            },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Orders categories by usage frequency in real transactions first, then
  /// alphabetically, so the user's most-used categories appear first.
  List<Category> _sortedCategories(
    List<Category> categories,
    List<Transaction> transactions,
  ) {
    if (categories.length <= 1) return categories;
    final counts = <int, int>{};
    for (final tx in transactions) {
      counts[tx.categoryId] = (counts[tx.categoryId] ?? 0) + 1;
    }
    final sorted = List<Category>.of(categories)
      ..sort((Category a, Category b) {
        final byCount = (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0);
        if (byCount != 0) return byCount;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return sorted;
  }

  Future<void> _openCreateCategory(BuildContext context) async {
    final created = await showCategoryFormDialog(context, type: _categoryType);
    if (created == true && context.mounted) {
      final fresh = context
          .read<CategoriesCubit>()
          .state
          .categories
          .where((Category c) => c.type == _categoryType)
          .toList();
      if (fresh.isNotEmpty) {
        final newest = fresh.reduce((Category a, Category b) =>
            a.id > b.id ? a : b);
        setState(() {
          _categoryId = newest.id;
          _showCategoryError = false;
          _inlineError = null;
        });
      }
    }
  }

  Future<void> _openSuggestedCategories(BuildContext context) async {
    final createdIds = await showSuggestedCategoriesDialog(
      context,
      type: _categoryType,
    );
    if (createdIds != null && createdIds.isNotEmpty && mounted) {
      setState(() {
        _categoryId ??= createdIds.first;
        _showCategoryError = false;
        _inlineError = null;
      });
    }
  }

  Future<void> _openCreatePaymentMethod(BuildContext context) async {
    final created = await showPaymentMethodFormDialog(context);
    if (created == true && context.mounted) {
      final fresh = context.read<PaymentMethodsCubit>().state.methods;
      if (fresh.isNotEmpty) {
        final newest = fresh.reduce((a, b) => a.id > b.id ? a : b);
        setState(() => _paymentMethodId = newest.id);
      }
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _date = AppDates.startOfDay(picked);
        _inlineError = null;
      });
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null && mounted) {
      setState(() => _time = picked);
    }
  }

  Future<void> _save(
    BuildContext context,
    List<Category> categories,
    int? selectedCategoryId,
  ) async {
    if (_submitting) return;
    final formValid = _formKey.currentState?.validate() ?? false;
    final hasCategory = selectedCategoryId != null;
    if (!hasCategory) {
      setState(() => _showCategoryError = true);
    }
    if (!formValid || !hasCategory) return;

    final selectedCategory = categories
        .where((Category c) => c.id == selectedCategoryId)
        .firstOrNull;
    if (selectedCategory == null) {
      setState(() => _showCategoryError = true);
      return;
    }

    setState(() {
      _submitting = true;
      _inlineError = null;
    });

    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<TransactionsCubit>();
    final periodsCubit = context.read<PeriodsCubit>();
    final defaultOpeningMinor =
        context.read<SettingsCubit>().state.defaultOpeningBalanceMinor;
    final amountMinor = Money.tryParseMajorToMinor(_amountController.text) ?? 0;
    final typedTitle = _titleController.text.trim();
    final resolvedTitle =
        typedTitle.isNotEmpty ? typedTitle : selectedCategory.name;
    final time = _time == null
        ? null
        : '${_time!.hour.toString().padLeft(2, '0')}:'
            '${_time!.minute.toString().padLeft(2, '0')}';
    final description = _descriptionController.text.trim();
    final notes = _notesController.text.trim();

    try {
      if (widget.existing == null &&
          periodsCubit.state.overview.activePeriod == null) {
        final today = AppDates.startOfDay(DateTime.now());
        final txDay = AppDates.startOfDay(_date);
        final start = txDay.isBefore(today) ? txDay : today;
        final started = await periodsCubit.startFirstPeriod(
          startDate: start,
          endDate: PeriodRules.defaultEndDateFor(start),
          openingBalanceMinor: defaultOpeningMinor,
        );
        if (!context.mounted) return;
        if (!started) {
          final code = periodsCubit.state.errorCode ?? 'error_generic';
          setState(() => _inlineError = periodErrorMessage(l10n, code));
          periodsCubit.clearError();
          return;
        }
      }
      final result = widget.existing == null
          ? await cubit.addTransaction(
              type: _type,
              amountMinor: amountMinor,
              categoryId: selectedCategoryId,
              title: resolvedTitle,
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
              categoryId: selectedCategoryId,
              title: resolvedTitle,
              date: _date,
              description: description.isEmpty ? null : description,
              time: time,
              paymentMethodId: _paymentMethodId,
              notes: notes.isEmpty ? null : notes,
            );
      if (!context.mounted) return;
      if (result == null) {
        final code = cubit.state.errorCode;
        if (code != null) {
          setState(() => _inlineError = periodErrorMessage(l10n, code));
          cubit.clearError();
        }
        return;
      }
      if (result.wasClosedPeriod) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.transactionsClosedPeriodWarning)),
        );
      }
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }
}

class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.controller,
    required this.currencyCode,
    required this.type,
    required this.label,
    required this.invalidMessage,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String currencyCode;
  final TransactionType type;
  final String label;
  final String invalidMessage;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = switch (type) {
      TransactionType.income => AppTheme.incomeOf(context),
      TransactionType.expense => theme.colorScheme.error,
      TransactionType.savings => theme.colorScheme.primary,
    };
    return TextFormField(
      controller: controller,
      textAlign: TextAlign.center,
      style: theme.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: accent,
        fontFeatures: AppTheme.tabularFigures,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: '0',
        hintStyle: theme.textTheme.headlineMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
          fontFeatures: AppTheme.tabularFigures,
        ),
        filled: true,
        fillColor: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.5,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        suffixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  currencyCode,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: const <TextInputFormatter>[AmountInputFormatter()],
      textInputAction: TextInputAction.done,
      onChanged: (_) => onChanged(),
      validator: (String? value) {
        final minor = Money.tryParseMajorToMinor(value ?? '');
        if (minor == null || minor <= 0) {
          return invalidMessage;
        }
        return null;
      },
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.categories,
    required this.selectedCategoryId,
    required this.showAll,
    required this.compactLimit,
    required this.showError,
    required this.type,
    required this.onSelect,
    required this.onToggleShowAll,
    required this.onCreateCategory,
    required this.onAddSuggested,
  });

  final List<Category> categories;
  final int? selectedCategoryId;
  final bool showAll;
  final int compactLimit;
  final bool showError;
  final TransactionType type;
  final ValueChanged<int> onSelect;
  final VoidCallback onToggleShowAll;
  final VoidCallback onCreateCategory;
  final VoidCallback onAddSuggested;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasOverflow = categories.length > compactLimit;
    final visible = showAll || !hasOverflow
        ? categories
        : categories.take(compactLimit).toList();
    // Ensure a selected category outside the top N stays visible.
    if (!showAll &&
        selectedCategoryId != null &&
        !visible.any((Category c) => c.id == selectedCategoryId)) {
      final selected = categories
          .where((Category c) => c.id == selectedCategoryId)
          .firstOrNull;
      if (selected != null) {
        visible[visible.length - 1] = selected;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.transactionCategory,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (hasOverflow)
              TextButton(
                onPressed: onToggleShowAll,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(
                  showAll
                      ? l10n.transactionFewerCategories
                      : '${l10n.transactionAllCategories} (${categories.length})',
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (categories.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              l10n.transactionNoCategoriesForType,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              const spacing = 8.0;
              final columns = constraints.maxWidth >= 340 ? 4 : 3;
              final itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: <Widget>[
                  for (final category in visible)
                    SizedBox(
                      width: itemWidth,
                      child: _CategoryChipTile(
                        category: category,
                        selected: category.id == selectedCategoryId,
                        accentColor: type == TransactionType.income
                            ? AppTheme.incomeOf(context)
                            : theme.colorScheme.primary,
                        onTap: () => onSelect(category.id),
                      ),
                    ),
                ],
              );
            },
          ),
        if (showError)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.errorTransactionCategoryRequired,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: <Widget>[
            TextButton.icon(
              onPressed: onCreateCategory,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.transactionAddCategory),
            ),
            TextButton.icon(
              onPressed: onAddSuggested,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              icon: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: Text(l10n.transactionAddSuggestedCategories),
            ),
          ],
        ),
      ],
    );
  }
}

class _CategoryChipTile extends StatelessWidget {
  const _CategoryChipTile({
    required this.category,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  final Category category;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryColor = Color(category.color);
    return Material(
      color: selected
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? accentColor : Colors.transparent,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: selected
                      ? accentColor.withValues(alpha: 0.16)
                      : categoryColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  CategoryIcons.fromName(category.icon),
                  size: 18,
                  color: selected ? accentColor : categoryColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: selected
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurface,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdditionalDetailsSection extends StatelessWidget {
  const _AdditionalDetailsSection({
    required this.expanded,
    required this.onToggle,
    required this.dateLabel,
    required this.timeLabel,
    required this.hasTime,
    required this.titleController,
    required this.descriptionController,
    required this.notesController,
    required this.paymentMethods,
    required this.selectedPaymentMethodId,
    required this.onPickDate,
    required this.onPickTime,
    required this.onClearTime,
    required this.onPaymentMethodChanged,
    required this.onCreatePaymentMethod,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final String dateLabel;
  final String timeLabel;
  final bool hasTime;
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final TextEditingController notesController;
  final List<PaymentMethod> paymentMethods;
  final int? selectedPaymentMethodId;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;
  final VoidCallback onClearTime;
  final ValueChanged<int?> onPaymentMethodChanged;
  final VoidCallback onCreatePaymentMethod;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.tune_outlined,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.transactionAdditionalDetails,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (!expanded)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: Text(
                        dateLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextFormField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: l10n.transactionTitleField,
                      hintText: l10n.transactionTitleOptionalHint,
                      isDense: true,
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descriptionController,
                    decoration: InputDecoration(
                      labelText: l10n.transactionDescription,
                      isDense: true,
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: theme.colorScheme.outline),
                    ),
                    title: Text(l10n.transactionDate),
                    subtitle: Text(dateLabel),
                    trailing: Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    onTap: onPickDate,
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: theme.colorScheme.outline),
                    ),
                    title: Text(l10n.transactionTime),
                    subtitle: Text(timeLabel),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (hasTime)
                          IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: onClearTime,
                          ),
                        Icon(
                          Icons.access_time_outlined,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ),
                    onTap: onPickTime,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int?>(
                    key: ValueKey<int?>(selectedPaymentMethodId),
                    initialValue: selectedPaymentMethodId,
                    decoration: InputDecoration(
                      labelText: l10n.transactionPaymentMethod,
                      isDense: true,
                    ),
                    items: <DropdownMenuItem<int?>>[
                      DropdownMenuItem<int?>(
                        child: Text(l10n.transactionPaymentMethodNone),
                      ),
                      for (final method in paymentMethods)
                        DropdownMenuItem<int?>(
                          value: method.id,
                          child: Text(method.name),
                        ),
                    ],
                    onChanged: onPaymentMethodChanged,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: onCreatePaymentMethod,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n.paymentMethodsAddTitle),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: notesController,
                    decoration: InputDecoration(
                      labelText: l10n.transactionNotes,
                      isDense: true,
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  const _InlineErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.error.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.error_outline, size: 18, color: theme.colorScheme.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
