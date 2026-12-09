import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'features/budgets/presentation/cubit/budgets_cubit.dart';
import 'features/categories/presentation/cubit/categories_cubit.dart';
import 'features/payment_methods/presentation/cubit/payment_methods_cubit.dart';
import 'features/periods/presentation/cubit/periods_cubit.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';
import 'features/statistics/presentation/cubit/statistics_cubit.dart';
import 'features/transactions/presentation/cubit/transactions_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  runApp(
    MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<SettingsCubit>(
          create: (_) => getIt<SettingsCubit>()..load(),
        ),
        BlocProvider<PeriodsCubit>(
          create: (_) => getIt<PeriodsCubit>()..load(),
        ),
        BlocProvider<TransactionsCubit>(
          create: (_) => getIt<TransactionsCubit>()..load(),
        ),
        BlocProvider<CategoriesCubit>(
          create: (_) => getIt<CategoriesCubit>()..load(),
        ),
        BlocProvider<PaymentMethodsCubit>(
          create: (_) => getIt<PaymentMethodsCubit>()..load(),
        ),
        BlocProvider<BudgetsCubit>(
          create: (_) => getIt<BudgetsCubit>()..load(),
        ),
        BlocProvider<StatisticsCubit>(
          create: (_) => getIt<StatisticsCubit>()..load(),
        ),
      ],
      child: const ExpenseTrackerApp(),
    ),
  );
}
