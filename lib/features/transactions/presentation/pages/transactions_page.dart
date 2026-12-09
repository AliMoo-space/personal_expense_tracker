import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../common/widgets/empty_state.dart';

/// Transactions list placeholder (Phase 1). Full list, search, filters,
/// add/edit/delete are built in Phase 3.
class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.transactionsTitle)),
      body: EmptyState(
        icon: Icons.receipt_long_outlined,
        title: l10n.transactionsEmptyTitle,
        body: l10n.transactionsEmptyBody,
      ),
    );
  }
}
