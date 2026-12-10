import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';
import 'package:personal_expense_tracker/domain/usecases/periods/delete_financial_period.dart';
import 'package:personal_expense_tracker/domain/usecases/periods/get_periods_overview.dart';
import 'package:personal_expense_tracker/domain/usecases/periods/rename_financial_period.dart';
import 'package:personal_expense_tracker/domain/usecases/periods/reset_financial_period.dart';
import 'package:personal_expense_tracker/domain/usecases/periods/start_first_period.dart';
import 'package:personal_expense_tracker/features/periods/presentation/cubit/periods_cubit.dart';

void main() {
  late AppDatabase db;
  late PeriodsCubit cubit;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final repository = PeriodRepositoryImpl(db);
    cubit = PeriodsCubit(
      GetPeriodsOverview(repository),
      StartFirstPeriod(repository),
      ResetFinancialPeriod(repository),
      DeleteFinancialPeriod(repository),
      RenameFinancialPeriod(repository),
    );
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  test('loads with no periods, then starts the first period', () async {
    await cubit.load();
    expect(cubit.state.overview.hasActivePeriod, isFalse);
    expect(cubit.state.isLoading, isFalse);

    final ok = await cubit.startFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 50000,
    );
    expect(ok, isTrue);
    expect(cubit.state.overview.activePeriod!.name, 'Period 1');
    expect(cubit.state.overview.totalBalanceMinor, 50000);
    expect(cubit.state.errorCode, isNull);
  });

  test('startFirstPeriod with a negative opening balance fails', () async {
    final ok = await cubit.startFirstPeriod(
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: -1,
    );
    expect(ok, isFalse);
    expect(cubit.state.errorCode, 'period_opening_balance_negative');
    expect(cubit.state.overview.hasActivePeriod, isFalse);
  });

  test('reset succeeds and updates the overview', () async {
    await cubit.startFirstPeriod(
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 100000,
    );
    final ok = await cubit.resetPeriod(
      newStartDate: DateTime(2026, 2, 12),
    );
    expect(ok, isTrue);
    expect(cubit.state.justReset, isTrue);
    expect(cubit.state.overview.activePeriod!.startDate, DateTime(2026, 2, 12));
    expect(cubit.state.overview.activePeriod!.openingBalanceMinor, 100000);
    expect(cubit.state.overview.allSummaries, hasLength(2));
    expect(cubit.state.overview.totalBalanceMinor, 100000);
  });

  test('reset with an invalid start date fails and keeps the old period', () async {
    await cubit.startFirstPeriod(
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 100000,
    );
    final ok = await cubit.resetPeriod(
      newStartDate: DateTime(2026, 1, 5),
    );
    expect(ok, isFalse);
    expect(cubit.state.errorCode, 'period_new_start_before_previous_end');
    expect(cubit.state.overview.activePeriod!.startDate, DateTime(2026, 1, 5));
  });

  test('buildResetPreview shows the impact before confirming', () async {
    await cubit.startFirstPeriod(
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 100000,
    );
    final preview = cubit.buildResetPreview(
      newStartDate: DateTime(2026, 2, 12),
      openingAdjustmentMinor: 5000,
    );
    expect(preview, isNotNull);
    expect(preview!.previousClosingBalanceMinor, 100000);
    expect(preview.newOpeningBalanceMinor, 105000);
    expect(preview.newPeriodNetMinor, 0);
    expect(preview.totalBalanceMinor, 100000);
    expect(preview.previousEndDate, DateTime(2026, 2, 11));
    expect(cubit.earliestNewStartDate, DateTime(2026, 1, 6));
  });

  test('deleting the empty active period returns to no active period',
      () async {
    await cubit.startFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 50000,
    );
    final activeId = cubit.state.overview.activePeriod!.id;

    final ok = await cubit.deletePeriod(activeId);
    expect(ok, isTrue);
    expect(cubit.state.overview.hasActivePeriod, isFalse);
    expect(cubit.state.overview.allSummaries, isEmpty);
    expect(cubit.state.overview.totalBalanceMinor, 0);
    expect(cubit.state.errorCode, isNull);
  });

  test('deleting a period with transactions fails and keeps the period',
      () async {
    await cubit.startFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 100000,
    );
    final categoryId = await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            name: 'Salary',
            type: 'income',
            icon: 'circle',
            color: 0xFF0F766E,
          ),
        );
    // Add the transaction through the repository so it lands in the
    // period the same way the app does it.
    final transactions = TransactionRepositoryImpl(db);
    await transactions.addTransaction(
      type: TransactionType.income,
      amountMinor: 100000,
      categoryId: categoryId,
      title: 'Salary',
      date: DateTime(2026, 1, 10),
    );
    await cubit.load();
    final activeId = cubit.state.overview.activePeriod!.id;

    final ok = await cubit.deletePeriod(activeId);
    expect(ok, isFalse);
    expect(cubit.state.errorCode, 'period_has_transactions');
    expect(cubit.state.overview.hasActivePeriod, isTrue);
    expect(cubit.state.overview.totalBalanceMinor, 200000);
  });

  test('renaming updates the name and nothing else', () async {
    await cubit.startFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 100000,
    );
    final activeId = cubit.state.overview.activePeriod!.id;

    final ok = await cubit.renamePeriod(
      periodId: activeId,
      name: 'January',
    );
    expect(ok, isTrue);
    final renamed = cubit.state.overview.activePeriod!;
    expect(renamed.name, 'January');
    expect(renamed.startDate, DateTime(2026, 1, 5));
    expect(renamed.openingBalanceMinor, 100000);
  });

  test('renaming with an empty name fails and keeps the old name',
      () async {
    await cubit.startFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 0,
    );
    final activeId = cubit.state.overview.activePeriod!.id;

    final ok = await cubit.renamePeriod(periodId: activeId, name: '  ');
    expect(ok, isFalse);
    expect(cubit.state.errorCode, 'period_name_required');
    expect(cubit.state.overview.activePeriod!.name, 'Period 1');
  });
}
