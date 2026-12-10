import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/utils/app_dates.dart';
import '../../../../domain/entities/category.dart';
import '../../../../domain/entities/financial_period.dart';
import '../../../../domain/entities/payment_method.dart';
import '../../../../domain/entities/transaction.dart';
import '../../../../domain/entities/transaction_filter.dart';
import '../../../../domain/services/transaction_stats.dart';
import '../../../categories/presentation/cubit/categories_cubit.dart';
import '../../../payment_methods/presentation/cubit/payment_methods_cubit.dart';
import '../../../periods/presentation/cubit/periods_cubit.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../common/widgets/empty_state.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_details_page.dart';

/// All transactions, grouped by date, with search and filters
/// (type, category, date range, period, payment method) and sorting
/// by date or amount. Tap a transaction for its details, edit and
/// delete (with confirmation).
class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencyCode = context.watch<SettingsCubit>().state.currencyCode;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.transactionsTitle),
        actions: <Widget>[
          BlocBuilder<TransactionsCubit, TransactionsState>(
            builder: (BuildContext context, TransactionsState state) {
              return PopupMenuButton<TransactionSort>(
                icon: const Icon(Icons.sort_outlined),
                tooltip: l10n.transactionsSort,
                onSelected: (TransactionSort sort) =>
                    context.read<TransactionsCubit>().setSort(sort),
                itemBuilder: (BuildContext context) =>
                    <PopupMenuEntry<TransactionSort>>[
                  _sortItem(
                    l10n.transactionsSortDateDesc,
                    TransactionSort.dateDesc,
                    state.filter.sort,
                  ),
                  _sortItem(
                    l10n.transactionsSortDateAsc,
                    TransactionSort.dateAsc,
                    state.filter.sort,
                  ),
                  _sortItem(
                    l10n.transactionsSortAmountDesc,
                    TransactionSort.amountDesc,
                    state.filter.sort,
                  ),
                  _sortItem(
                    l10n.transactionsSortAmountAsc,
                    TransactionSort.amountAsc,
                    state.filter.sort,
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<TransactionsCubit, TransactionsState>(
        builder: (BuildContext context, TransactionsState state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final periods = context
              .watch<PeriodsCubit>()
              .state
              .overview
              .allSummaries
              .map((s) => s.period)
              .toList();
          if (periods.isEmpty) {
            return EmptyState(
              icon: Icons.receipt_long_outlined,
              title: l10n.transactionsEmptyTitle,
              body: l10n.transactionsNoPeriod,
            );
          }
          final categories = context.watch<CategoriesCubit>().state.categories;
          final methods =
              context.watch<PaymentMethodsCubit>().state.activeMethods;
          final filtered = state.filteredTransactions;
          final groups = TransactionStats.groupByDay(filtered);
          return Column(
            children: <Widget>[
              _FilterBar(
                periods: periods,
                categories: categories,
                methods: methods,
              ),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off_outlined,
                        title: l10n.transactionsNoResults,
                        body: state.filter.isEmpty
                            ? l10n.transactionsEmptyBody
                            : l10n.transactionsClearFilters,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 96),
                        itemCount: groups.length,
                        itemBuilder: (BuildContext context, int index) {
                          final group = groups[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              DayHeader(
                                day: group.day,
                                netMinor: group.netMinor,
                                currencyCode: currencyCode,
                              ),
                              for (final transaction in group.transactions)
                                TransactionTile(
                                  transaction: transaction,
                                  category: categories
                                      .where(
                                        (c) => c.id == transaction.categoryId,
                                      )
                                      .firstOrNull,
                                  paymentMethod: methods
                                      .where(
                                        (m) =>
                                            m.id == transaction.paymentMethodId,
                                      )
                                      .firstOrNull,
                                  currencyCode: currencyCode,
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => TransactionDetailsPage(
                                        transaction: transaction,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  PopupMenuItem<TransactionSort> _sortItem(
    String label,
    TransactionSort value,
    TransactionSort current,
  ) =>
      PopupMenuItem<TransactionSort>(
        value: value,
        child: Row(
          children: <Widget>[
            if (value == current) const Icon(Icons.check, size: 18),
            if (value == current) const SizedBox(width: 8),
            Text(label),
          ],
        ),
      );
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.periods,
    required this.categories,
    required this.methods,
  });

  final List<FinancialPeriod> periods;
  final List<Category> categories;
  final List<PaymentMethod> methods;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final dateFormat = DateFormat.yMMMd(locale);
    return BlocBuilder<TransactionsCubit, TransactionsState>(
      builder: (BuildContext context, TransactionsState state) {
        final cubit = context.read<TransactionsCubit>();
        final filter = state.filter;
        return Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: l10n.transactionsSearchHint,
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                ),
                onChanged: cubit.setQuery,
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: <Widget>[
                  _TypeChip(
                    label: l10n.commonAll,
                    selected: filter.type == null,
                    onSelected: () => cubit.setTypeFilter(null),
                  ),
                  _TypeChip(
                    label: l10n.transactionsFilterIncome,
                    selected: filter.type == TransactionType.income,
                    onSelected: () =>
                        cubit.setTypeFilter(TransactionType.income),
                  ),
                  _TypeChip(
                    label: l10n.transactionsFilterExpense,
                    selected: filter.type == TransactionType.expense,
                    onSelected: () =>
                        cubit.setTypeFilter(TransactionType.expense),
                  ),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 180,
                    child: DropdownButtonFormField<int?>(
                      initialValue: filter.periodId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        hintText: l10n.transactionsFilterPeriod,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                      ),
                      items: <DropdownMenuItem<int?>>[
                        DropdownMenuItem<int?>(
                          child: Text(
                            l10n.transactionsFilterAllPeriods,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        for (final period in periods)
                          DropdownMenuItem<int?>(
                            value: period.id,
                            child: Text(
                              period.name,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                      ],
                      onChanged: (int? value) => cubit.setPeriodFilter(value),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 180,
                    child: DropdownButtonFormField<int?>(
                      initialValue: filter.categoryId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        hintText: l10n.transactionsFilterCategory,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                      ),
                      items: <DropdownMenuItem<int?>>[
                        DropdownMenuItem<int?>(
                          child: Text(
                            l10n.commonAll,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        for (final category in categories)
                          DropdownMenuItem<int?>(
                            value: category.id,
                            child: Text(
                              category.name,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                      ],
                      onChanged: (int? value) => cubit.setCategoryFilter(value),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 180,
                    child: DropdownButtonFormField<int?>(
                      initialValue: filter.paymentMethodId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        hintText: l10n.transactionsFilterPaymentMethod,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                      ),
                      items: <DropdownMenuItem<int?>>[
                        DropdownMenuItem<int?>(
                          child: Text(
                            l10n.commonAll,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        for (final method in methods)
                          DropdownMenuItem<int?>(
                            value: method.id,
                            child: Text(
                              method.name,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                      ],
                      onChanged: (int? value) =>
                          cubit.setPaymentMethodFilter(value),
                    ),
                  ),
                  const SizedBox(width: 4),
                  TextButton.icon(
                    onPressed: () async {
                      final range = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                        initialDateRange: filter.from != null
                            ? DateTimeRange(
                                start: filter.from!,
                                end: filter.to ?? filter.from!,
                              )
                            : null,
                      );
                      if (range != null) {
                        cubit.setDateRange(range.start, range.end);
                      }
                    },
                    icon: const Icon(Icons.date_range_outlined, size: 18),
                    label: Text(
                      filter.from == null
                          ? l10n.transactionsFilterDateFrom
                          : '${AppDates.format(dateFormat, filter.from!)}'
                              ' — ${AppDates.format(dateFormat, filter.to ?? filter.from!)}',
                    ),
                  ),
                  if (!filter.isEmpty)
                    TextButton(
                      onPressed: cubit.clearFilters,
                      child: Text(l10n.transactionsClearFilters),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
