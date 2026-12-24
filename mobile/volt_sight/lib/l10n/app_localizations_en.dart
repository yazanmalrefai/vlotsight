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
}
