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
  String get commonCancel => 'إلغاء';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonSave => 'حفظ';

  @override
  String get currencyNameEGP => 'جنيه مصري (EGP)';

  @override
  String get currencyNameEUR => 'يورو (EUR)';

  @override
  String get currencyNameGBP => 'جنيه إسترليني (GBP)';

  @override
  String get currencyNameUSD => 'دولار أمريكي (USD)';

  @override
  String get errorGeneric => 'حدث خطأ غير متوقع';

  @override
  String get errorPeriodAlreadyExists => 'توجد دورة مالية بالفعل';

  @override
  String get errorPeriodEndBeforeStart => 'تاريخ النهاية قبل تاريخ البداية';

  @override
  String get errorPeriodNewStartBeforePreviousEnd =>
      'يجب أن تبدأ الدورة الجديدة بعد نهاية الدورة السابقة';

  @override
  String get errorPeriodNoActive => 'لا توجد دورة مالية نشطة';

  @override
  String get errorPeriodNotFound => 'الدورة المالية غير موجودة';

  @override
  String get errorPeriodOpeningBalanceNegative =>
      'رصيد البداية لا يمكن أن يكون سالبًا';

  @override
  String get errorPeriodOverlapsExisting =>
      'الدورة الجديدة تتداخل مع دورة موجودة';

  @override
  String get errorTransactionAmountInvalid => 'المبلغ غير صحيح';

  @override
  String get errorTransactionNoPeriodForDate =>
      'لا توجد دورة مالية تغطي هذا التاريخ';

  @override
  String get errorTransactionTitleRequired => 'العنوان مطلوب';

  @override
  String get homeEmptyBody =>
      'ابدأ دورتك المالية الأولى لعرض رصيدك ودخلك ومصروفاتك هنا.';

  @override
  String get homeEmptyTitle => 'لا توجد دورة مالية بعد';

  @override
  String get homeHistoryButton => 'الدورات السابقة';

  @override
  String get homeResetButton => 'تصفير الدورة المالية';

  @override
  String get homeStartPeriodButton => 'ابدأ دورتك المالية الأولى';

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
  String get periodActive => 'نشطة';

  @override
  String get periodClosed => 'مغلقة';

  @override
  String get periodEndDate => 'تاريخ النهاية';

  @override
  String get periodExpense => 'المصروفات';

  @override
  String get periodHistoryTitle => 'سجل الدورات المالية';

  @override
  String get periodIncome => 'الدخل';

  @override
  String get periodName => 'اسم الدورة';

  @override
  String get periodNet => 'صافي الدورة';

  @override
  String get periodNotes => 'ملاحظات (اختياري)';

  @override
  String get periodOpenEnded => 'بدون نهاية محددة';

  @override
  String get periodOpeningBalance => 'رصيد البداية';

  @override
  String get periodStartDate => 'تاريخ البداية';

  @override
  String get periodTransactionCount => 'عدد المعاملات';

  @override
  String get periodsEmptyBody => 'لا توجد دورات مالية بعد. ابدأ دورتك الأولى.';

  @override
  String get periodsEmptyTitle => 'لا توجد دورات مالية';

  @override
  String get periodsTitle => 'الدورات المالية';

  @override
  String get resetConfirm => 'تأكيد التصفير';

  @override
  String get resetDone => 'تم إغلاق الدورة وبدء دورة جديدة';

  @override
  String get resetImpactNewNet => 'صافي الدورة الجديدة';

  @override
  String get resetImpactNewOpening => 'رصيد بداية الدورة الجديدة';

  @override
  String get resetImpactPreviousClosing => 'رصيد نهاية الدورة الحالية';

  @override
  String get resetImpactPreviousEnd => 'تاريخ إغلاق الدورة الحالية';

  @override
  String get resetImpactTitle => 'تأثير التصفير';

  @override
  String get resetImpactTotalUnchanged => 'الرصيد الإجمالي لا يتغير';

  @override
  String get resetNewEndDate => 'تاريخ نهاية الدورة الجديدة (اختياري)';

  @override
  String get resetNewStartDate => 'تاريخ بداية الدورة الجديدة';

  @override
  String get resetOpeningAdjustment => 'تعديل افتتاحي (اختياري)';

  @override
  String get resetPeriodBody =>
      'سيتم إغلاق الدورة الحالية وبدء دورة جديدة. لن تُحذف أي معاملة ولن يتغير رصيدك الإجمالي.';

  @override
  String get resetPeriodTitle => 'تصفير الدورة المالية';

  @override
  String get settingsCurrency => 'العملة';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get startFirstPeriodBody =>
      'حدد تاريخ بداية دورتك المالية الأولى ورصيد البداية. يمكنك بدء دورة جديدة في أي تاريخ لاحقًا.';

  @override
  String get startFirstPeriodTitle => 'ابدأ دورتك المالية الأولى';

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
  String get totalBalance => 'الرصيد الإجمالي';

  @override
  String get transactionsEmptyBody =>
      'ستظهر المعاملات التي تضيفها هنا، مجمّعة حسب التاريخ. إضافة المعاملات تأتي في المرحلة الثالثة.';

  @override
  String get transactionsEmptyTitle => 'لا توجد معاملات بعد';

  @override
  String get transactionsTitle => 'المعاملات';
}
