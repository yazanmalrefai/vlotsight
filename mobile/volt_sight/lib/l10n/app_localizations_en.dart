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
      'Your meter is ready. Connect the meter simulator so its readings start coming in.';

  @override
  String get meterAddedDemoBody =>
      'Your demo meter is ready. Fill a demo history first, then connect the meter simulator.';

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
  String get notEnoughForecast =>
      'The forecast appears after the first 3 days of the month.';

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

  @override
  String get errReadingsUpToDate => 'There is already a reading for today.';

  @override
  String get errMeterNotSimulated =>
      'Only demo meters can create sample readings.';

  @override
  String get errInvalidDateRange => 'The start date is after the end date.';

  @override
  String get deviceTitle => 'Meter simulator';

  @override
  String get deviceSubtitle => 'Readings come from the simulator every hour';

  @override
  String get statusNotConnected => 'Not connected';

  @override
  String get statusWaiting => 'Waiting for the first reading';

  @override
  String get statusOnline => 'Online, sending readings';

  @override
  String get statusOffline => 'The meter is not sending readings';

  @override
  String get bannerNotConnected =>
      'Connect the meter simulator to start getting readings.';

  @override
  String get connectSimulator => 'Connect the simulator';

  @override
  String get newKey => 'Create a new key';

  @override
  String get newKeyWarning =>
      'A new key replaces the old one, which stops working at once.';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get disconnectTitle => 'Disconnect the simulator?';

  @override
  String get disconnectBody =>
      'The key stops working. Readings already saved stay.';

  @override
  String get keyShownOnce =>
      'Copy this key into the meter simulator. It is shown only once.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get deviceKeyLabel => 'Device key';

  @override
  String get keyCreated => 'Key created';

  @override
  String get lastSimReading => 'Last reading from the simulator';

  @override
  String get deviceHowTo =>
      'Create a key, copy it into the meter simulator program and start it. The status turns green when readings arrive.';

  @override
  String get readingHistory => 'Reading history';

  @override
  String get readingHistorySub => 'Sent by the meter simulator';

  @override
  String get noReadingsMonth => 'No readings in this month';

  @override
  String get meterReplaced => 'Meter replaced';

  @override
  String get loadMore => 'Load more';

  @override
  String get sourceSimulated => 'Simulator';

  @override
  String get sourceManual => 'Manual';

  @override
  String get demoHistory => 'Demo history';

  @override
  String get demoHistorySub => 'Past readings for this demo meter';

  @override
  String get days => 'Days';

  @override
  String get profileLow => 'Low';

  @override
  String get profileLowSub => 'About 5 kWh a day';

  @override
  String get profileTypical => 'Typical';

  @override
  String get profileTypicalSub => 'About 12 kWh a day';

  @override
  String get profileHigh => 'High';

  @override
  String get profileHighSub => 'About 23 kWh a day';

  @override
  String get createReadings => 'Create readings';

  @override
  String get demoTip =>
      'Use 365 days for a demo. Do this once, before connecting the simulator.';

  @override
  String demoResult(int count, String from, String to, String avg) {
    return '$count readings created, $from to $to, about $avg kWh a day.';
  }

  @override
  String get billThisMonth => 'Bill this month';

  @override
  String periodUntilToday(String from, String to) {
    return '$from–$to · until today';
  }

  @override
  String leftInTier(int tier, int rate) {
    return ' in tier $tier, then $rate fils per kWh';
  }

  @override
  String tierLine(int tier, String kwh, int rate) {
    return 'Tier $tier · $kwh kWh × $rate fils';
  }

  @override
  String get energy => 'Energy';

  @override
  String get subsidyDeduction => 'Subsidy deduction';

  @override
  String get ceiling => 'Ceiling';

  @override
  String get otherCharges => 'Other charges';

  @override
  String get total => 'Total';

  @override
  String get tariff => 'Tariff';

  @override
  String tariffName(String name) {
    return 'Tariff: $name';
  }

  @override
  String get forecast => 'Forecast';

  @override
  String forecastBy(String amount, String day) {
    return '$amount by $day';
  }

  @override
  String get pastBills => 'Past bills';

  @override
  String get billCalculator => 'Bill calculator';

  @override
  String get billCalculatorSub => 'What if I use more?';

  @override
  String get noBillsYear => 'No bills in this year.';

  @override
  String get oldBillsTariff =>
      'Old bills keep the tariff that was in force in their month.';

  @override
  String get complete => 'Complete';

  @override
  String get notComplete => 'Not complete';

  @override
  String get completeMonth => 'complete month';

  @override
  String get untilToday => 'until today';

  @override
  String get billForecast => 'forecast';

  @override
  String get withoutSubsidy => 'Without subsidy';

  @override
  String get priceCeiling => 'Subsidized price ceiling';

  @override
  String get ceilingApplied => 'Applied';

  @override
  String get ceilingNotReached => 'Not reached';

  @override
  String get calculatorSub => 'Try any use. Nothing is saved';

  @override
  String get kwhInMonth => 'kWh in the month';

  @override
  String get kwhRange => '0 to 1,000,000';

  @override
  String get month => 'Month';

  @override
  String get estimatedBill => 'Estimated bill';

  @override
  String get ceilingAppliedNote =>
      'Ceiling applied: you never pay more than the non-subsidized price.';

  @override
  String get errBillNotFound => 'This bill was not found.';

  @override
  String get last12Months => 'last 12 months';

  @override
  String get allYears => 'all years';

  @override
  String get compareTwoPeriods => 'compare two periods';

  @override
  String get daily => 'Daily';

  @override
  String get monthly => 'Monthly';

  @override
  String get yearly => 'Yearly';

  @override
  String get compare => 'Compare';

  @override
  String get noUseYet => 'No use to show yet.';

  @override
  String get legendReading => 'Reading';

  @override
  String get legendSpread => 'Spread between readings';

  @override
  String get averageDay => 'Average day';

  @override
  String get highestDay => 'Highest day';

  @override
  String readingsThisMonth(int count) {
    return '$count readings this month';
  }

  @override
  String get fullMonth => 'Full month';

  @override
  String get highest => 'Highest';

  @override
  String get averageMonth => 'Average month';

  @override
  String get cost12Months => 'Cost, 12 months';

  @override
  String get lastMonthPreset => 'Last month';

  @override
  String get sameMonthLastYear => 'Same month last year';

  @override
  String get pickDates => 'Pick dates';

  @override
  String get firstPeriod => 'First period';

  @override
  String get secondPeriod => 'Period to compare with';

  @override
  String get compareNotEnough =>
      'There is not enough data to compare yet. A period needs at least one complete day with readings.';

  @override
  String kwhMore(String kwh) {
    return '$kwh kWh more';
  }

  @override
  String kwhLess(String kwh) {
    return '$kwh kWh less';
  }

  @override
  String get aboutSame => 'About the same';

  @override
  String percentAbove(String pct, String period) {
    return '$pct% above $period';
  }

  @override
  String percentBelow(String pct, String period) {
    return '$pct% below $period';
  }

  @override
  String get cost => 'Cost';

  @override
  String get kwhADay => 'kWh a day';

  @override
  String get compareFairNote =>
      'Only complete days count, and the same number of days in both months.';

  @override
  String get compareIncomplete =>
      'Readings are missing for a part of a period, so the result may be lower than the real use.';

  @override
  String basedOnDaysUntil(String day) {
    return 'Based on complete days until $day';
  }

  @override
  String get expectedBill => 'Expected bill';

  @override
  String kwhBy(String kwh, String day) {
    return '$kwh kWh by $day';
  }

  @override
  String lowKwh(String kwh) {
    return 'Low · $kwh kWh';
  }

  @override
  String highKwh(String kwh) {
    return 'High · $kwh kWh';
  }

  @override
  String mayEndInTier(int next, int now) {
    return 'The month may end in tier $next. You are in tier $now now.';
  }

  @override
  String get expectedPerTier => 'Expected bill per tier';

  @override
  String get usedUntilNow => 'Used until now';

  @override
  String get method => 'Method';

  @override
  String get methodModel => 'Prediction model';

  @override
  String get methodAverage => 'Daily average';

  @override
  String get confidenceNote =>
      'In our tests, most months ended inside this range.';

  @override
  String get notEnoughForecastTitle => 'No forecast yet';

  @override
  String get completeDays => 'complete days';

  @override
  String get ruleBudget => 'Monthly budget';

  @override
  String get ruleTier => 'Next tier warning';

  @override
  String get ruleAboveForecast => 'Above forecast';

  @override
  String get ruleKwhLimit => 'Monthly kWh limit';

  @override
  String get ruleBudgetDesc => 'Warns when the bill may pass your budget in JD';

  @override
  String get ruleTierDesc =>
      'Warns a few kWh before the next, more expensive tier';

  @override
  String get ruleAboveForecastDesc =>
      'Warns when you use more than the forecast expected';

  @override
  String get ruleKwhLimitDesc => 'Warns when the month passes your kWh limit';

  @override
  String kwhBeforeTier(String kwh) {
    return '$kwh kWh before the tier';
  }

  @override
  String get fromDay11 => 'From day 11 at the earliest';

  @override
  String get paused => 'paused';

  @override
  String get justNow => 'now';

  @override
  String minutesAgo(int n) {
    return '${n}m';
  }

  @override
  String hoursAgo(int n) {
    return '${n}h';
  }

  @override
  String daysAgo(int n) {
    return '${n}d';
  }

  @override
  String newCount(int n) {
    return '$n new';
  }

  @override
  String get noNew => 'Nothing new';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get all => 'All';

  @override
  String get unread => 'Unread';

  @override
  String get history => 'History';

  @override
  String get alertRules => 'Alert rules';

  @override
  String get alertRulesSub => 'Choose when we warn you';

  @override
  String get noUnread => 'No unread notifications.';

  @override
  String get noNotifications =>
      'No notifications yet. Add alert rules and we will warn you here.';

  @override
  String get noAlerts => 'No alerts yet.';

  @override
  String get allMeters => 'All meters';

  @override
  String measured(String value) {
    return 'Measured $value';
  }

  @override
  String measuredVsLimit(String value, String limit) {
    return 'Measured $value · limit $limit';
  }

  @override
  String get noRules => 'No rules yet. Add one to get a warning.';

  @override
  String get rulesOncePerMonth =>
      'Each rule warns once a month. It can warn again if you change the limit or reach a new tier.';

  @override
  String get checkedAfterReading => 'checked after every reading';

  @override
  String get addRule => 'Add rule';

  @override
  String get addRuleSub => 'Checked at the next reading';

  @override
  String get editRuleSub => 'Change the limit or pause the rule';

  @override
  String get limit => 'Limit';

  @override
  String get limitInvalid => 'Enter a limit above 0.';

  @override
  String get tierLimitHelp =>
      'Warn when this many kWh or fewer are left in the tier.';

  @override
  String get aboveForecastHelp =>
      'No limit needed. The comparison starts 7 days after the first forecast of the month, so this comes on day 11 at the earliest.';

  @override
  String get ruleActive => 'Active';

  @override
  String get ruleActiveOn => 'You get warnings from this rule';

  @override
  String get ruleActiveOff => 'Paused: no warnings, old alerts are kept';

  @override
  String get deleteRule => 'Delete rule';

  @override
  String get deleteRuleTitle => 'Delete this rule?';

  @override
  String get deleteRuleBody =>
      'Its alerts and notifications are deleted too. To keep them, pause the rule instead.';

  @override
  String get deleteRuleNote =>
      'Deleting also deletes the alerts of this rule. Pausing keeps them.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get errRuleExists =>
      'This meter already has this rule. Edit it instead.';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutBody =>
      'You will need your email and password to sign in again.';

  @override
  String get personalDetails => 'Personal details';

  @override
  String get personalDetailsSub => 'Name, mobile and language';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageNote =>
      'Notifications also change to the language you choose.';

  @override
  String get emailLocked => 'The email cannot be changed';

  @override
  String get detailsSaved => 'Your details were saved.';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get passwordUpdated => 'Your password was changed.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'This deletes everything, for ever';

  @override
  String get deleteAccountBody =>
      'Your account, meters, readings, bills, alert rules, notifications and appliances are deleted. This cannot be undone.';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get keepMyAccount => 'Keep my account';

  @override
  String get appliances => 'Appliances';

  @override
  String get appliancesSub => 'What each one uses';

  @override
  String get appliancesTotal => 'All appliances together';

  @override
  String get kwhAMonth => 'kWh a month';

  @override
  String get noAppliances =>
      'No appliances yet. Add the ones you use most to see what they cost you.';

  @override
  String get appliancesNote =>
      'Estimates from the power and the hours you enter. Your meter readings are the real use.';

  @override
  String get addAppliance => 'Add appliance';

  @override
  String get editAppliance => 'Edit appliance';

  @override
  String get applianceFormSub => 'Power and hours give the estimate';

  @override
  String get applianceType => 'Appliance';

  @override
  String get referenceModel => 'Reference model';

  @override
  String get referenceOptional => 'Optional. Compare with a known model';

  @override
  String get pickReference => 'Choose a reference model';

  @override
  String get noReference => 'No reference';

  @override
  String get noReferencesForType =>
      'No reference models for this appliance yet.';

  @override
  String get reference => 'Reference';

  @override
  String get noReferenceChosen =>
      'No reference model chosen, so there is nothing to compare with.';

  @override
  String get ratedPower => 'Rated power';

  @override
  String get unitW => 'W';

  @override
  String get unitHours => 'h';

  @override
  String get powerHelp => 'On the label of the appliance';

  @override
  String get powerFromReference => 'Leave empty to use the reference power';

  @override
  String get powerInvalid => 'Enter a power above 0';

  @override
  String get hoursPerDay => 'Hours a day';

  @override
  String get hoursInvalid => 'Enter hours from 0 to 24';

  @override
  String get estimateAppearsHere =>
      'Enter the power and hours to see the estimate.';

  @override
  String get estimatedUse => 'Estimated use';

  @override
  String get saveAppliance => 'Save appliance';

  @override
  String get edit => 'Edit';

  @override
  String get deleteAppliance => 'Delete appliance';

  @override
  String get deleteApplianceTitle => 'Delete this appliance?';

  @override
  String get deleteApplianceBody =>
      'Its estimate is removed. Your readings and bills do not change.';

  @override
  String get comparedWithReference => 'Compared with the reference';

  @override
  String get yourAppliance => 'Your appliance';

  @override
  String get cmpHigh => 'High';

  @override
  String get cmpNormal => 'Normal';

  @override
  String get cmpLow => 'Low';

  @override
  String hoursADay(String n) {
    return '$n h a day';
  }

  @override
  String shareOfLastMonth(String n) {
    return '$n% of last month\'s use';
  }

  @override
  String morePowerThanRef(String n) {
    return 'Uses $n% more power than the reference';
  }

  @override
  String lessPowerThanRef(String n) {
    return 'Uses $n% less power than the reference';
  }

  @override
  String get appAirConditioner => 'Air conditioner';

  @override
  String get appRefrigerator => 'Refrigerator';

  @override
  String get appWaterHeater => 'Water heater';

  @override
  String get appElectricHeater => 'Electric heater';

  @override
  String get appWashingMachine => 'Washing machine';

  @override
  String get appTelevision => 'Television';

  @override
  String get appOven => 'Oven';

  @override
  String get appMicrowave => 'Microwave';

  @override
  String get appIron => 'Iron';

  @override
  String get appLighting => 'Lighting';

  @override
  String get appWaterPump => 'Water pump';

  @override
  String get appOther => 'Other';

  @override
  String paceTitle(String kwh) {
    return 'At your pace of $kwh kWh a day';
  }

  @override
  String paceReachTier(int tier, int days, String rate) {
    return 'You reach tier $tier in about $days days. There the price goes up to $rate fils.';
  }

  @override
  String paceStayTier(int tier) {
    return 'You stay in tier $tier until the end of the month. Well done.';
  }

  @override
  String get lastSevenDays => 'Last 7 days';

  @override
  String avgADay(String kwh) {
    return '$kwh kWh/day';
  }

  @override
  String get usesTheMost => 'Uses the most';

  @override
  String aboutKwhAMonth(String kwh) {
    return 'About $kwh kWh a month';
  }

  @override
  String get addAppliancesHint =>
      'Which appliance uses the most? Add your appliances to find out.';

  @override
  String get qaReadings => 'Readings';

  @override
  String get qaCalculator => 'Calculator';

  @override
  String get qaDevice => 'Simulator';
}
