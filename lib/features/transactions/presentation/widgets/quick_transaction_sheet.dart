import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import '../../../payment_methods/presentation/cubit/payment_methods_cubit.dart';
import '../../../payment_methods/presentation/cubit/payment_methods_state.dart';
import '../../../periods/presentation/cubit/periods_cubit.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';
import 'suggested_categories_dialog.dart';

/// Opens a lightweight modal bottom sheet (or centered dialog on wide screens)
/// for fast Expense or Income entry directly from the Home dashboard.
///
/// Reuses [TransactionsCubit.addTransaction] and existing category/payment
/// method flows without duplicating business logic. Returns `true` on save.
Future<bool?> showQuickTransactionSheet(
  BuildContext context, {
  required TransactionType type,
}) {
  assert(
    type == TransactionType.expense || type == TransactionType.income,
    'Quick entry supports expense and income transactions.',
  );
  final width = MediaQuery.sizeOf(context).width;
  if (width >= 600) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 480,
            maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.88,
          ),
          child: QuickTransactionSheet(type: type, isBottomSheet: false),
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
      final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.9;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Material(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            clipBehavior: Clip.antiAlias,
            child: QuickTransactionSheet(type: type, isBottomSheet: true),
          ),
        ),
      );
    },
  );
}

/// Compact quick-entry form for recording an expense or income from Home:
/// amount, short description, category, optional payment method (if any
/// active methods exist), and save.
class QuickTransactionSheet extends StatefulWidget {
  const QuickTransactionSheet({
    super.key,
    required this.type,
    this.isBottomSheet = true,
  });

  final TransactionType type;
  final bool isBottomSheet;

  @override
  State<QuickTransactionSheet> createState() => _QuickTransactionSheetState();
}

class _QuickTransactionSheetState extends State<QuickTransactionSheet> {
  static const int _compactCategoryLimit = 8;

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  int? _categoryId;
  int? _paymentMethodId;
  bool _showAllCategories = false;
  bool _showCategoryError = false;
  bool _submitting = false;
  String? _inlineError;

  CategoryType get _categoryType => widget.type == TransactionType.income
      ? CategoryType.income
      : CategoryType.expense;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final currencyCode = context.watch<SettingsCubit>().state.currencyCode;
    final allTransactions = context
        .watch<TransactionsCubit>()
        .state
        .transactions;
    final isExpense = widget.type == TransactionType.expense;
    final accent = isExpense
        ? theme.colorScheme.error
        : AppTheme.incomeOf(context);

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
                      methods.any((PaymentMethod m) => m.id == _paymentMethodId)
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
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        20,
                        8,
                        8,
                        8,
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: isExpense
                                  ? AppTheme.expenseSoftOf(context)
                                  : AppTheme.incomeSoftOf(context),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              isExpense
                                  ? Icons.north_east_rounded
                                  : Icons.south_west_rounded,
                              size: 18,
                              color: accent,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              isExpense
                                  ? l10n.homeAddExpense
                                  : l10n.homeAddIncome,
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
                                _QuickErrorBanner(message: _inlineError!),
                                const SizedBox(height: 12),
                              ],
                              TextFormField(
                                controller: _amountController,
                                autofocus: true,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: accent,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                                decoration: InputDecoration(
                                  labelText: l10n.transactionAmount,
                                  hintText: '0',
                                  hintStyle: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        color: theme
                                            .colorScheme
                                            .onSurfaceVariant
                                            .withValues(alpha: 0.4),
                                        fontFeatures: AppTheme.tabularFigures,
                                      ),
                                  filled: true,
                                  fillColor: theme
                                      .colorScheme
                                      .surfaceContainerHighest
                                      .withValues(alpha: 0.5),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  suffixIcon: Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      end: 12,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: theme
                                                .colorScheme
                                                .primaryContainer,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: Text(
                                            currencyCode,
                                            style: theme.textTheme.labelLarge
                                                ?.copyWith(
                                                  color:
                                                      theme.colorScheme.primary,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: const <TextInputFormatter>[
                                  AmountInputFormatter(),
                                ],
                                textInputAction: TextInputAction.next,
                                onChanged: (_) {
                                  if (_inlineError != null) {
                                    setState(() => _inlineError = null);
                                  }
                                },
                                validator: (String? value) {
                                  final minor = Money.tryParseMajorToMinor(
                                    value ?? '',
                                  );
                                  if (minor == null || minor <= 0) {
                                    return l10n.errorTransactionAmountInvalid;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _descriptionController,
                                maxLength: 200,
                                decoration: InputDecoration(
                                  labelText: l10n.quickEntryDescriptionHint,
                                  counterText: '',
                                  isDense: true,
                                ),
                                textInputAction: TextInputAction.done,
                              ),
                              const SizedBox(height: 16),
                              _QuickCategorySection(
                                categories: categories,
                                selectedCategoryId: selectedCategoryId,
                                showAll: _showAllCategories,
                                compactLimit: _compactCategoryLimit,
                                showError: _showCategoryError,
                                accentColor: accent,
                                onSelect: (int id) {
                                  setState(() {
                                    _categoryId = id;
                                    _showCategoryError = false;
                                    _inlineError = null;
                                  });
                                },
                                onToggleShowAll: () => setState(
                                  () =>
                                      _showAllCategories = !_showAllCategories,
                                ),
                                onCreateCategory: () =>
                                    _openCreateCategory(context),
                                onAddSuggested: () =>
                                    _openSuggestedCategories(context),
                              ),
                              if (methods.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 14),
                                DropdownButtonFormField<int?>(
                                  key: ValueKey<int?>(validMethodId),
                                  initialValue: validMethodId,
                                  decoration: InputDecoration(
                                    labelText: l10n.transactionPaymentMethod,
                                    isDense: true,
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
                              ],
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
                                          validMethodId,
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
        final newest = fresh.reduce(
          (Category a, Category b) => a.id > b.id ? a : b,
        );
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

  Future<void> _save(
    BuildContext context,
    List<Category> categories,
    int? selectedCategoryId,
    int? validMethodId,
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
    final description = _descriptionController.text.trim();
    final resolvedTitle = description.isNotEmpty
        ? description
        : selectedCategory.name;

    try {
      if (periodsCubit.state.overview.activePeriod == null) {
        final today = AppDates.startOfDay(DateTime.now());
        final started = await periodsCubit.startFirstPeriod(
          startDate: today,
          endDate: PeriodRules.defaultEndDateFor(today),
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
      final overview = periodsCubit.state.overview;
      final activePeriod = overview.activePeriod;
      final now = DateTime.now();
      final today = AppDates.startOfDay(now);
      final hasClosedEndingToday = overview.allSummaries.any(
        (s) =>
            !s.period.isActive &&
            s.period.endDate != null &&
            AppDates.startOfDay(s.period.endDate!) == today,
      );
      final effectiveDate =
          activePeriod != null &&
              hasClosedEndingToday &&
              today.isBefore(AppDates.startOfDay(activePeriod.startDate))
          ? AppDates.startOfDay(activePeriod.startDate)
          : now;
      final result = await cubit.addTransaction(
        type: widget.type,
        amountMinor: amountMinor,
        categoryId: selectedCategoryId,
        title: resolvedTitle,
        date: effectiveDate,
        description: description.isEmpty ? null : description,
        paymentMethodId: validMethodId,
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

class _QuickCategorySection extends StatelessWidget {
  const _QuickCategorySection({
    required this.categories,
    required this.selectedCategoryId,
    required this.showAll,
    required this.compactLimit,
    required this.showError,
    required this.accentColor,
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
  final Color accentColor;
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
              borderRadius: BorderRadius.circular(14),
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
                      child: _QuickCategoryChip(
                        category: category,
                        selected: category.id == selectedCategoryId,
                        accentColor: accentColor,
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
        const SizedBox(height: 6),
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

class _QuickCategoryChip extends StatelessWidget {
  const _QuickCategoryChip({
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

class _QuickErrorBanner extends StatelessWidget {
  const _QuickErrorBanner({required this.message});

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
