import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Voltsight'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'See every kilowatt.'**
  String get tagline;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @unitJd.
  ///
  /// In en, this message translates to:
  /// **'JD'**
  String get unitJd;

  /// No description provided for @unitKwh.
  ///
  /// In en, this message translates to:
  /// **'kWh'**
  String get unitKwh;

  /// No description provided for @unitFils.
  ///
  /// In en, this message translates to:
  /// **'fils'**
  String get unitFils;

  /// No description provided for @onb1Title.
  ///
  /// In en, this message translates to:
  /// **'Understand your electricity use'**
  String get onb1Title;

  /// No description provided for @onb1Body.
  ///
  /// In en, this message translates to:
  /// **'Type the number on your meter. Voltsight works out your daily and monthly kWh.'**
  String get onb1Body;

  /// No description provided for @onb1MeterShows.
  ///
  /// In en, this message translates to:
  /// **'Your meter shows'**
  String get onb1MeterShows;

  /// No description provided for @onb1SinceLast.
  ///
  /// In en, this message translates to:
  /// **'Since last reading'**
  String get onb1SinceLast;

  /// No description provided for @onb2Title.
  ///
  /// In en, this message translates to:
  /// **'Know your bill early'**
  String get onb2Title;

  /// No description provided for @onb2Body.
  ///
  /// In en, this message translates to:
  /// **'See the cost per tier, and how many kWh are left before the price goes up.'**
  String get onb2Body;

  /// No description provided for @onb2BillSoFar.
  ///
  /// In en, this message translates to:
  /// **'Bill so far'**
  String get onb2BillSoFar;

  /// No description provided for @tierRate.
  ///
  /// In en, this message translates to:
  /// **'Tier {tier} · {rate}'**
  String tierRate(int tier, String rate);

  /// No description provided for @tierOnly.
  ///
  /// In en, this message translates to:
  /// **'Tier {tier}'**
  String tierOnly(int tier);

  /// No description provided for @onb3Title.
  ///
  /// In en, this message translates to:
  /// **'Get warned in time'**
  String get onb3Title;

  /// No description provided for @onb3Body.
  ///
  /// In en, this message translates to:
  /// **'Set a kWh limit or a budget in JD. We alert you before the month ends.'**
  String get onb3Body;

  /// No description provided for @onb3Budget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get onb3Budget;

  /// No description provided for @onb3BudgetSub.
  ///
  /// In en, this message translates to:
  /// **'Forecast is above 12 JD'**
  String get onb3BudgetSub;

  /// No description provided for @onb3NextTier.
  ///
  /// In en, this message translates to:
  /// **'Next tier'**
  String get onb3NextTier;

  /// No description provided for @onb3NextTierSub.
  ///
  /// In en, this message translates to:
  /// **'Only 19.4 kWh left'**
  String get onb3NextTierSub;

  /// No description provided for @onb3AboveForecast.
  ///
  /// In en, this message translates to:
  /// **'Above forecast'**
  String get onb3AboveForecast;

  /// No description provided for @onb3AboveForecastSub.
  ///
  /// In en, this message translates to:
  /// **'Use is higher than expected'**
  String get onb3AboveForecastSub;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @newHere.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get newHere;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @sessionEnded.
  ///
  /// In en, this message translates to:
  /// **'Please log in again. Your session has ended.'**
  String get sessionEnded;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a minute, then try again.'**
  String get tooManyAttempts;

  /// No description provided for @waitSeconds.
  ///
  /// In en, this message translates to:
  /// **'Wait {seconds}s'**
  String waitSeconds(int seconds);

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'8–64 characters, with a letter and a digit'**
  String get passwordHint;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @acceptPrivacyPrefix.
  ///
  /// In en, this message translates to:
  /// **'I have read and accept the '**
  String get acceptPrivacyPrefix;

  /// No description provided for @privacyNoticeLink.
  ///
  /// In en, this message translates to:
  /// **'privacy notice'**
  String get privacyNoticeLink;

  /// No description provided for @mustAcceptPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Please accept the privacy notice to continue.'**
  String get mustAcceptPrivacy;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get privacyTitle;

  /// No description provided for @privacyStoredTitle.
  ///
  /// In en, this message translates to:
  /// **'What we store'**
  String get privacyStoredTitle;

  /// No description provided for @privacyStoredBody.
  ///
  /// In en, this message translates to:
  /// **'Your name, email and mobile number, your meters, the readings you enter, and the settings of your alerts.'**
  String get privacyStoredBody;

  /// No description provided for @privacyWhoTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can see it'**
  String get privacyWhoTitle;

  /// No description provided for @privacyWhoBody.
  ///
  /// In en, this message translates to:
  /// **'Only you. Your data is not shared or sold. The project team can see it only to fix problems.'**
  String get privacyWhoBody;

  /// No description provided for @privacyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account'**
  String get privacyDeleteTitle;

  /// No description provided for @privacyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'When you delete your account, all your data is deleted with it.'**
  String get privacyDeleteBody;

  /// No description provided for @privacyEstimateTitle.
  ///
  /// In en, this message translates to:
  /// **'Bills are estimates'**
  String get privacyEstimateTitle;

  /// No description provided for @privacyEstimateBody.
  ///
  /// In en, this message translates to:
  /// **'Voltsight calculates an estimate from your readings. It is not an official bill from your electricity company.'**
  String get privacyEstimateBody;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will email you a reset code'**
  String get forgotSubtitle;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @codeSent.
  ///
  /// In en, this message translates to:
  /// **'If this email is registered, a reset code has been sent.'**
  String get codeSent;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get enterCode;

  /// No description provided for @sendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get sendAgain;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetTitle;

  /// No description provided for @resetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The code works once, for 30 minutes'**
  String get resetSubtitle;

  /// No description provided for @resetCode.
  ///
  /// In en, this message translates to:
  /// **'Code from the email'**
  String get resetCode;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @saveNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get saveNewPassword;

  /// No description provided for @sendNewCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get sendNewCode;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Sign in with your new password.'**
  String get passwordChanged;

  /// No description provided for @vRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get vRequired;

  /// No description provided for @vEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get vEmail;

  /// No description provided for @vMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a Jordanian mobile, e.g. 0791234567'**
  String get vMobile;

  /// No description provided for @vPassword.
  ///
  /// In en, this message translates to:
  /// **'8–64 characters, with a letter and a digit'**
  String get vPassword;

  /// No description provided for @vFullName.
  ///
  /// In en, this message translates to:
  /// **'Name must be 2–150 characters'**
  String get vFullName;

  /// No description provided for @errOffline.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection.'**
  String get errOffline;

  /// No description provided for @errServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong, try again.'**
  String get errServer;

  /// No description provided for @errSession.
  ///
  /// In en, this message translates to:
  /// **'Please log in again.'**
  String get errSession;

  /// No description provided for @errTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts, try again in a minute.'**
  String get errTooMany;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get errInvalidCredentials;

  /// No description provided for @errAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account is disabled.'**
  String get errAccountDisabled;

  /// No description provided for @errEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get errEmailTaken;

  /// No description provided for @errConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'You must accept the privacy notice to create an account.'**
  String get errConsentRequired;

  /// No description provided for @errInvalidResetCode.
  ///
  /// In en, this message translates to:
  /// **'The reset code is invalid or has expired.'**
  String get errInvalidResetCode;

  /// No description provided for @errWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is incorrect.'**
  String get errWrongPassword;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get errNotFound;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get offlineTitle;

  /// No description provided for @serverErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get serverErrorTitle;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get tabAnalytics;

  /// No description provided for @tabBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get tabBill;

  /// No description provided for @tabAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get tabAlerts;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming in the next phase'**
  String get comingSoon;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String goodMorning(String name);

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String goodAfternoon(String name);

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String goodEvening(String name);

  /// No description provided for @myMeters.
  ///
  /// In en, this message translates to:
  /// **'My meters'**
  String get myMeters;

  /// No description provided for @metersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 meter} other{{count} meters}}'**
  String metersCount(int count);

  /// No description provided for @addMeterTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a meter'**
  String get addMeterTitle;

  /// No description provided for @addMeter.
  ///
  /// In en, this message translates to:
  /// **'Add meter'**
  String get addMeter;

  /// No description provided for @meterNumber.
  ///
  /// In en, this message translates to:
  /// **'Meter number'**
  String get meterNumber;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Distribution company'**
  String get company;

  /// No description provided for @governorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get governorate;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @nicknameOptional.
  ///
  /// In en, this message translates to:
  /// **'Nickname (optional)'**
  String get nicknameOptional;

  /// No description provided for @demoMeter.
  ///
  /// In en, this message translates to:
  /// **'Demo meter'**
  String get demoMeter;

  /// No description provided for @demoMeterSub.
  ///
  /// In en, this message translates to:
  /// **'Can generate sample readings'**
  String get demoMeterSub;

  /// No description provided for @meterNumberHint.
  ///
  /// In en, this message translates to:
  /// **'The number is printed on your meter and paper bill.'**
  String get meterNumberHint;

  /// No description provided for @catSubsidized.
  ///
  /// In en, this message translates to:
  /// **'Subsidized'**
  String get catSubsidized;

  /// No description provided for @catNonSubsidized.
  ///
  /// In en, this message translates to:
  /// **'Non-subsidized'**
  String get catNonSubsidized;

  /// No description provided for @catService.
  ///
  /// In en, this message translates to:
  /// **'Service meter'**
  String get catService;

  /// No description provided for @catSubsidizedShort.
  ///
  /// In en, this message translates to:
  /// **'Subsidized'**
  String get catSubsidizedShort;

  /// No description provided for @catNonSubsidizedShort.
  ///
  /// In en, this message translates to:
  /// **'Non-subs.'**
  String get catNonSubsidizedShort;

  /// No description provided for @catServiceShort.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get catServiceShort;

  /// No description provided for @companyJEPCO.
  ///
  /// In en, this message translates to:
  /// **'Jordan Electric Power Company'**
  String get companyJEPCO;

  /// No description provided for @companyIDECO.
  ///
  /// In en, this message translates to:
  /// **'Irbid District Electricity Company'**
  String get companyIDECO;

  /// No description provided for @companyEDCO.
  ///
  /// In en, this message translates to:
  /// **'Electricity Distribution Company'**
  String get companyEDCO;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @demo.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get demo;

  /// No description provided for @lastReading.
  ///
  /// In en, this message translates to:
  /// **'Last reading'**
  String get lastReading;

  /// No description provided for @noReadingYet.
  ///
  /// In en, this message translates to:
  /// **'No reading yet'**
  String get noReadingYet;

  /// No description provided for @holdToEdit.
  ///
  /// In en, this message translates to:
  /// **'Press and hold a meter to edit it.'**
  String get holdToEdit;

  /// No description provided for @meterAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Meter added'**
  String get meterAddedTitle;

  /// No description provided for @meterAddedBody.
  ///
  /// In en, this message translates to:
  /// **'Your meter is ready. Connect the meter simulator so its readings start coming in.'**
  String get meterAddedBody;

  /// No description provided for @meterAddedDemoBody.
  ///
  /// In en, this message translates to:
  /// **'Your demo meter is ready. Fill a demo history first, then connect the meter simulator.'**
  String get meterAddedDemoBody;

  /// No description provided for @householdProfile.
  ///
  /// In en, this message translates to:
  /// **'Household profile'**
  String get householdProfile;

  /// No description provided for @householdProfileSub.
  ///
  /// In en, this message translates to:
  /// **'People, area, AC and heating'**
  String get householdProfileSub;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get goHome;

  /// No description provided for @savedNonSubsidizedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved as non-subsidized'**
  String get savedNonSubsidizedTitle;

  /// No description provided for @savedNonSubsidizedBody.
  ///
  /// In en, this message translates to:
  /// **'You already have a subsidized meter. Each account can have only one, so this meter was saved as non-subsidized.'**
  String get savedNonSubsidizedBody;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @editThisMeter.
  ///
  /// In en, this message translates to:
  /// **'Edit this meter'**
  String get editThisMeter;

  /// No description provided for @editMeter.
  ///
  /// In en, this message translates to:
  /// **'Edit meter'**
  String get editMeter;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @deleteMeter.
  ///
  /// In en, this message translates to:
  /// **'Delete meter'**
  String get deleteMeter;

  /// No description provided for @deleteMeterTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteMeterTitle(String name);

  /// No description provided for @deleteMeterBody.
  ///
  /// In en, this message translates to:
  /// **'Its readings, bills, alert rules, alerts and appliances are deleted too. This cannot be undone.'**
  String get deleteMeterBody;

  /// No description provided for @keepMeter.
  ///
  /// In en, this message translates to:
  /// **'Keep meter'**
  String get keepMeter;

  /// No description provided for @householdSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name} · everything is optional'**
  String householdSubtitle(String name);

  /// No description provided for @people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get people;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area (m²)'**
  String get area;

  /// No description provided for @airConditioning.
  ///
  /// In en, this message translates to:
  /// **'Air conditioning'**
  String get airConditioning;

  /// No description provided for @airConditioningSub.
  ///
  /// In en, this message translates to:
  /// **'Do you have an AC?'**
  String get airConditioningSub;

  /// No description provided for @waterHeater.
  ///
  /// In en, this message translates to:
  /// **'Water heater'**
  String get waterHeater;

  /// No description provided for @heating.
  ///
  /// In en, this message translates to:
  /// **'Heating'**
  String get heating;

  /// No description provided for @typeElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get typeElectric;

  /// No description provided for @typeSolar.
  ///
  /// In en, this message translates to:
  /// **'Solar'**
  String get typeSolar;

  /// No description provided for @typeGas.
  ///
  /// In en, this message translates to:
  /// **'Gas'**
  String get typeGas;

  /// No description provided for @typeDiesel.
  ///
  /// In en, this message translates to:
  /// **'Diesel'**
  String get typeDiesel;

  /// No description provided for @typeNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get typeNone;

  /// No description provided for @householdNote.
  ///
  /// In en, this message translates to:
  /// **'Fields you leave empty are cleared when you save.'**
  String get householdNote;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get saveProfile;

  /// No description provided for @vWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number, 1 or more'**
  String get vWholeNumber;

  /// No description provided for @vPositiveNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number above 0'**
  String get vPositiveNumber;

  /// No description provided for @addFirstMeterTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first meter'**
  String get addFirstMeterTitle;

  /// No description provided for @addFirstMeterBody.
  ///
  /// In en, this message translates to:
  /// **'Voltsight needs your meter number, company and category to estimate your bill.'**
  String get addFirstMeterBody;

  /// No description provided for @tryDemoMeter.
  ///
  /// In en, this message translates to:
  /// **'Try a demo meter'**
  String get tryDemoMeter;

  /// No description provided for @billSoFar.
  ///
  /// In en, this message translates to:
  /// **'Bill so far this month'**
  String get billSoFar;

  /// No description provided for @kwhLeft.
  ///
  /// In en, this message translates to:
  /// **'{kwh} kWh left'**
  String kwhLeft(String kwh);

  /// No description provided for @beforeRate.
  ///
  /// In en, this message translates to:
  /// **' before {rate} fils per kWh'**
  String beforeRate(String rate);

  /// No description provided for @highestTier.
  ///
  /// In en, this message translates to:
  /// **'You are in the highest tier'**
  String get highestTier;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @dayLabel.
  ///
  /// In en, this message translates to:
  /// **'Last day · {date}'**
  String dayLabel(String date);

  /// No description provided for @kwhThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{kwh} kWh this month'**
  String kwhThisMonth(String kwh);

  /// No description provided for @lastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get lastMonth;

  /// No description provided for @noDataYet.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get noDataYet;

  /// No description provided for @monthEndForecast.
  ///
  /// In en, this message translates to:
  /// **'Month-end forecast'**
  String get monthEndForecast;

  /// No description provided for @forecastRange.
  ///
  /// In en, this message translates to:
  /// **'Range {low} – {high}'**
  String forecastRange(String low, String high);

  /// No description provided for @notEnoughForecast.
  ///
  /// In en, this message translates to:
  /// **'The forecast appears after the first 3 days of the month.'**
  String get notEnoughForecast;

  /// No description provided for @budgetPercent.
  ///
  /// In en, this message translates to:
  /// **'Budget {percent}%'**
  String budgetPercent(int percent);

  /// No description provided for @budgetOver.
  ///
  /// In en, this message translates to:
  /// **'The forecast is {amount} over your budget'**
  String budgetOver(String amount);

  /// No description provided for @budgetOk.
  ///
  /// In en, this message translates to:
  /// **'The forecast is within your budget'**
  String get budgetOk;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Estimate – not an official bill'**
  String get disclaimer;

  /// No description provided for @noTariffTitle.
  ///
  /// In en, this message translates to:
  /// **'The bill cannot be calculated yet'**
  String get noTariffTitle;

  /// No description provided for @noTariffBody.
  ///
  /// In en, this message translates to:
  /// **'No tariff is in force for this month yet. Your readings are still saved.'**
  String get noTariffBody;

  /// No description provided for @errMeterNumberTaken.
  ///
  /// In en, this message translates to:
  /// **'This meter number is already registered for this company.'**
  String get errMeterNumberTaken;

  /// No description provided for @errSubsidizedExists.
  ///
  /// In en, this message translates to:
  /// **'You already have a subsidized meter.'**
  String get errSubsidizedExists;

  /// No description provided for @errInvalidReference.
  ///
  /// In en, this message translates to:
  /// **'Unknown company, governorate or category.'**
  String get errInvalidReference;

  /// No description provided for @errMeterNotFound.
  ///
  /// In en, this message translates to:
  /// **'This meter no longer exists.'**
  String get errMeterNotFound;

  /// No description provided for @errNoTariff.
  ///
  /// In en, this message translates to:
  /// **'The bill cannot be calculated yet.'**
  String get errNoTariff;

  /// No description provided for @errReadingsUpToDate.
  ///
  /// In en, this message translates to:
  /// **'There is already a reading for today.'**
  String get errReadingsUpToDate;

  /// No description provided for @errMeterNotSimulated.
  ///
  /// In en, this message translates to:
  /// **'Only demo meters can create sample readings.'**
  String get errMeterNotSimulated;

  /// No description provided for @errInvalidDateRange.
  ///
  /// In en, this message translates to:
  /// **'The start date is after the end date.'**
  String get errInvalidDateRange;

  /// No description provided for @deviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Meter simulator'**
  String get deviceTitle;

  /// No description provided for @deviceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Readings come from the simulator every hour'**
  String get deviceSubtitle;

  /// No description provided for @statusNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get statusNotConnected;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the first reading'**
  String get statusWaiting;

  /// No description provided for @statusOnline.
  ///
  /// In en, this message translates to:
  /// **'Online, sending readings'**
  String get statusOnline;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'The meter is not sending readings'**
  String get statusOffline;

  /// No description provided for @bannerNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Connect the meter simulator to start getting readings.'**
  String get bannerNotConnected;

  /// No description provided for @connectSimulator.
  ///
  /// In en, this message translates to:
  /// **'Connect the simulator'**
  String get connectSimulator;

  /// No description provided for @newKey.
  ///
  /// In en, this message translates to:
  /// **'Create a new key'**
  String get newKey;

  /// No description provided for @newKeyWarning.
  ///
  /// In en, this message translates to:
  /// **'A new key replaces the old one, which stops working at once.'**
  String get newKeyWarning;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @disconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect the simulator?'**
  String get disconnectTitle;

  /// No description provided for @disconnectBody.
  ///
  /// In en, this message translates to:
  /// **'The key stops working. Readings already saved stay.'**
  String get disconnectBody;

  /// No description provided for @keyShownOnce.
  ///
  /// In en, this message translates to:
  /// **'Copy this key into the meter simulator. It is shown only once.'**
  String get keyShownOnce;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @deviceKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Device key'**
  String get deviceKeyLabel;

  /// No description provided for @keyCreated.
  ///
  /// In en, this message translates to:
  /// **'Key created'**
  String get keyCreated;

  /// No description provided for @lastSimReading.
  ///
  /// In en, this message translates to:
  /// **'Last reading from the simulator'**
  String get lastSimReading;

  /// No description provided for @deviceHowTo.
  ///
  /// In en, this message translates to:
  /// **'Create a key, copy it into the meter simulator program and start it. The status turns green when readings arrive.'**
  String get deviceHowTo;

  /// No description provided for @readingHistory.
  ///
  /// In en, this message translates to:
  /// **'Reading history'**
  String get readingHistory;

  /// No description provided for @readingHistorySub.
  ///
  /// In en, this message translates to:
  /// **'Sent by the meter simulator'**
  String get readingHistorySub;

  /// No description provided for @noReadingsMonth.
  ///
  /// In en, this message translates to:
  /// **'No readings in this month'**
  String get noReadingsMonth;

  /// No description provided for @meterReplaced.
  ///
  /// In en, this message translates to:
  /// **'Meter replaced'**
  String get meterReplaced;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @sourceSimulated.
  ///
  /// In en, this message translates to:
  /// **'Simulator'**
  String get sourceSimulated;

  /// No description provided for @sourceManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get sourceManual;

  /// No description provided for @demoHistory.
  ///
  /// In en, this message translates to:
  /// **'Demo history'**
  String get demoHistory;

  /// No description provided for @demoHistorySub.
  ///
  /// In en, this message translates to:
  /// **'Past readings for this demo meter'**
  String get demoHistorySub;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @profileLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get profileLow;

  /// No description provided for @profileLowSub.
  ///
  /// In en, this message translates to:
  /// **'About 5 kWh a day'**
  String get profileLowSub;

  /// No description provided for @profileTypical.
  ///
  /// In en, this message translates to:
  /// **'Typical'**
  String get profileTypical;

  /// No description provided for @profileTypicalSub.
  ///
  /// In en, this message translates to:
  /// **'About 12 kWh a day'**
  String get profileTypicalSub;

  /// No description provided for @profileHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get profileHigh;

  /// No description provided for @profileHighSub.
  ///
  /// In en, this message translates to:
  /// **'About 23 kWh a day'**
  String get profileHighSub;

  /// No description provided for @createReadings.
  ///
  /// In en, this message translates to:
  /// **'Create readings'**
  String get createReadings;

  /// No description provided for @demoTip.
  ///
  /// In en, this message translates to:
  /// **'Use 365 days for a demo. Do this once, before connecting the simulator.'**
  String get demoTip;

  /// No description provided for @demoResult.
  ///
  /// In en, this message translates to:
  /// **'{count} readings created, {from} to {to}, about {avg} kWh a day.'**
  String demoResult(int count, String from, String to, String avg);

  /// No description provided for @billThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Bill this month'**
  String get billThisMonth;

  /// No description provided for @periodUntilToday.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to} · until today'**
  String periodUntilToday(String from, String to);

  /// No description provided for @leftInTier.
  ///
  /// In en, this message translates to:
  /// **' in tier {tier}, then {rate} fils per kWh'**
  String leftInTier(int tier, int rate);

  /// No description provided for @tierLine.
  ///
  /// In en, this message translates to:
  /// **'Tier {tier} · {kwh} kWh × {rate} fils'**
  String tierLine(int tier, String kwh, int rate);

  /// No description provided for @energy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get energy;

  /// No description provided for @subsidyDeduction.
  ///
  /// In en, this message translates to:
  /// **'Subsidy deduction'**
  String get subsidyDeduction;

  /// No description provided for @ceiling.
  ///
  /// In en, this message translates to:
  /// **'Ceiling'**
  String get ceiling;

  /// No description provided for @otherCharges.
  ///
  /// In en, this message translates to:
  /// **'Other charges'**
  String get otherCharges;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @tariff.
  ///
  /// In en, this message translates to:
  /// **'Tariff'**
  String get tariff;

  /// No description provided for @tariffName.
  ///
  /// In en, this message translates to:
  /// **'Tariff: {name}'**
  String tariffName(String name);

  /// No description provided for @forecast.
  ///
  /// In en, this message translates to:
  /// **'Forecast'**
  String get forecast;

  /// No description provided for @forecastBy.
  ///
  /// In en, this message translates to:
  /// **'{amount} by {day}'**
  String forecastBy(String amount, String day);

  /// No description provided for @pastBills.
  ///
  /// In en, this message translates to:
  /// **'Past bills'**
  String get pastBills;

  /// No description provided for @billCalculator.
  ///
  /// In en, this message translates to:
  /// **'Bill calculator'**
  String get billCalculator;

  /// No description provided for @billCalculatorSub.
  ///
  /// In en, this message translates to:
  /// **'What if I use more?'**
  String get billCalculatorSub;

  /// No description provided for @noBillsYear.
  ///
  /// In en, this message translates to:
  /// **'No bills in this year.'**
  String get noBillsYear;

  /// No description provided for @oldBillsTariff.
  ///
  /// In en, this message translates to:
  /// **'Old bills keep the tariff that was in force in their month.'**
  String get oldBillsTariff;

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get complete;

  /// No description provided for @notComplete.
  ///
  /// In en, this message translates to:
  /// **'Not complete'**
  String get notComplete;

  /// No description provided for @completeMonth.
  ///
  /// In en, this message translates to:
  /// **'complete month'**
  String get completeMonth;

  /// No description provided for @untilToday.
  ///
  /// In en, this message translates to:
  /// **'until today'**
  String get untilToday;

  /// No description provided for @billForecast.
  ///
  /// In en, this message translates to:
  /// **'forecast'**
  String get billForecast;

  /// No description provided for @withoutSubsidy.
  ///
  /// In en, this message translates to:
  /// **'Without subsidy'**
  String get withoutSubsidy;

  /// No description provided for @priceCeiling.
  ///
  /// In en, this message translates to:
  /// **'Subsidized price ceiling'**
  String get priceCeiling;

  /// No description provided for @ceilingApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get ceilingApplied;

  /// No description provided for @ceilingNotReached.
  ///
  /// In en, this message translates to:
  /// **'Not reached'**
  String get ceilingNotReached;

  /// No description provided for @calculatorSub.
  ///
  /// In en, this message translates to:
  /// **'Try any use. Nothing is saved'**
  String get calculatorSub;

  /// No description provided for @kwhInMonth.
  ///
  /// In en, this message translates to:
  /// **'kWh in the month'**
  String get kwhInMonth;

  /// No description provided for @kwhRange.
  ///
  /// In en, this message translates to:
  /// **'0 to 1,000,000'**
  String get kwhRange;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @estimatedBill.
  ///
  /// In en, this message translates to:
  /// **'Estimated bill'**
  String get estimatedBill;

  /// No description provided for @ceilingAppliedNote.
  ///
  /// In en, this message translates to:
  /// **'Ceiling applied: you never pay more than the non-subsidized price.'**
  String get ceilingAppliedNote;

  /// No description provided for @errBillNotFound.
  ///
  /// In en, this message translates to:
  /// **'This bill was not found.'**
  String get errBillNotFound;

  /// No description provided for @last12Months.
  ///
  /// In en, this message translates to:
  /// **'last 12 months'**
  String get last12Months;

  /// No description provided for @allYears.
  ///
  /// In en, this message translates to:
  /// **'all years'**
  String get allYears;

  /// No description provided for @compareTwoPeriods.
  ///
  /// In en, this message translates to:
  /// **'compare two periods'**
  String get compareTwoPeriods;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @compare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compare;

  /// No description provided for @noUseYet.
  ///
  /// In en, this message translates to:
  /// **'No use to show yet.'**
  String get noUseYet;

  /// No description provided for @legendReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get legendReading;

  /// No description provided for @legendSpread.
  ///
  /// In en, this message translates to:
  /// **'Spread between readings'**
  String get legendSpread;

  /// No description provided for @averageDay.
  ///
  /// In en, this message translates to:
  /// **'Average day'**
  String get averageDay;

  /// No description provided for @highestDay.
  ///
  /// In en, this message translates to:
  /// **'Highest day'**
  String get highestDay;

  /// No description provided for @readingsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{count} readings this month'**
  String readingsThisMonth(int count);

  /// No description provided for @fullMonth.
  ///
  /// In en, this message translates to:
  /// **'Full month'**
  String get fullMonth;

  /// No description provided for @highest.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get highest;

  /// No description provided for @averageMonth.
  ///
  /// In en, this message translates to:
  /// **'Average month'**
  String get averageMonth;

  /// No description provided for @cost12Months.
  ///
  /// In en, this message translates to:
  /// **'Cost, 12 months'**
  String get cost12Months;

  /// No description provided for @lastMonthPreset.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get lastMonthPreset;

  /// No description provided for @sameMonthLastYear.
  ///
  /// In en, this message translates to:
  /// **'Same month last year'**
  String get sameMonthLastYear;

  /// No description provided for @pickDates.
  ///
  /// In en, this message translates to:
  /// **'Pick dates'**
  String get pickDates;

  /// No description provided for @firstPeriod.
  ///
  /// In en, this message translates to:
  /// **'First period'**
  String get firstPeriod;

  /// No description provided for @secondPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period to compare with'**
  String get secondPeriod;

  /// No description provided for @compareNotEnough.
  ///
  /// In en, this message translates to:
  /// **'There is not enough data to compare yet. A period needs at least one complete day with readings.'**
  String get compareNotEnough;

  /// No description provided for @kwhMore.
  ///
  /// In en, this message translates to:
  /// **'{kwh} kWh more'**
  String kwhMore(String kwh);

  /// No description provided for @kwhLess.
  ///
  /// In en, this message translates to:
  /// **'{kwh} kWh less'**
  String kwhLess(String kwh);

  /// No description provided for @aboutSame.
  ///
  /// In en, this message translates to:
  /// **'About the same'**
  String get aboutSame;

  /// No description provided for @percentAbove.
  ///
  /// In en, this message translates to:
  /// **'{pct}% above {period}'**
  String percentAbove(String pct, String period);

  /// No description provided for @percentBelow.
  ///
  /// In en, this message translates to:
  /// **'{pct}% below {period}'**
  String percentBelow(String pct, String period);

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// No description provided for @kwhADay.
  ///
  /// In en, this message translates to:
  /// **'kWh a day'**
  String get kwhADay;

  /// No description provided for @compareFairNote.
  ///
  /// In en, this message translates to:
  /// **'Only complete days count, and the same number of days in both months.'**
  String get compareFairNote;

  /// No description provided for @compareIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Readings are missing for a part of a period, so the result may be lower than the real use.'**
  String get compareIncomplete;

  /// No description provided for @basedOnDaysUntil.
  ///
  /// In en, this message translates to:
  /// **'Based on complete days until {day}'**
  String basedOnDaysUntil(String day);

  /// No description provided for @expectedBill.
  ///
  /// In en, this message translates to:
  /// **'Expected bill'**
  String get expectedBill;

  /// No description provided for @kwhBy.
  ///
  /// In en, this message translates to:
  /// **'{kwh} kWh by {day}'**
  String kwhBy(String kwh, String day);

  /// No description provided for @lowKwh.
  ///
  /// In en, this message translates to:
  /// **'Low · {kwh} kWh'**
  String lowKwh(String kwh);

  /// No description provided for @highKwh.
  ///
  /// In en, this message translates to:
  /// **'High · {kwh} kWh'**
  String highKwh(String kwh);

  /// No description provided for @mayEndInTier.
  ///
  /// In en, this message translates to:
  /// **'The month may end in tier {next}. You are in tier {now} now.'**
  String mayEndInTier(int next, int now);

  /// No description provided for @expectedPerTier.
  ///
  /// In en, this message translates to:
  /// **'Expected bill per tier'**
  String get expectedPerTier;

  /// No description provided for @usedUntilNow.
  ///
  /// In en, this message translates to:
  /// **'Used until now'**
  String get usedUntilNow;

  /// No description provided for @method.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get method;

  /// No description provided for @methodModel.
  ///
  /// In en, this message translates to:
  /// **'Prediction model'**
  String get methodModel;

  /// No description provided for @methodAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily average'**
  String get methodAverage;

  /// No description provided for @confidenceNote.
  ///
  /// In en, this message translates to:
  /// **'In our tests, most months ended inside this range.'**
  String get confidenceNote;

  /// No description provided for @notEnoughForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'No forecast yet'**
  String get notEnoughForecastTitle;

  /// No description provided for @completeDays.
  ///
  /// In en, this message translates to:
  /// **'complete days'**
  String get completeDays;

  /// No description provided for @ruleBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get ruleBudget;

  /// No description provided for @ruleTier.
  ///
  /// In en, this message translates to:
  /// **'Next tier warning'**
  String get ruleTier;

  /// No description provided for @ruleAboveForecast.
  ///
  /// In en, this message translates to:
  /// **'Above forecast'**
  String get ruleAboveForecast;

  /// No description provided for @ruleKwhLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly kWh limit'**
  String get ruleKwhLimit;

  /// No description provided for @ruleBudgetDesc.
  ///
  /// In en, this message translates to:
  /// **'Warns when the bill may pass your budget in JD'**
  String get ruleBudgetDesc;

  /// No description provided for @ruleTierDesc.
  ///
  /// In en, this message translates to:
  /// **'Warns a few kWh before the next, more expensive tier'**
  String get ruleTierDesc;

  /// No description provided for @ruleAboveForecastDesc.
  ///
  /// In en, this message translates to:
  /// **'Warns when you use more than the forecast expected'**
  String get ruleAboveForecastDesc;

  /// No description provided for @ruleKwhLimitDesc.
  ///
  /// In en, this message translates to:
  /// **'Warns when the month passes your kWh limit'**
  String get ruleKwhLimitDesc;

  /// No description provided for @kwhBeforeTier.
  ///
  /// In en, this message translates to:
  /// **'{kwh} kWh before the tier'**
  String kwhBeforeTier(String kwh);

  /// No description provided for @fromDay11.
  ///
  /// In en, this message translates to:
  /// **'From day 11 at the earliest'**
  String get fromDay11;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'paused'**
  String get paused;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}m'**
  String minutesAgo(int n);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}h'**
  String hoursAgo(int n);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}d'**
  String daysAgo(int n);

  /// No description provided for @newCount.
  ///
  /// In en, this message translates to:
  /// **'{n} new'**
  String newCount(int n);

  /// No description provided for @noNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing new'**
  String get noNew;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @alertRules.
  ///
  /// In en, this message translates to:
  /// **'Alert rules'**
  String get alertRules;

  /// No description provided for @alertRulesSub.
  ///
  /// In en, this message translates to:
  /// **'Choose when we warn you'**
  String get alertRulesSub;

  /// No description provided for @noUnread.
  ///
  /// In en, this message translates to:
  /// **'No unread notifications.'**
  String get noUnread;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet. Add alert rules and we will warn you here.'**
  String get noNotifications;

  /// No description provided for @noAlerts.
  ///
  /// In en, this message translates to:
  /// **'No alerts yet.'**
  String get noAlerts;

  /// No description provided for @allMeters.
  ///
  /// In en, this message translates to:
  /// **'All meters'**
  String get allMeters;

  /// No description provided for @measured.
  ///
  /// In en, this message translates to:
  /// **'Measured {value}'**
  String measured(String value);

  /// No description provided for @measuredVsLimit.
  ///
  /// In en, this message translates to:
  /// **'Measured {value} · limit {limit}'**
  String measuredVsLimit(String value, String limit);

  /// No description provided for @noRules.
  ///
  /// In en, this message translates to:
  /// **'No rules yet. Add one to get a warning.'**
  String get noRules;

  /// No description provided for @rulesOncePerMonth.
  ///
  /// In en, this message translates to:
  /// **'Each rule warns once a month. It can warn again if you change the limit or reach a new tier.'**
  String get rulesOncePerMonth;

  /// No description provided for @checkedAfterReading.
  ///
  /// In en, this message translates to:
  /// **'checked after every reading'**
  String get checkedAfterReading;

  /// No description provided for @addRule.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get addRule;

  /// No description provided for @addRuleSub.
  ///
  /// In en, this message translates to:
  /// **'Checked at the next reading'**
  String get addRuleSub;

  /// No description provided for @editRuleSub.
  ///
  /// In en, this message translates to:
  /// **'Change the limit or pause the rule'**
  String get editRuleSub;

  /// No description provided for @limit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get limit;

  /// No description provided for @limitInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a limit above 0.'**
  String get limitInvalid;

  /// No description provided for @tierLimitHelp.
  ///
  /// In en, this message translates to:
  /// **'Warn when this many kWh or fewer are left in the tier.'**
  String get tierLimitHelp;

  /// No description provided for @aboveForecastHelp.
  ///
  /// In en, this message translates to:
  /// **'No limit needed. The comparison starts 7 days after the first forecast of the month, so this comes on day 11 at the earliest.'**
  String get aboveForecastHelp;

  /// No description provided for @ruleActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get ruleActive;

  /// No description provided for @ruleActiveOn.
  ///
  /// In en, this message translates to:
  /// **'You get warnings from this rule'**
  String get ruleActiveOn;

  /// No description provided for @ruleActiveOff.
  ///
  /// In en, this message translates to:
  /// **'Paused: no warnings, old alerts are kept'**
  String get ruleActiveOff;

  /// No description provided for @deleteRule.
  ///
  /// In en, this message translates to:
  /// **'Delete rule'**
  String get deleteRule;

  /// No description provided for @deleteRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this rule?'**
  String get deleteRuleTitle;

  /// No description provided for @deleteRuleBody.
  ///
  /// In en, this message translates to:
  /// **'Its alerts and notifications are deleted too. To keep them, pause the rule instead.'**
  String get deleteRuleBody;

  /// No description provided for @deleteRuleNote.
  ///
  /// In en, this message translates to:
  /// **'Deleting also deletes the alerts of this rule. Pausing keeps them.'**
  String get deleteRuleNote;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @errRuleExists.
  ///
  /// In en, this message translates to:
  /// **'This meter already has this rule. Edit it instead.'**
  String get errRuleExists;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'You will need your email and password to sign in again.'**
  String get signOutBody;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personalDetails;

  /// No description provided for @personalDetailsSub.
  ///
  /// In en, this message translates to:
  /// **'Name, mobile and language'**
  String get personalDetailsSub;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageNote.
  ///
  /// In en, this message translates to:
  /// **'Notifications also change to the language you choose.'**
  String get languageNote;

  /// No description provided for @emailLocked.
  ///
  /// In en, this message translates to:
  /// **'The email cannot be changed'**
  String get emailLocked;

  /// No description provided for @detailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Your details were saved.'**
  String get detailsSaved;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your password was changed.'**
  String get passwordUpdated;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'This deletes everything, for ever'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your account, meters, readings, bills, alert rules, notifications and appliances are deleted. This cannot be undone.'**
  String get deleteAccountBody;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// No description provided for @keepMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get keepMyAccount;

  /// No description provided for @appliances.
  ///
  /// In en, this message translates to:
  /// **'Appliances'**
  String get appliances;

  /// No description provided for @appliancesSub.
  ///
  /// In en, this message translates to:
  /// **'What each one uses'**
  String get appliancesSub;

  /// No description provided for @appliancesTotal.
  ///
  /// In en, this message translates to:
  /// **'All appliances together'**
  String get appliancesTotal;

  /// No description provided for @kwhAMonth.
  ///
  /// In en, this message translates to:
  /// **'kWh a month'**
  String get kwhAMonth;

  /// No description provided for @noAppliances.
  ///
  /// In en, this message translates to:
  /// **'No appliances yet. Add the ones you use most to see what they cost you.'**
  String get noAppliances;

  /// No description provided for @appliancesNote.
  ///
  /// In en, this message translates to:
  /// **'Estimates from the power and the hours you enter. Your meter readings are the real use.'**
  String get appliancesNote;

  /// No description provided for @addAppliance.
  ///
  /// In en, this message translates to:
  /// **'Add appliance'**
  String get addAppliance;

  /// No description provided for @editAppliance.
  ///
  /// In en, this message translates to:
  /// **'Edit appliance'**
  String get editAppliance;

  /// No description provided for @applianceFormSub.
  ///
  /// In en, this message translates to:
  /// **'Power and hours give the estimate'**
  String get applianceFormSub;

  /// No description provided for @applianceType.
  ///
  /// In en, this message translates to:
  /// **'Appliance'**
  String get applianceType;

  /// No description provided for @referenceModel.
  ///
  /// In en, this message translates to:
  /// **'Reference model'**
  String get referenceModel;

  /// No description provided for @referenceOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional. Compare with a known model'**
  String get referenceOptional;

  /// No description provided for @pickReference.
  ///
  /// In en, this message translates to:
  /// **'Choose a reference model'**
  String get pickReference;

  /// No description provided for @noReference.
  ///
  /// In en, this message translates to:
  /// **'No reference'**
  String get noReference;

  /// No description provided for @noReferencesForType.
  ///
  /// In en, this message translates to:
  /// **'No reference models for this appliance yet.'**
  String get noReferencesForType;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reference;

  /// No description provided for @noReferenceChosen.
  ///
  /// In en, this message translates to:
  /// **'No reference model chosen, so there is nothing to compare with.'**
  String get noReferenceChosen;

  /// No description provided for @ratedPower.
  ///
  /// In en, this message translates to:
  /// **'Rated power'**
  String get ratedPower;

  /// No description provided for @unitW.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get unitW;

  /// No description provided for @unitHours.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get unitHours;

  /// No description provided for @powerHelp.
  ///
  /// In en, this message translates to:
  /// **'On the label of the appliance'**
  String get powerHelp;

  /// No description provided for @powerFromReference.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use the reference power'**
  String get powerFromReference;

  /// No description provided for @powerInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a power above 0'**
  String get powerInvalid;

  /// No description provided for @hoursPerDay.
  ///
  /// In en, this message translates to:
  /// **'Hours a day'**
  String get hoursPerDay;

  /// No description provided for @hoursInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter hours from 0 to 24'**
  String get hoursInvalid;

  /// No description provided for @estimateAppearsHere.
  ///
  /// In en, this message translates to:
  /// **'Enter the power and hours to see the estimate.'**
  String get estimateAppearsHere;

  /// No description provided for @estimatedUse.
  ///
  /// In en, this message translates to:
  /// **'Estimated use'**
  String get estimatedUse;

  /// No description provided for @saveAppliance.
  ///
  /// In en, this message translates to:
  /// **'Save appliance'**
  String get saveAppliance;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @deleteAppliance.
  ///
  /// In en, this message translates to:
  /// **'Delete appliance'**
  String get deleteAppliance;

  /// No description provided for @deleteApplianceTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this appliance?'**
  String get deleteApplianceTitle;

  /// No description provided for @deleteApplianceBody.
  ///
  /// In en, this message translates to:
  /// **'Its estimate is removed. Your readings and bills do not change.'**
  String get deleteApplianceBody;

  /// No description provided for @comparedWithReference.
  ///
  /// In en, this message translates to:
  /// **'Compared with the reference'**
  String get comparedWithReference;

  /// No description provided for @yourAppliance.
  ///
  /// In en, this message translates to:
  /// **'Your appliance'**
  String get yourAppliance;

  /// No description provided for @cmpHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get cmpHigh;

  /// No description provided for @cmpNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get cmpNormal;

  /// No description provided for @cmpLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get cmpLow;

  /// No description provided for @hoursADay.
  ///
  /// In en, this message translates to:
  /// **'{n} h a day'**
  String hoursADay(String n);

  /// No description provided for @shareOfLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{n}% of last month\'s use'**
  String shareOfLastMonth(String n);

  /// No description provided for @morePowerThanRef.
  ///
  /// In en, this message translates to:
  /// **'Uses {n}% more power than the reference'**
  String morePowerThanRef(String n);

  /// No description provided for @lessPowerThanRef.
  ///
  /// In en, this message translates to:
  /// **'Uses {n}% less power than the reference'**
  String lessPowerThanRef(String n);

  /// No description provided for @appAirConditioner.
  ///
  /// In en, this message translates to:
  /// **'Air conditioner'**
  String get appAirConditioner;

  /// No description provided for @appRefrigerator.
  ///
  /// In en, this message translates to:
  /// **'Refrigerator'**
  String get appRefrigerator;

  /// No description provided for @appWaterHeater.
  ///
  /// In en, this message translates to:
  /// **'Water heater'**
  String get appWaterHeater;

  /// No description provided for @appElectricHeater.
  ///
  /// In en, this message translates to:
  /// **'Electric heater'**
  String get appElectricHeater;

  /// No description provided for @appWashingMachine.
  ///
  /// In en, this message translates to:
  /// **'Washing machine'**
  String get appWashingMachine;

  /// No description provided for @appTelevision.
  ///
  /// In en, this message translates to:
  /// **'Television'**
  String get appTelevision;

  /// No description provided for @appOven.
  ///
  /// In en, this message translates to:
  /// **'Oven'**
  String get appOven;

  /// No description provided for @appMicrowave.
  ///
  /// In en, this message translates to:
  /// **'Microwave'**
  String get appMicrowave;

  /// No description provided for @appIron.
  ///
  /// In en, this message translates to:
  /// **'Iron'**
  String get appIron;

  /// No description provided for @appLighting.
  ///
  /// In en, this message translates to:
  /// **'Lighting'**
  String get appLighting;

  /// No description provided for @appWaterPump.
  ///
  /// In en, this message translates to:
  /// **'Water pump'**
  String get appWaterPump;

  /// No description provided for @appOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get appOther;

  /// No description provided for @paceTitle.
  ///
  /// In en, this message translates to:
  /// **'At your pace of {kwh} kWh a day'**
  String paceTitle(String kwh);

  /// No description provided for @paceReachTier.
  ///
  /// In en, this message translates to:
  /// **'You reach tier {tier} in about {days} days. There the price goes up to {rate} fils.'**
  String paceReachTier(int tier, int days, String rate);

  /// No description provided for @paceStayTier.
  ///
  /// In en, this message translates to:
  /// **'You stay in tier {tier} until the end of the month. Well done.'**
  String paceStayTier(int tier);

  /// No description provided for @lastSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get lastSevenDays;

  /// No description provided for @avgADay.
  ///
  /// In en, this message translates to:
  /// **'{kwh} kWh/day'**
  String avgADay(String kwh);

  /// No description provided for @usesTheMost.
  ///
  /// In en, this message translates to:
  /// **'Uses the most'**
  String get usesTheMost;

  /// No description provided for @aboutKwhAMonth.
  ///
  /// In en, this message translates to:
  /// **'About {kwh} kWh a month'**
  String aboutKwhAMonth(String kwh);

  /// No description provided for @addAppliancesHint.
  ///
  /// In en, this message translates to:
  /// **'Which appliance uses the most? Add your appliances to find out.'**
  String get addAppliancesHint;

  /// No description provided for @qaReadings.
  ///
  /// In en, this message translates to:
  /// **'Readings'**
  String get qaReadings;

  /// No description provided for @qaCalculator.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get qaCalculator;

  /// No description provided for @qaDevice.
  ///
  /// In en, this message translates to:
  /// **'Simulator'**
  String get qaDevice;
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
