import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/database/app_database.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';

final GetIt getIt = GetIt.instance;

/// Registers all dependencies. Optional overrides exist for tests.
Future<void> setupLocator({
  SharedPreferences? sharedPreferences,
  AppDatabase? appDatabase,
}) async {
  final prefs = sharedPreferences ?? await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);
  getIt.registerLazySingleton<AppDatabase>(
    () => appDatabase ?? AppDatabase(),
  );
  getIt.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(getIt<SharedPreferences>()),
  );
  getIt.registerFactory<SettingsCubit>(
    () => SettingsCubit(getIt<SettingsRepository>()),
  );
}
