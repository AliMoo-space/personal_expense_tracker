import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';
import '../../../common/widgets/app_snack_bar.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/entities/transaction.dart';
import '../../../categories/presentation/cubit/categories_cubit.dart';
import '../../../payment_methods/presentation/cubit/payment_methods_cubit.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/transactions_cubit.dart';
import 'add_edit_transaction_page.dart';

/// Read-only details of one transaction, with edit and delete
/// actions. Deleting asks for confirmation first. Pops with `true`
/// when the transaction was deleted or edited, so the caller can show
/// feedback (the cubits already reloaded by then).
class TransactionDetailsPage extends StatelessWidget {
  const TransactionDetailsPage({super.key, required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final dateFormat = DateFormat.yMMMMEEEEd(locale);
    final currencyCode = context.watch<SettingsCubit>().state.currencyCode;
    final category = context
        .watch<CategoriesCubit>()
        .state
        .categories
        .where((c) => c.id == transaction.categoryId)
        .firstOrNull;
    final paymentMethod = transaction.paymentMethodId == null
        ? null
        : context
            .watch<PaymentMethodsCubit>()
            .state
            .methods
            .where((m) => m.id == transaction.paymentMethodId)
            .firstOrNull;
    final isIncome = transaction.type == TransactionType.income;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.transactionDetailsTitle),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.commonEdit,
            onPressed: () async {
              final edited = await Navigator.of(context).push<bool>(
                MaterialPageRoute<bool>(
                  builder: (_) => AddEditTransactionPage(existing: transaction),
                ),
              );
              if (edited == true && context.mounted) {
                Navigator.of(context).pop(true);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.commonDelete,
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: <Widget>[
          Center(
            child: Column(
              children: <Widget>[
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  child: Icon(
                    CategoryIcons.fromName(category?.icon ?? 'circle'),
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  transaction.title,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  '${isIncome ? '+' : '−'} '
                  '${Money.format(transaction.amountMinor, currencyCode: currencyCode)}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isIncome
                            ? AppTheme.incomeOf(context)
                            : Theme.of(context).colorScheme.error,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _Row(
            label: l10n.transactionType,
            value: isIncome
                ? l10n.transactionsFilterIncome
                : l10n.transactionsFilterExpense,
            color: isIncome
                ? AppTheme.incomeOf(context)
                : Theme.of(context).colorScheme.error,
          ),
          const Divider(height: 1),
          _Row(
            label: l10n.transactionCategory,
            value: category?.name ?? l10n.transactionUnknownCategory,
          ),
          const Divider(height: 1),
          _Row(
            label: l10n.transactionDate,
            value: AppDates.format(dateFormat, transaction.date),
          ),
          const Divider(height: 1),
          if (transaction.time != null) ...<Widget>[
            _Row(label: l10n.transactionTime, value: transaction.time!),
            const Divider(height: 1),
          ],
          _Row(
            label: l10n.transactionPaymentMethod,
            value: paymentMethod?.name ?? l10n.transactionPaymentMethodNone,
          ),
          const Divider(height: 1),
          if (transaction.description != null &&
              transaction.description!.isNotEmpty) ...<Widget>[
            _Row(
              label: l10n.transactionDescription,
              value: transaction.description!,
            ),
            const Divider(height: 1),
          ],
          if (transaction.notes != null &&
              transaction.notes!.isNotEmpty) ...<Widget>[
            _Row(label: l10n.transactionNotes, value: transaction.notes!),
            const Divider(height: 1),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.transactionsDeleteTitle),
        content: Text(l10n.transactionsDeleteBody),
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
    final deleted = await context
        .read<TransactionsCubit>()
        .deleteTransaction(transaction.id);
    if (!context.mounted) return;
    if (deleted) {
      Navigator.of(context).pop(true);
    } else {
      showErrorSnackBar(
        context,
        periodErrorMessage(
          l10n,
          context.read<TransactionsCubit>().state.errorCode ?? 'error_generic',
        ),
      );
    }
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: color,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
