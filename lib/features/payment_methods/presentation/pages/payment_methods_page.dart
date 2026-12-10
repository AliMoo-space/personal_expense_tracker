import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';
import '../../../common/widgets/app_snack_bar.dart';

import '../../../../core/utils/category_icons.dart';
import '../../../../domain/entities/payment_method.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../../../common/widgets/empty_state.dart';
import '../cubit/payment_methods_cubit.dart';
import '../cubit/payment_methods_state.dart';
import '../widgets/payment_method_form_dialog.dart';

/// Manage payment methods: add, rename, change type, enable/disable.
/// Methods are disabled rather than deleted so old transactions keep
/// their link. No real banking integration.
class PaymentMethodsPage extends StatelessWidget {
  const PaymentMethodsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.paymentMethodsTitle),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.commonAdd,
            onPressed: () => _showFormDialog(context),
          ),
        ],
      ),
      body: BlocListener<PaymentMethodsCubit, PaymentMethodsState>(
        listener: (BuildContext context, PaymentMethodsState state) {
          if (state.errorCode != null) {
            showErrorSnackBar(
                context, periodErrorMessage(l10n, state.errorCode!));
            context.read<PaymentMethodsCubit>().clearError();
          }
        },
        child: BlocBuilder<PaymentMethodsCubit, PaymentMethodsState>(
          builder: (BuildContext context, PaymentMethodsState state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.methods.isEmpty) {
              return EmptyState(
                icon: Icons.payments_outlined,
                title: l10n.paymentMethodsEmptyTitle,
                body: l10n.paymentMethodsEmptyBody,
                action: FilledButton.icon(
                  onPressed: () => _showFormDialog(context),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.paymentMethodsAddTitle),
                ),
              );
            }
            return ListView.builder(
              itemCount: state.methods.length,
              itemBuilder: (BuildContext context, int index) {
                final method = state.methods[index];
                final theme = Theme.of(context);
                final muted = !method.isActive;
                return Column(
                  children: <Widget>[
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: muted
                            ? theme.colorScheme.surfaceContainerHighest
                            : theme.colorScheme.primaryContainer,
                        child: Icon(
                          CategoryIcons.paymentMethodIcon(method.type.name),
                          color: muted
                              ? theme.colorScheme.onSurfaceVariant
                              : theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      title: Text(
                        method.name,
                        style: muted
                            ? TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                              )
                            : null,
                      ),
                      subtitle: Text(
                        [
                          paymentMethodTypeLabel(l10n, method.type),
                          if (!method.isActive) l10n.paymentMethodsDisabled,
                        ].join(' · '),
                        style: muted
                            ? TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                              )
                            : null,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            tooltip: l10n.commonEdit,
                            onPressed: () =>
                                _showFormDialog(context, existing: method),
                          ),
                          Switch(
                            value: method.isActive,
                            onChanged: (bool value) => context
                                .read<PaymentMethodsCubit>()
                                .setActive(method.id, value),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _showFormDialog(
    BuildContext context, {
    PaymentMethod? existing,
  }) async {
    final saved = await showPaymentMethodFormDialog(
      context,
      existing: existing,
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)!.paymentMethodsSaved)),
      );
    }
  }
}
