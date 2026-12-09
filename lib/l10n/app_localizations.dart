import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Tracker'**
  String get appTitle;

  /// No description provided for @budgetsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Budgets are tied to your financial periods. Budget management arrives in Phase 4.'**
  String get budgetsEmptyBody;

  /// No description provided for @budgetsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No budgets yet'**
  String get budgetsEmptyTitle;

  /// No description provided for @budgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgetsTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @currencyNameEGP.
  ///
  /// In en, this message translates to:
  /// **'Egyptian Pound (EGP)'**
  String get currencyNameEGP;

  /// No description provided for @currencyNameEUR.
  ///
  /// In en, this message translates to:
  /// **'Euro (EUR)'**
  String get currencyNameEUR;

  /// No description provided for @currencyNameGBP.
  ///
  /// In en, this message translates to:
  /// **'British Pound (GBP)'**
  String get currencyNameGBP;

  /// No description provided for @currencyNameUSD.
  ///
  /// In en, this message translates to:
  /// **'US Dollar (USD)'**
  String get currencyNameUSD;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred'**
  String get errorGeneric;

  /// No description provided for @errorPeriodAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A financial period already exists'**
  String get errorPeriodAlreadyExists;

  /// No description provided for @errorPeriodEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end date is before the start date'**
  String get errorPeriodEndBeforeStart;

  /// No description provided for @errorPeriodNewStartBeforePreviousEnd.
  ///
  /// In en, this message translates to:
  /// **'The new period must start after the previous period ends'**
  String get errorPeriodNewStartBeforePreviousEnd;

  /// No description provided for @errorPeriodNoActive.
  ///
  /// In en, this message translates to:
  /// **'There is no active financial period'**
  String get errorPeriodNoActive;

  /// No description provided for @errorPeriodNotFound.
  ///
  /// In en, this message translates to:
  /// **'Financial period not found'**
  String get errorPeriodNotFound;

  /// No description provided for @errorPeriodOpeningBalanceNegative.
  ///
  /// In en, this message translates to:
  /// **'The opening balance cannot be negative'**
  String get errorPeriodOpeningBalanceNegative;

  /// No description provided for @errorPeriodOverlapsExisting.
  ///
  /// In en, this message translates to:
  /// **'The new period overlaps an existing period'**
  String get errorPeriodOverlapsExisting;

  /// No description provided for @errorTransactionAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'The amount is not valid'**
  String get errorTransactionAmountInvalid;

  /// No description provided for @errorTransactionNoPeriodForDate.
  ///
  /// In en, this message translates to:
  /// **'No financial period covers this date'**
  String get errorTransactionNoPeriodForDate;

  /// No description provided for @errorTransactionTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'A title is required'**
  String get errorTransactionTitleRequired;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Start your first financial period to see your balance, income and expenses here.'**
  String get homeEmptyBody;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No financial period yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeHistoryButton.
  ///
  /// In en, this message translates to:
  /// **'Financial history'**
  String get homeHistoryButton;

  /// No description provided for @homeResetButton.
  ///
  /// In en, this message translates to:
  /// **'Reset financial period'**
  String get homeResetButton;

  /// No description provided for @homeStartPeriodButton.
  ///
  /// In en, this message translates to:
  /// **'Start your first financial period'**
  String get homeStartPeriodButton;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @navBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get navBudgets;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navStatistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get navStatistics;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @periodActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get periodActive;

  /// No description provided for @periodClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get periodClosed;

  /// No description provided for @periodEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get periodEndDate;

  /// No description provided for @periodExpense.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get periodExpense;

  /// No description provided for @periodHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial history'**
  String get periodHistoryTitle;

  /// No description provided for @periodIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get periodIncome;

  /// No description provided for @periodName.
  ///
  /// In en, this message translates to:
  /// **'Period name'**
  String get periodName;

  /// No description provided for @periodNet.
  ///
  /// In en, this message translates to:
  /// **'Period net'**
  String get periodNet;

  /// No description provided for @periodNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get periodNotes;

  /// No description provided for @periodOpenEnded.
  ///
  /// In en, this message translates to:
  /// **'Open-ended'**
  String get periodOpenEnded;

  /// No description provided for @periodOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get periodOpeningBalance;

  /// No description provided for @periodStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get periodStartDate;

  /// No description provided for @periodTransactionCount.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get periodTransactionCount;

  /// No description provided for @periodsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No financial periods yet. Start your first period.'**
  String get periodsEmptyBody;

  /// No description provided for @periodsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No financial periods'**
  String get periodsEmptyTitle;

  /// No description provided for @periodsTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial periods'**
  String get periodsTitle;

  /// No description provided for @resetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm reset'**
  String get resetConfirm;

  /// No description provided for @resetDone.
  ///
  /// In en, this message translates to:
  /// **'The period was closed and a new one started'**
  String get resetDone;

  /// No description provided for @resetImpactNewNet.
  ///
  /// In en, this message translates to:
  /// **'New period net'**
  String get resetImpactNewNet;

  /// No description provided for @resetImpactNewOpening.
  ///
  /// In en, this message translates to:
  /// **'New period opening balance'**
  String get resetImpactNewOpening;

  /// No description provided for @resetImpactPreviousClosing.
  ///
  /// In en, this message translates to:
  /// **'Current period closing balance'**
  String get resetImpactPreviousClosing;

  /// No description provided for @resetImpactPreviousEnd.
  ///
  /// In en, this message translates to:
  /// **'Current period closing date'**
  String get resetImpactPreviousEnd;

  /// No description provided for @resetImpactTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset impact'**
  String get resetImpactTitle;

  /// No description provided for @resetImpactTotalUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Total balance does not change'**
  String get resetImpactTotalUnchanged;

  /// No description provided for @resetNewEndDate.
  ///
  /// In en, this message translates to:
  /// **'New period end date (optional)'**
  String get resetNewEndDate;

  /// No description provided for @resetNewStartDate.
  ///
  /// In en, this message translates to:
  /// **'New period start date'**
  String get resetNewStartDate;

  /// No description provided for @resetOpeningAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Opening adjustment (optional)'**
  String get resetOpeningAdjustment;

  /// No description provided for @resetPeriodBody.
  ///
  /// In en, this message translates to:
  /// **'The current period will be closed and a new one started. No transaction will be deleted and your total balance will not change.'**
  String get resetPeriodBody;

  /// No description provided for @resetPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset financial period'**
  String get resetPeriodTitle;

  /// No description provided for @settingsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrency;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @startFirstPeriodBody.
  ///
  /// In en, this message translates to:
  /// **'Pick the start date of your first financial period and its opening balance. You can start a new period on any date later.'**
  String get startFirstPeriodBody;

  /// No description provided for @startFirstPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Start your first financial period'**
  String get startFirstPeriodTitle;

  /// No description provided for @statisticsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Charts and reports will appear here once you add transactions. Statistics arrive in Phase 4.'**
  String get statisticsEmptyBody;

  /// No description provided for @statisticsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No data to analyze yet'**
  String get statisticsEmptyTitle;

  /// No description provided for @statisticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statisticsTitle;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get totalBalance;

  /// No description provided for @transactionsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Transactions you add will appear here, grouped by date. Adding transactions arrives in Phase 3.'**
  String get transactionsEmptyBody;

  /// No description provided for @transactionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get transactionsEmptyTitle;

  /// No description provided for @transactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
