// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تتبّع المصاريف';

  @override
  String get budgetsEmptyBody =>
      'الميزانيات مرتبطة بدوراتك المالية. إدارة الميزانيات تأتي في المرحلة الرابعة.';

  @override
  String get budgetsEmptyTitle => 'لا توجد ميزانيات بعد';

  @override
  String get budgetsTitle => 'الميزانيات';

  @override
  String get currencyNameEGP => 'جنيه مصري (EGP)';

  @override
  String get currencyNameEUR => 'يورو (EUR)';

  @override
  String get currencyNameGBP => 'جنيه إسترليني (GBP)';

  @override
  String get currencyNameUSD => 'دولار أمريكي (USD)';

  @override
  String get homeEmptyBody =>
      'ابدأ دورتك المالية الأولى لعرض رصيدك ودخلك ومصروفاتك هنا. إدارة الدورات المالية تأتي في المرحلة الثانية.';

  @override
  String get homeEmptyTitle => 'لا توجد دورة مالية بعد';

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get navBudgets => 'الميزانيات';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get navStatistics => 'الإحصائيات';

  @override
  String get navTransactions => 'المعاملات';

  @override
  String get settingsCurrency => 'العملة';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get statisticsEmptyBody =>
      'ستظهر الرسوم البيانية والتقارير هنا بعد إضافة معاملات. الإحصائيات تأتي في المرحلة الرابعة.';

  @override
  String get statisticsEmptyTitle => 'لا توجد بيانات للتحليل بعد';

  @override
  String get statisticsTitle => 'الإحصائيات';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get transactionsEmptyBody =>
      'ستظهر المعاملات التي تضيفها هنا، مجمّعة حسب التاريخ. إضافة المعاملات تأتي في المرحلة الثالثة.';

  @override
  String get transactionsEmptyTitle => 'لا توجد معاملات بعد';

  @override
  String get transactionsTitle => 'المعاملات';
}
