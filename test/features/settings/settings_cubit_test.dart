import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/data/repositories/settings_repository_impl.dart';
import 'package:personal_expense_tracker/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SettingsCubit loads defaults (Arabic, system theme, EGP)', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final cubit = SettingsCubit(SettingsRepositoryImpl(prefs));

    await cubit.load();
    expect(cubit.state.locale.languageCode, 'ar');
    expect(cubit.state.themeMode, ThemeMode.system);
    expect(cubit.state.currencyCode, 'EGP');

    await cubit.setCurrency('USD');
    expect(cubit.state.currencyCode, 'USD');
    expect(prefs.getString('currency'), 'USD');

    await cubit.setLocale(const Locale('en'));
    expect(cubit.state.locale.languageCode, 'en');
    expect(prefs.getString('locale'), 'en');

    await cubit.setThemeMode(ThemeMode.dark);
    expect(cubit.state.themeMode, ThemeMode.dark);
    expect(prefs.getString('theme_mode'), 'dark');

    expect(cubit.state.settings.biometricLockEnabled, isFalse);
    await cubit.setBiometricLockEnabled(true);
    expect(cubit.state.settings.biometricLockEnabled, isTrue);
    expect(prefs.getBool('biometric_lock'), isTrue);

    await cubit.close();
  });
}
