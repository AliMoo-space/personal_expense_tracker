import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';
import '../../../common/widgets/app_snack_bar.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/digits.dart';
import '../../../../core/utils/money.dart';
import '../../presentation/cubit/periods_cubit.dart';
import '../cubit/periods_state.dart';
import '../widgets/period_error_text.dart';

/// Creates the very first financial period.
///
/// The opening balance is entered by the user (0 by default) and seeds
/// the real, accumulated balance. The name is optional; when empty the
/// start date is used as the name.
class StartFirstPeriodPage extends StatefulWidget {
  const StartFirstPeriodPage({super.key});

  @override
  State<StartFirstPeriodPage> createState() => _StartFirstPeriodPageState();
}

class _StartFirstPeriodPageState extends State<StartFirstPeriodPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _openingController = TextEditingController(text: '0');
  final _notesController = TextEditingController();
  DateTime _startDate = AppDates.startOfDay(DateTime.now());

  @override
  void dispose() {
    _nameController.dispose();
    _openingController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final dateFormat = DateFormat.yMMMd(locale);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.startFirstPeriodTitle)),
      body: BlocListener<PeriodsCubit, PeriodsState>(
        listener: (BuildContext context, PeriodsState state) {
          if (state.errorCode != null) {
            showErrorSnackBar(
                context, periodErrorMessage(l10n, state.errorCode!));
            context.read<PeriodsCubit>().clearError();
          }
        },
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: <Widget>[
              Text(l10n.startFirstPeriodBody),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.periodName,
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                title: Text(l10n.periodStartDate),
                subtitle: Text(AppDates.format(dateFormat, _startDate)),
                trailing: Icon(
                  Icons.calendar_today_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(
                      () => _startDate = AppDates.startOfDay(picked),
                    );
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _openingController,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                decoration: InputDecoration(
                  labelText: l10n.periodOpeningBalance,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: const <TextInputFormatter>[
                  DigitNormalizingFormatter(),
                ],
                validator: (String? value) {
                  final minor = Money.tryParseMajorToMinor(value ?? '');
                  if (minor == null) return l10n.errorTransactionAmountInvalid;
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: l10n.periodNotes,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              BlocBuilder<PeriodsCubit, PeriodsState>(
                builder: (BuildContext context, PeriodsState state) {
                  return FilledButton(
                    onPressed: state.isSaving
                        ? null
                        : () async {
                            if (!_formKey.currentState!.validate()) return;
                            final openingMinor = Money.tryParseMajorToMinor(
                              _openingController.text,
                            )!;
                            final ok = await context
                                .read<PeriodsCubit>()
                                .startFirstPeriod(
                                  name: _nameController.text,
                                  startDate: _startDate,
                                  openingBalanceMinor: openingMinor,
                                  notes: _notesController.text,
                                );
                            if (ok && context.mounted) {
                              Navigator.of(context).pop();
                            }
                          },
                    child: state.isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.commonSave),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
