// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Voltsight';

  @override
  String get tagline => 'See every kilowatt.';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get started';

  @override
  String get tryAgain => 'Try again';

  @override
  String get unitJd => 'JD';

  @override
  String get unitKwh => 'kWh';

  @override
  String get unitFils => 'fils';

  @override
  String get onb1Title => 'Understand your electricity use';

  @override
  String get onb1Body =>
      'Type the number on your meter. Voltsight works out your daily and monthly kWh.';

  @override
  String get onb1MeterShows => 'Your meter shows';

  @override
  String get onb1SinceLast => 'Since last reading';

  @override
  String get onb2Title => 'Know your bill early';

  @override
  String get onb2Body =>
      'See the cost per tier, and how many kWh are left before the price goes up.';

  @override
  String get onb2BillSoFar => 'Bill so far';

  @override
  String tierRate(int tier, String rate) {
    return 'Tier $tier · $rate';
  }

  @override
  String tierOnly(int tier) {
    return 'Tier $tier';
  }

  @override
  String get onb3Title => 'Get warned in time';

  @override
  String get onb3Body =>
      'Set a kWh limit or a budget in JD. We alert you before the month ends.';

  @override
  String get onb3Budget => 'Budget';

  @override
  String get onb3BudgetSub => 'Forecast is above 12 JD';

  @override
  String get onb3NextTier => 'Next tier';

  @override
  String get onb3NextTierSub => 'Only 19.4 kWh left';

  @override
  String get onb3AboveForecast => 'Above forecast';

  @override
  String get onb3AboveForecastSub => 'Use is higher than expected';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to your account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get signIn => 'Sign in';

  @override
  String get newHere => 'New here?';

  @override
  String get createAccount => 'Create account';

  @override
  String get sessionEnded => 'Please log in again. Your session has ended.';

  @override
  String get tooManyAttempts =>
      'Too many attempts. Wait a minute, then try again.';

  @override
  String waitSeconds(int seconds) {
    return 'Wait ${seconds}s';
  }

  @override
  String get fullName => 'Full name';

  @override
  String get mobile => 'Mobile';

  @override
  String get passwordHint => '8–64 characters, with a letter and a digit';

  @override
  String get appLanguage => 'App language';

  @override
  String get acceptPrivacyPrefix => 'I have read and accept the ';

  @override
  String get privacyNoticeLink => 'privacy notice';

  @override
  String get mustAcceptPrivacy =>
      'Please accept the privacy notice to continue.';

  @override
  String get privacyTitle => 'Privacy notice';

  @override
  String get privacyStoredTitle => 'What we store';

  @override
  String get privacyStoredBody =>
      'Your name, email and mobile number, your meters, the readings you enter, and the settings of your alerts.';

  @override
  String get privacyWhoTitle => 'Who can see it';

  @override
  String get privacyWhoBody =>
      'Only you. Your data is not shared or sold. The project team can see it only to fix problems.';

  @override
  String get privacyDeleteTitle => 'Deleting your account';

  @override
  String get privacyDeleteBody =>
      'When you delete your account, all your data is deleted with it.';

  @override
  String get privacyEstimateTitle => 'Bills are estimates';

  @override
  String get privacyEstimateBody =>
      'Voltsight calculates an estimate from your readings. It is not an official bill from your electricity company.';

  @override
  String get accept => 'Accept';

  @override
  String get notNow => 'Not now';

  @override
  String get forgotTitle => 'Forgot password';

  @override
  String get forgotSubtitle => 'We will email you a reset code';

  @override
  String get sendCode => 'Send code';

  @override
  String get codeSent =>
      'If this email is registered, a reset code has been sent.';

  @override
  String get enterCode => 'Enter the code';

  @override
  String get sendAgain => 'Send again';

  @override
  String get resetTitle => 'Reset password';

  @override
  String get resetSubtitle => 'The code works once, for 30 minutes';

  @override
  String get resetCode => 'Code from the email';

  @override
  String get newPassword => 'New password';

  @override
  String get saveNewPassword => 'Save new password';

  @override
  String get sendNewCode => 'Send a new code';

  @override
  String get passwordChanged =>
      'Password changed. Sign in with your new password.';

  @override
  String get vRequired => 'This field is required';

  @override
  String get vEmail => 'Enter a valid email';

  @override
  String get vMobile => 'Enter a Jordanian mobile, e.g. 0791234567';

  @override
  String get vPassword => '8–64 characters, with a letter and a digit';

  @override
  String get vFullName => 'Name must be 2–150 characters';

  @override
  String get errOffline => 'Cannot reach the server. Check your connection.';

  @override
  String get errServer => 'Something went wrong, try again.';

  @override
  String get errSession => 'Please log in again.';

  @override
  String get errTooMany => 'Too many attempts, try again in a minute.';

  @override
  String get errInvalidCredentials => 'Invalid email or password.';

  @override
  String get errAccountDisabled => 'This account is disabled.';

  @override
  String get errEmailTaken => 'An account with this email already exists.';

  @override
  String get errConsentRequired =>
      'You must accept the privacy notice to create an account.';

  @override
  String get errInvalidResetCode => 'The reset code is invalid or has expired.';

  @override
  String get errWrongPassword => 'The password is incorrect.';

  @override
  String get errNotFound => 'This item no longer exists.';

  @override
  String get offlineTitle => 'No connection';

  @override
  String get serverErrorTitle => 'Something went wrong';

  @override
  String get tabHome => 'Home';

  @override
  String get tabAnalytics => 'Analytics';

  @override
  String get tabBill => 'Bill';

  @override
  String get tabAlerts => 'Alerts';

  @override
  String get tabProfile => 'Profile';

  @override
  String get comingSoon => 'Coming in the next phase';

  @override
  String get signOut => 'Sign out';

  @override
  String goodMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String goodAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String goodEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get myMeters => 'My meters';

  @override
  String metersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meters',
      one: '1 meter',
    );
    return '$_temp0';
  }

  @override
  String get addMeterTitle => 'Add a meter';

  @override
  String get addMeter => 'Add meter';

  @override
  String get meterNumber => 'Meter number';

  @override
  String get company => 'Distribution company';

  @override
  String get governorate => 'Governorate';

  @override
  String get category => 'Category';

  @override
  String get nicknameOptional => 'Nickname (optional)';

  @override
  String get demoMeter => 'Demo meter';

  @override
  String get demoMeterSub => 'Can generate sample readings';

  @override
  String get meterNumberHint =>
      'The number is printed on your meter and paper bill.';

  @override
  String get catSubsidized => 'Subsidized';

  @override
  String get catNonSubsidized => 'Non-subsidized';

  @override
  String get catService => 'Service meter';

  @override
  String get catSubsidizedShort => 'Subsidized';

  @override
  String get catNonSubsidizedShort => 'Non-subs.';

  @override
  String get catServiceShort => 'Service';

  @override
  String get companyJEPCO => 'Jordan Electric Power Company';

  @override
  String get companyIDECO => 'Irbid District Electricity Company';

  @override
  String get companyEDCO => 'Electricity Distribution Company';

  @override
  String get selected => 'Selected';

  @override
  String get demo => 'Demo';

  @override
  String get lastReading => 'Last reading';

  @override
  String get noReadingYet => 'No reading yet';

  @override
  String get holdToEdit => 'Press and hold a meter to edit it.';

  @override
  String get meterAddedTitle => 'Meter added';

  @override
  String get meterAddedBody =>
      'Your meter is ready. Add its first reading to start tracking.';

  @override
  String get enterFirstReading => 'Enter first reading';

  @override
  String get householdProfile => 'Household profile';

  @override
  String get householdProfileSub => 'People, area, AC and heating';

  @override
  String get goHome => 'Go to home';

  @override
  String get savedNonSubsidizedTitle => 'Saved as non-subsidized';

  @override
  String get savedNonSubsidizedBody =>
      'You already have a subsidized meter. Each account can have only one, so this meter was saved as non-subsidized.';

  @override
  String get ok => 'OK';

  @override
  String get editThisMeter => 'Edit this meter';

  @override
  String get editMeter => 'Edit meter';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get deleteMeter => 'Delete meter';

  @override
  String deleteMeterTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteMeterBody =>
      'Its readings, bills, alert rules, alerts and appliances are deleted too. This cannot be undone.';

  @override
  String get keepMeter => 'Keep meter';

  @override
  String householdSubtitle(String name) {
    return '$name · everything is optional';
  }

  @override
  String get people => 'People';

  @override
  String get area => 'Area (m²)';

  @override
  String get airConditioning => 'Air conditioning';

  @override
  String get airConditioningSub => 'Do you have an AC?';

  @override
  String get waterHeater => 'Water heater';

  @override
  String get heating => 'Heating';

  @override
  String get typeElectric => 'Electric';

  @override
  String get typeSolar => 'Solar';

  @override
  String get typeGas => 'Gas';

  @override
  String get typeDiesel => 'Diesel';

  @override
  String get typeNone => 'None';

  @override
  String get householdNote =>
      'Fields you leave empty are cleared when you save.';

  @override
  String get saveProfile => 'Save profile';

  @override
  String get vWholeNumber => 'Enter a whole number, 1 or more';

  @override
  String get vPositiveNumber => 'Enter a number above 0';

  @override
  String get addFirstMeterTitle => 'Add your first meter';

  @override
  String get addFirstMeterBody =>
      'Voltsight needs your meter number, company and category to estimate your bill.';

  @override
  String get tryDemoMeter => 'Try a demo meter';

  @override
  String get billSoFar => 'Bill so far this month';

  @override
  String kwhLeft(String kwh) {
    return '$kwh kWh left';
  }

  @override
  String beforeRate(String rate) {
    return ' before $rate fils per kWh';
  }

  @override
  String get highestTier => 'You are in the highest tier';

  @override
  String get today => 'Today';

  @override
  String dayLabel(String date) {
    return 'Last day · $date';
  }

  @override
  String kwhThisMonth(String kwh) {
    return '$kwh kWh this month';
  }

  @override
  String get lastMonth => 'Last month';

  @override
  String get noDataYet => 'No data yet';

  @override
  String get monthEndForecast => 'Month-end forecast';

  @override
  String forecastRange(String low, String high) {
    return 'Range $low – $high';
  }

  @override
  String get notEnoughForecast => 'Add a few more readings to see a forecast.';

  @override
  String budgetPercent(int percent) {
    return 'Budget $percent%';
  }

  @override
  String budgetOver(String amount) {
    return 'The forecast is $amount over your budget';
  }

  @override
  String get budgetOk => 'The forecast is within your budget';

  @override
  String get addReading => 'Add reading';

  @override
  String get disclaimer => 'Estimate – not an official bill';

  @override
  String get noTariffTitle => 'The bill cannot be calculated yet';

  @override
  String get noTariffBody =>
      'No tariff is in force for this month yet. Your readings are still saved.';

  @override
  String get errMeterNumberTaken =>
      'This meter number is already registered for this company.';

  @override
  String get errSubsidizedExists => 'You already have a subsidized meter.';

  @override
  String get errInvalidReference => 'Unknown company, governorate or category.';

  @override
  String get errMeterNotFound => 'This meter no longer exists.';

  @override
  String get errNoTariff => 'The bill cannot be calculated yet.';
}
