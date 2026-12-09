import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/utils/category_icons.dart';
import '../../../../domain/entities/payment_method.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../../../common/widgets/empty_state.dart';
import '../cubit/payment_methods_cubit.dart';
import '../cubit/payment_methods_state.dart';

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
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(periodErrorMessage(l10n, state.errorCode!)),
              ),
            );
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
              );
            }
            return ListView.builder(
              itemCount: state.methods.length,
              itemBuilder: (BuildContext context, int index) {
                final method = state.methods[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    child: Icon(
                      CategoryIcons.paymentMethodIcon(method.type.name),
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                  title: Text(method.name),
                  subtitle: Text(
                    [
                      _typeLabel(l10n, method.type),
                      if (!method.isActive) l10n.paymentMethodsDisabled,
                    ].join(' · '),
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
                );
              },
            );
          },
        ),
      ),
    );
  }

  static String _typeLabel(
    AppLocalizations l10n,
    PaymentMethodType type,
  ) => switch (type) {
    PaymentMethodType.cash => l10n.paymentMethodsTypeCash,
    PaymentMethodType.bank => l10n.paymentMethodsTypeBank,
    PaymentMethodType.credit => l10n.paymentMethodsTypeCredit,
    PaymentMethodType.debit => l10n.paymentMethodsTypeDebit,
    PaymentMethodType.wallet => l10n.paymentMethodsTypeWallet,
    PaymentMethodType.other => l10n.paymentMethodsTypeOther,
  };

  Future<void> _showFormDialog(
    BuildContext context, {
    PaymentMethod? existing,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(
      text: existing?.name ?? '',
    );
    var type = existing?.type ?? PaymentMethodType.cash;
    final saved = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) =>
            AlertDialog(
              title: Text(
                existing == null
                    ? l10n.paymentMethodsAddTitle
                    : l10n.paymentMethodsEditTitle,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextFormField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: l10n.paymentMethodsName,
                      border: const OutlineInputBorder(),
                    ),
                    autofocus: true,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<PaymentMethodType>(
                    key: ValueKey<PaymentMethodType>(type),
                    initialValue: type,
                    decoration: InputDecoration(
                      labelText: l10n.paymentMethodsType,
                      border: const OutlineInputBorder(),
                    ),
                    items: <DropdownMenuItem<PaymentMethodType>>[
                      for (final t in PaymentMethodType.values)
                        DropdownMenuItem<PaymentMethodType>(
                          value: t,
                          child: Text(_typeLabel(l10n, t)),
                        ),
                    ],
                    onChanged: (PaymentMethodType? value) {
                      if (value != null) {
                        setDialogState(() => type = value);
                      }
                    },
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(l10n.commonCancel),
                ),
                FilledButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            periodErrorMessage(
                              l10n,
                              'payment_method_name_required',
                            ),
                          ),
                        ),
                      );
                      return;
                    }
                    final cubit = context.read<PaymentMethodsCubit>();
                    final ok = existing == null
                        ? await cubit.addPaymentMethod(
                            name: name,
                            type: type,
                          )
                        : await cubit.updatePaymentMethod(
                            id: existing.id,
                            name: name,
                            type: type,
                          );
                    if (!context.mounted) return;
                    if (ok) {
                      Navigator.of(dialogContext).pop(true);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            periodErrorMessage(
                              l10n,
                              cubit.state.errorCode ?? 'error_generic',
                            ),
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(l10n.commonSave),
                ),
              ],
            ),
      ),
    );
    nameController.dispose();
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.paymentMethodsSaved)),
      );
    }
  }
}
