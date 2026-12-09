import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/entities/category.dart';
import '../../../../domain/entities/payment_method.dart';
import '../../../../domain/entities/transaction.dart';

/// One transaction row: category icon in its color, title, date/time
/// and payment method, and the signed amount (pine for income, coral
/// for expense, from the theme).
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.category,
    required this.paymentMethod,
    required this.currencyCode,
    this.onTap,
  });

  final Transaction transaction;
  final Category? category;
  final PaymentMethod? paymentMethod;
  final String currencyCode;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isIncome = transaction.type == TransactionType.income;
    final color = category == null
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : Color(category!.color);
    final amountStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
      fontWeight: FontWeight.bold,
      color: isIncome
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).colorScheme.error,
    );
    final subtitle = <String>[
      if (transaction.time != null) transaction.time!,
      if (paymentMethod != null) paymentMethod!.name,
    ].join(', ');
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(
          CategoryIcons.fromName(category?.icon ?? 'circle'),
          color: color,
        ),
      ),
      title: Text(transaction.title),
      subtitle: Text(
        [
          category?.name ?? l10n.transactionUnknownCategory,
          if (subtitle.isNotEmpty) subtitle,
        ].join(', '),
      ),
      trailing: Text(
        '${isIncome ? '+' : '−'} '
        '${Money.format(transaction.amountMinor, currencyCode: currencyCode)}',
        style: amountStyle,
      ),
      onTap: onTap,
    );
  }
}

/// Small date header used above a day's transactions.
class DayHeader extends StatelessWidget {
  const DayHeader({super.key, required this.day, required this.netMinor, required this.currencyCode});

  final DateTime day;
  final int netMinor;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final dateFormat = DateFormat.yMMMMEEEEd(locale);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Text(
              dateFormat.format(day),
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            Money.format(netMinor, currencyCode: currencyCode),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
