// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Voltsight';

  @override
  String get tagline => 'شاهد كل كيلوواط.';

  @override
  String get skip => 'تخطي';

  @override
  String get next => 'التالي';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get unitJd => 'د.أ';

  @override
  String get unitKwh => 'ك.و.س';

  @override
  String get unitFils => 'فلس';

  @override
  String get onb1Title => 'افهم استهلاكك للكهرباء';

  @override
  String get onb1Body =>
      'اكتب الرقم الظاهر على عدادك، ويحسب Voltsight استهلاكك اليومي والشهري.';

  @override
  String get onb1MeterShows => 'عدادك يُظهر';

  @override
  String get onb1SinceLast => 'منذ آخر قراءة';

  @override
  String get onb2Title => 'اعرف فاتورتك مبكراً';

  @override
  String get onb2Body =>
      'شاهد التكلفة لكل شريحة، وكم بقي من الكيلوواط قبل أن يرتفع السعر.';

  @override
  String get onb2BillSoFar => 'الفاتورة حتى الآن';

  @override
  String tierRate(int tier, String rate) {
    return 'الشريحة $tier · $rate';
  }

  @override
  String tierOnly(int tier) {
    return 'الشريحة $tier';
  }

  @override
  String get onb3Title => 'تنبيه في الوقت المناسب';

  @override
  String get onb3Body =>
      'حدد حداً للكيلوواط أو ميزانية بالدينار، وننبهك قبل نهاية الشهر.';

  @override
  String get onb3Budget => 'الميزانية';

  @override
  String get onb3BudgetSub => 'التوقع أعلى من 12 د.أ';

  @override
  String get onb3NextTier => 'الشريحة التالية';

  @override
  String get onb3NextTierSub => 'بقي 19.4 ك.و.س فقط';

  @override
  String get onb3AboveForecast => 'أعلى من التوقع';

  @override
  String get onb3AboveForecastSub => 'الاستهلاك أعلى من المتوقع';

  @override
  String get loginTitle => 'أهلاً بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول إلى حسابك';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get newHere => 'جديد هنا؟';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get sessionEnded => 'يرجى تسجيل الدخول مرة أخرى. انتهت جلستك.';

  @override
  String get tooManyAttempts => 'محاولات كثيرة. انتظر دقيقة ثم حاول مرة أخرى.';

  @override
  String waitSeconds(int seconds) {
    return 'انتظر $seconds ث';
  }

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get mobile => 'رقم الهاتف';

  @override
  String get passwordHint => 'من 8 إلى 64 حرفاً، تحتوي على حرف ورقم';

  @override
  String get appLanguage => 'لغة التطبيق';

  @override
  String get acceptPrivacyPrefix => 'قرأت وأوافق على ';

  @override
  String get privacyNoticeLink => 'إشعار الخصوصية';

  @override
  String get mustAcceptPrivacy => 'يرجى الموافقة على إشعار الخصوصية للمتابعة.';

  @override
  String get privacyTitle => 'إشعار الخصوصية';

  @override
  String get privacyStoredTitle => 'ما الذي نحفظه';

  @override
  String get privacyStoredBody =>
      'اسمك وبريدك الإلكتروني ورقم هاتفك، وعداداتك، والقراءات التي تدخلها، وإعدادات التنبيهات.';

  @override
  String get privacyWhoTitle => 'من يمكنه رؤيتها';

  @override
  String get privacyWhoBody =>
      'أنت فقط. لا تتم مشاركة بياناتك أو بيعها. يمكن لفريق المشروع رؤيتها فقط لإصلاح المشاكل.';

  @override
  String get privacyDeleteTitle => 'حذف حسابك';

  @override
  String get privacyDeleteBody => 'عند حذف حسابك، تُحذف جميع بياناتك معه.';

  @override
  String get privacyEstimateTitle => 'الفواتير تقديرية';

  @override
  String get privacyEstimateBody =>
      'يحسب Voltsight تقديراً من قراءاتك. وهو ليس فاتورة رسمية من شركة الكهرباء.';

  @override
  String get accept => 'موافق';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get forgotTitle => 'نسيت كلمة المرور';

  @override
  String get forgotSubtitle => 'سنرسل لك رمز إعادة التعيين بالبريد';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get codeSent =>
      'إذا كان هذا البريد مسجلاً، فقد تم إرسال رمز إعادة التعيين.';

  @override
  String get enterCode => 'إدخال الرمز';

  @override
  String get sendAgain => 'إرسال مرة أخرى';

  @override
  String get resetTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get resetSubtitle => 'يعمل الرمز مرة واحدة، لمدة 30 دقيقة';

  @override
  String get resetCode => 'الرمز من البريد';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get saveNewPassword => 'حفظ كلمة المرور الجديدة';

  @override
  String get sendNewCode => 'إرسال رمز جديد';

  @override
  String get passwordChanged =>
      'تم تغيير كلمة المرور. سجّل الدخول بكلمة المرور الجديدة.';

  @override
  String get vRequired => 'هذا الحقل مطلوب';

  @override
  String get vEmail => 'أدخل بريداً إلكترونياً صحيحاً';

  @override
  String get vMobile => 'أدخل رقماً أردنياً، مثل 0791234567';

  @override
  String get vPassword => 'من 8 إلى 64 حرفاً، تحتوي على حرف ورقم';

  @override
  String get vFullName => 'يجب أن يكون الاسم من 2 إلى 150 حرفاً';

  @override
  String get errOffline => 'تعذر الوصول إلى الخادم. تحقق من اتصالك.';

  @override
  String get errServer => 'حدث خطأ ما، حاول مرة أخرى.';

  @override
  String get errSession => 'يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get errTooMany => 'محاولات كثيرة، حاول بعد دقيقة.';

  @override
  String get errInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errAccountDisabled => 'هذا الحساب معطّل.';

  @override
  String get errEmailTaken => 'يوجد حساب بهذا البريد الإلكتروني.';

  @override
  String get errConsentRequired =>
      'يجب الموافقة على إشعار الخصوصية لإنشاء حساب.';

  @override
  String get errInvalidResetCode =>
      'رمز إعادة التعيين غير صحيح أو منتهي الصلاحية.';

  @override
  String get errWrongPassword => 'كلمة المرور غير صحيحة.';

  @override
  String get errNotFound => 'هذا العنصر لم يعد موجوداً.';

  @override
  String get offlineTitle => 'لا يوجد اتصال';

  @override
  String get serverErrorTitle => 'حدث خطأ ما';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabAnalytics => 'التحليلات';

  @override
  String get tabBill => 'الفاتورة';

  @override
  String get tabAlerts => 'التنبيهات';

  @override
  String get tabProfile => 'الملف الشخصي';

  @override
  String get comingSoon => 'قادم في المرحلة التالية';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String goodMorning(String name) {
    return 'صباح الخير، $name';
  }

  @override
  String goodAfternoon(String name) {
    return 'نهارك سعيد، $name';
  }

  @override
  String goodEvening(String name) {
    return 'مساء الخير، $name';
  }

  @override
  String get myMeters => 'عداداتي';

  @override
  String metersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عداد',
      few: '$count عدادات',
      two: 'عدادان',
      one: 'عداد واحد',
    );
    return '$_temp0';
  }

  @override
  String get addMeterTitle => 'إضافة عداد';

  @override
  String get addMeter => 'إضافة العداد';

  @override
  String get meterNumber => 'رقم العداد';

  @override
  String get company => 'شركة التوزيع';

  @override
  String get governorate => 'المحافظة';

  @override
  String get category => 'الفئة';

  @override
  String get nicknameOptional => 'اسم مختصر (اختياري)';

  @override
  String get demoMeter => 'عداد تجريبي';

  @override
  String get demoMeterSub => 'يمكنه توليد قراءات تجريبية';

  @override
  String get meterNumberHint => 'الرقم مطبوع على عدادك وعلى الفاتورة الورقية.';

  @override
  String get catSubsidized => 'مدعوم';

  @override
  String get catNonSubsidized => 'غير مدعوم';

  @override
  String get catService => 'عداد خدمات';

  @override
  String get catSubsidizedShort => 'مدعوم';

  @override
  String get catNonSubsidizedShort => 'غير مدعوم';

  @override
  String get catServiceShort => 'خدمات';

  @override
  String get companyJEPCO => 'شركة الكهرباء الأردنية';

  @override
  String get companyIDECO => 'شركة كهرباء محافظة إربد';

  @override
  String get companyEDCO => 'شركة توزيع الكهرباء';

  @override
  String get selected => 'المحدد';

  @override
  String get demo => 'تجريبي';

  @override
  String get lastReading => 'آخر قراءة';

  @override
  String get noReadingYet => 'لا توجد قراءة بعد';

  @override
  String get holdToEdit => 'اضغط مطولاً على العداد لتعديله.';

  @override
  String get meterAddedTitle => 'تمت إضافة العداد';

  @override
  String get meterAddedBody =>
      'عدادك جاهز. اربط محاكي العداد لتبدأ قراءاته بالوصول.';

  @override
  String get meterAddedDemoBody =>
      'عدادك التجريبي جاهز. أنشئ سجلاً تجريبياً أولاً، ثم اربط محاكي العداد.';

  @override
  String get householdProfile => 'بيانات المنزل';

  @override
  String get householdProfileSub => 'الأفراد، المساحة، المكيف والتدفئة';

  @override
  String get goHome => 'الذهاب للرئيسية';

  @override
  String get savedNonSubsidizedTitle => 'تم الحفظ كغير مدعوم';

  @override
  String get savedNonSubsidizedBody =>
      'لديك عداد مدعوم مسبقاً. يمكن لكل حساب امتلاك عداد مدعوم واحد فقط، لذلك تم حفظ هذا العداد كغير مدعوم.';

  @override
  String get ok => 'حسناً';

  @override
  String get editThisMeter => 'تعديل هذا العداد';

  @override
  String get editMeter => 'تعديل العداد';

  @override
  String get save => 'حفظ';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get deleteMeter => 'حذف العداد';

  @override
  String deleteMeterTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get deleteMeterBody =>
      'سيتم حذف قراءاته وفواتيره وقواعد التنبيه والتنبيهات والأجهزة أيضاً. لا يمكن التراجع عن ذلك.';

  @override
  String get keepMeter => 'الإبقاء على العداد';

  @override
  String householdSubtitle(String name) {
    return '$name · كل الحقول اختيارية';
  }

  @override
  String get people => 'عدد الأفراد';

  @override
  String get area => 'المساحة (م²)';

  @override
  String get airConditioning => 'التكييف';

  @override
  String get airConditioningSub => 'هل لديك مكيف؟';

  @override
  String get waterHeater => 'سخان المياه';

  @override
  String get heating => 'التدفئة';

  @override
  String get typeElectric => 'كهربائي';

  @override
  String get typeSolar => 'شمسي';

  @override
  String get typeGas => 'غاز';

  @override
  String get typeDiesel => 'ديزل';

  @override
  String get typeNone => 'لا يوجد';

  @override
  String get householdNote => 'الحقول التي تتركها فارغة تُمسح عند الحفظ.';

  @override
  String get saveProfile => 'حفظ البيانات';

  @override
  String get vWholeNumber => 'أدخل عدداً صحيحاً، 1 أو أكثر';

  @override
  String get vPositiveNumber => 'أدخل رقماً أكبر من 0';

  @override
  String get addFirstMeterTitle => 'أضف عدادك الأول';

  @override
  String get addFirstMeterBody =>
      'يحتاج Voltsight رقم عدادك والشركة والفئة لتقدير فاتورتك.';

  @override
  String get tryDemoMeter => 'جرّب عداداً تجريبياً';

  @override
  String get billSoFar => 'الفاتورة حتى الآن هذا الشهر';

  @override
  String kwhLeft(String kwh) {
    return 'بقي $kwh ك.و.س';
  }

  @override
  String beforeRate(String rate) {
    return ' قبل $rate فلس لكل ك.و.س';
  }

  @override
  String get highestTier => 'أنت في أعلى شريحة';

  @override
  String get today => 'اليوم';

  @override
  String dayLabel(String date) {
    return 'آخر يوم · $date';
  }

  @override
  String kwhThisMonth(String kwh) {
    return '$kwh ك.و.س هذا الشهر';
  }

  @override
  String get lastMonth => 'الشهر الماضي';

  @override
  String get noDataYet => 'لا توجد بيانات بعد';

  @override
  String get monthEndForecast => 'توقع نهاية الشهر';

  @override
  String forecastRange(String low, String high) {
    return 'النطاق $low – $high';
  }

  @override
  String get notEnoughForecast => 'يظهر التوقع بعد أول 3 أيام من الشهر.';

  @override
  String budgetPercent(int percent) {
    return 'الميزانية $percent%';
  }

  @override
  String budgetOver(String amount) {
    return 'التوقع أعلى من ميزانيتك بـ $amount';
  }

  @override
  String get budgetOk => 'التوقع ضمن ميزانيتك';

  @override
  String get disclaimer => 'تقدير – ليست فاتورة رسمية';

  @override
  String get noTariffTitle => 'لا يمكن حساب الفاتورة بعد';

  @override
  String get noTariffBody =>
      'لا توجد تعرفة سارية لهذا الشهر بعد. قراءاتك محفوظة.';

  @override
  String get errMeterNumberTaken => 'رقم العداد هذا مسجل مسبقاً لهذه الشركة.';

  @override
  String get errSubsidizedExists => 'لديك عداد مدعوم مسبقاً.';

  @override
  String get errInvalidReference => 'شركة أو محافظة أو فئة غير معروفة.';

  @override
  String get errMeterNotFound => 'هذا العداد لم يعد موجوداً.';

  @override
  String get errNoTariff => 'لا يمكن حساب الفاتورة بعد.';

  @override
  String get errReadingsUpToDate => 'توجد قراءة لهذا اليوم مسبقاً.';

  @override
  String get errMeterNotSimulated =>
      'العدادات التجريبية فقط يمكنها إنشاء قراءات تجريبية.';

  @override
  String get errInvalidDateRange => 'تاريخ البداية بعد تاريخ النهاية.';

  @override
  String get deviceTitle => 'محاكي العداد';

  @override
  String get deviceSubtitle => 'تصل القراءات من المحاكي كل ساعة';

  @override
  String get statusNotConnected => 'غير مربوط';

  @override
  String get statusWaiting => 'بانتظار أول قراءة';

  @override
  String get statusOnline => 'متصل ويرسل القراءات';

  @override
  String get statusOffline => 'العداد لا يرسل قراءات';

  @override
  String get bannerNotConnected => 'اربط محاكي العداد لتبدأ القراءات بالوصول.';

  @override
  String get connectSimulator => 'ربط المحاكي';

  @override
  String get newKey => 'إنشاء مفتاح جديد';

  @override
  String get newKeyWarning =>
      'المفتاح الجديد يحل محل القديم، ويتوقف القديم عن العمل فوراً.';

  @override
  String get disconnect => 'فصل';

  @override
  String get disconnectTitle => 'فصل المحاكي؟';

  @override
  String get disconnectBody =>
      'سيتوقف المفتاح عن العمل. تبقى القراءات المحفوظة.';

  @override
  String get keyShownOnce =>
      'انسخ هذا المفتاح إلى محاكي العداد. يظهر مرة واحدة فقط.';

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'تم النسخ';

  @override
  String get deviceKeyLabel => 'مفتاح الجهاز';

  @override
  String get keyCreated => 'تاريخ إنشاء المفتاح';

  @override
  String get lastSimReading => 'آخر قراءة من المحاكي';

  @override
  String get deviceHowTo =>
      'أنشئ مفتاحاً، وانسخه إلى برنامج محاكي العداد ثم شغّله. تصبح الحالة خضراء عند وصول القراءات.';

  @override
  String get readingHistory => 'سجل القراءات';

  @override
  String get readingHistorySub => 'مرسلة من محاكي العداد';

  @override
  String get noReadingsMonth => 'لا توجد قراءات في هذا الشهر';

  @override
  String get meterReplaced => 'تم تبديل العداد';

  @override
  String get loadMore => 'عرض المزيد';

  @override
  String get sourceSimulated => 'المحاكي';

  @override
  String get sourceManual => 'يدوي';

  @override
  String get demoHistory => 'سجل تجريبي';

  @override
  String get demoHistorySub => 'قراءات سابقة لهذا العداد التجريبي';

  @override
  String get days => 'الأيام';

  @override
  String get profileLow => 'منخفض';

  @override
  String get profileLowSub => 'حوالي 5 ك.و.س يومياً';

  @override
  String get profileTypical => 'معتاد';

  @override
  String get profileTypicalSub => 'حوالي 12 ك.و.س يومياً';

  @override
  String get profileHigh => 'مرتفع';

  @override
  String get profileHighSub => 'حوالي 23 ك.و.س يومياً';

  @override
  String get createReadings => 'إنشاء القراءات';

  @override
  String get demoTip =>
      'استخدم 365 يوماً للعرض. افعل ذلك مرة واحدة، قبل ربط المحاكي.';

  @override
  String demoResult(int count, String from, String to, String avg) {
    return 'تم إنشاء $count قراءة، من $from إلى $to، بمعدل $avg ك.و.س يومياً.';
  }

  @override
  String get billThisMonth => 'فاتورة هذا الشهر';

  @override
  String periodUntilToday(String from, String to) {
    return '$from–$to · حتى اليوم';
  }

  @override
  String leftInTier(int tier, int rate) {
    return ' في الشريحة $tier، ثم $rate فلس لكل ك.و.س';
  }

  @override
  String tierLine(int tier, String kwh, int rate) {
    return 'الشريحة $tier · $kwh ك.و.س × $rate فلس';
  }

  @override
  String get energy => 'الطاقة';

  @override
  String get subsidyDeduction => 'خصم الدعم';

  @override
  String get ceiling => 'السقف';

  @override
  String get otherCharges => 'رسوم أخرى';

  @override
  String get total => 'المجموع';

  @override
  String get tariff => 'التعرفة';

  @override
  String tariffName(String name) {
    return 'التعرفة: $name';
  }

  @override
  String get forecast => 'التوقع';

  @override
  String forecastBy(String amount, String day) {
    return '$amount حتى $day';
  }

  @override
  String get pastBills => 'الفواتير السابقة';

  @override
  String get billCalculator => 'حاسبة الفاتورة';

  @override
  String get billCalculatorSub => 'ماذا لو استهلكت أكثر؟';

  @override
  String get noBillsYear => 'لا توجد فواتير في هذه السنة.';

  @override
  String get oldBillsTariff =>
      'تحتفظ الفواتير القديمة بالتعرفة التي كانت سارية في شهرها.';

  @override
  String get complete => 'مكتملة';

  @override
  String get notComplete => 'غير مكتملة';

  @override
  String get completeMonth => 'شهر مكتمل';

  @override
  String get untilToday => 'حتى اليوم';

  @override
  String get billForecast => 'توقع';

  @override
  String get withoutSubsidy => 'بدون دعم';

  @override
  String get priceCeiling => 'سقف السعر المدعوم';

  @override
  String get ceilingApplied => 'مطبّق';

  @override
  String get ceilingNotReached => 'لم يتم الوصول إليه';

  @override
  String get calculatorSub => 'جرّب أي استهلاك. لا يتم حفظ شيء';

  @override
  String get kwhInMonth => 'ك.و.س في الشهر';

  @override
  String get kwhRange => 'من 0 إلى 1,000,000';

  @override
  String get month => 'الشهر';

  @override
  String get estimatedBill => 'الفاتورة المقدّرة';

  @override
  String get ceilingAppliedNote =>
      'تم تطبيق السقف: لن تدفع أبداً أكثر من السعر غير المدعوم.';

  @override
  String get errBillNotFound => 'لم يتم العثور على هذه الفاتورة.';

  @override
  String get last12Months => 'آخر 12 شهراً';

  @override
  String get allYears => 'كل السنوات';

  @override
  String get compareTwoPeriods => 'مقارنة فترتين';

  @override
  String get daily => 'يومي';

  @override
  String get monthly => 'شهري';

  @override
  String get yearly => 'سنوي';

  @override
  String get compare => 'مقارنة';

  @override
  String get noUseYet => 'لا يوجد استهلاك لعرضه بعد.';

  @override
  String get legendReading => 'قراءة';

  @override
  String get legendSpread => 'موزّع بين القراءات';

  @override
  String get averageDay => 'متوسط اليوم';

  @override
  String get highestDay => 'أعلى يوم';

  @override
  String readingsThisMonth(int count) {
    return '$count قراءة هذا الشهر';
  }

  @override
  String get fullMonth => 'شهر كامل';

  @override
  String get highest => 'الأعلى';

  @override
  String get averageMonth => 'متوسط الشهر';

  @override
  String get cost12Months => 'التكلفة، 12 شهراً';

  @override
  String get lastMonthPreset => 'الشهر الماضي';

  @override
  String get sameMonthLastYear => 'نفس الشهر من العام الماضي';

  @override
  String get pickDates => 'اختر التواريخ';

  @override
  String get firstPeriod => 'الفترة الأولى';

  @override
  String get secondPeriod => 'الفترة للمقارنة';

  @override
  String get compareNotEnough =>
      'لا توجد بيانات كافية للمقارنة بعد. تحتاج كل فترة إلى يوم مكتمل واحد على الأقل فيه قراءات.';

  @override
  String kwhMore(String kwh) {
    return '$kwh ك.و.س أكثر';
  }

  @override
  String kwhLess(String kwh) {
    return '$kwh ك.و.س أقل';
  }

  @override
  String get aboutSame => 'تقريباً نفس الاستهلاك';

  @override
  String percentAbove(String pct, String period) {
    return 'أعلى بنسبة $pct% من $period';
  }

  @override
  String percentBelow(String pct, String period) {
    return 'أقل بنسبة $pct% من $period';
  }

  @override
  String get cost => 'التكلفة';

  @override
  String get kwhADay => 'ك.و.س يومياً';

  @override
  String get compareFairNote =>
      'تُحسب الأيام المكتملة فقط، وبنفس عدد الأيام في الشهرين.';

  @override
  String get compareIncomplete =>
      'بعض القراءات ناقصة في جزء من الفترة، لذلك قد تكون النتيجة أقل من الاستهلاك الحقيقي.';

  @override
  String basedOnDaysUntil(String day) {
    return 'بناءً على الأيام المكتملة حتى $day';
  }

  @override
  String get expectedBill => 'الفاتورة المتوقعة';

  @override
  String kwhBy(String kwh, String day) {
    return '$kwh ك.و.س حتى $day';
  }

  @override
  String lowKwh(String kwh) {
    return 'الأدنى · $kwh ك.و.س';
  }

  @override
  String highKwh(String kwh) {
    return 'الأعلى · $kwh ك.و.س';
  }

  @override
  String mayEndInTier(int next, int now) {
    return 'قد ينتهي الشهر في الشريحة $next. أنت الآن في الشريحة $now.';
  }

  @override
  String get expectedPerTier => 'الفاتورة المتوقعة لكل شريحة';

  @override
  String get usedUntilNow => 'المستهلك حتى الآن';

  @override
  String get method => 'الطريقة';

  @override
  String get methodModel => 'نموذج تنبؤ';

  @override
  String get methodAverage => 'المتوسط اليومي';

  @override
  String get confidenceNote =>
      'في اختباراتنا، انتهت معظم الأشهر ضمن هذا النطاق.';

  @override
  String get notEnoughForecastTitle => 'لا يوجد توقع بعد';

  @override
  String get completeDays => 'أيام مكتملة';

  @override
  String get ruleBudget => 'الميزانية الشهرية';

  @override
  String get ruleTier => 'تنبيه الشريحة التالية';

  @override
  String get ruleAboveForecast => 'أعلى من التوقع';

  @override
  String get ruleKwhLimit => 'حد الكيلوواط الشهري';

  @override
  String get ruleBudgetDesc =>
      'ينبّهك عندما قد تتجاوز الفاتورة ميزانيتك بالدينار';

  @override
  String get ruleTierDesc => 'ينبّهك قبل الشريحة التالية الأغلى ببضع ك.و.س';

  @override
  String get ruleAboveForecastDesc =>
      'ينبّهك عندما تستهلك أكثر مما توقعه التطبيق';

  @override
  String get ruleKwhLimitDesc => 'ينبّهك عندما يتجاوز الشهر حد الكيلوواط';

  @override
  String kwhBeforeTier(String kwh) {
    return '$kwh ك.و.س قبل الشريحة';
  }

  @override
  String get fromDay11 => 'من اليوم 11 على الأقل';

  @override
  String get paused => 'متوقف';

  @override
  String get justNow => 'الآن';

  @override
  String minutesAgo(int n) {
    return '$n د';
  }

  @override
  String hoursAgo(int n) {
    return '$n س';
  }

  @override
  String daysAgo(int n) {
    return '$n ي';
  }

  @override
  String newCount(int n) {
    return '$n جديد';
  }

  @override
  String get noNew => 'لا جديد';

  @override
  String get markAllRead => 'تعليم الكل كمقروء';

  @override
  String get all => 'الكل';

  @override
  String get unread => 'غير المقروءة';

  @override
  String get history => 'السجل';

  @override
  String get alertRules => 'قواعد التنبيه';

  @override
  String get alertRulesSub => 'اختر متى ننبّهك';

  @override
  String get noUnread => 'لا توجد إشعارات غير مقروءة.';

  @override
  String get noNotifications =>
      'لا توجد إشعارات بعد. أضف قواعد تنبيه وسننبّهك هنا.';

  @override
  String get noAlerts => 'لا توجد تنبيهات بعد.';

  @override
  String get allMeters => 'كل العدادات';

  @override
  String measured(String value) {
    return 'القيمة $value';
  }

  @override
  String measuredVsLimit(String value, String limit) {
    return 'القيمة $value · الحد $limit';
  }

  @override
  String get noRules => 'لا توجد قواعد بعد. أضف قاعدة لتصلك التنبيهات.';

  @override
  String get rulesOncePerMonth =>
      'كل قاعدة تنبّه مرة واحدة في الشهر. يمكن أن تنبّه مرة أخرى إذا غيّرت الحد أو وصلت إلى شريحة جديدة.';

  @override
  String get checkedAfterReading => 'تُفحص بعد كل قراءة';

  @override
  String get addRule => 'إضافة قاعدة';

  @override
  String get addRuleSub => 'تُفحص عند القراءة التالية';

  @override
  String get editRuleSub => 'غيّر الحد أو أوقف القاعدة';

  @override
  String get limit => 'الحد';

  @override
  String get limitInvalid => 'أدخل حداً أكبر من 0.';

  @override
  String get tierLimitHelp =>
      'ننبّهك عندما يبقى هذا العدد من ك.و.س أو أقل في الشريحة.';

  @override
  String get aboveForecastHelp =>
      'لا تحتاج إلى حد. تبدأ المقارنة بعد 7 أيام من أول توقع في الشهر، لذلك يصل هذا التنبيه في اليوم 11 على الأقل.';

  @override
  String get ruleActive => 'فعّالة';

  @override
  String get ruleActiveOn => 'تصلك تنبيهات هذه القاعدة';

  @override
  String get ruleActiveOff => 'متوقفة: لا تنبيهات، والتنبيهات القديمة محفوظة';

  @override
  String get deleteRule => 'حذف القاعدة';

  @override
  String get deleteRuleTitle => 'حذف هذه القاعدة؟';

  @override
  String get deleteRuleBody =>
      'تُحذف تنبيهاتها وإشعاراتها أيضاً. للاحتفاظ بها، أوقف القاعدة بدلاً من حذفها.';

  @override
  String get deleteRuleNote =>
      'الحذف يحذف تنبيهات هذه القاعدة أيضاً. الإيقاف يحتفظ بها.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get errRuleExists =>
      'لدى هذا العداد هذه القاعدة بالفعل. عدّلها بدلاً من ذلك.';

  @override
  String get signOutTitle => 'تسجيل الخروج؟';

  @override
  String get signOutBody =>
      'ستحتاج إلى بريدك الإلكتروني وكلمة المرور لتسجيل الدخول مرة أخرى.';

  @override
  String get personalDetails => 'البيانات الشخصية';

  @override
  String get personalDetailsSub => 'الاسم ورقم الهاتف واللغة';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get languageNote =>
      'تتغير لغة الإشعارات أيضاً إلى اللغة التي تختارها.';

  @override
  String get emailLocked => 'لا يمكن تغيير البريد الإلكتروني';

  @override
  String get detailsSaved => 'تم حفظ بياناتك.';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get passwordUpdated => 'تم تغيير كلمة المرور.';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountTitle => 'سيُحذف كل شيء نهائياً';

  @override
  String get deleteAccountBody =>
      'يُحذف حسابك وعداداتك وقراءاتك وفواتيرك وقواعد التنبيه والإشعارات والأجهزة. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteMyAccount => 'احذف حسابي';

  @override
  String get keepMyAccount => 'أبقِ حسابي';

  @override
  String get appliances => 'الأجهزة';

  @override
  String get appliancesSub => 'استهلاك كل جهاز';

  @override
  String get appliancesTotal => 'كل الأجهزة معاً';

  @override
  String get kwhAMonth => 'ك.و.س شهرياً';

  @override
  String get noAppliances =>
      'لا توجد أجهزة بعد. أضف الأجهزة التي تستخدمها أكثر لترى كم تكلّفك.';

  @override
  String get appliancesNote =>
      'تقديرات من القدرة وساعات التشغيل التي تُدخلها. قراءات العداد هي الاستهلاك الفعلي.';

  @override
  String get addAppliance => 'أضف جهازاً';

  @override
  String get editAppliance => 'عدّل الجهاز';

  @override
  String get applianceFormSub => 'القدرة والساعات تعطي التقدير';

  @override
  String get applianceType => 'الجهاز';

  @override
  String get referenceModel => 'طراز مرجعي';

  @override
  String get referenceOptional => 'اختياري. قارن مع طراز معروف';

  @override
  String get pickReference => 'اختر طرازاً مرجعياً';

  @override
  String get noReference => 'بدون مرجع';

  @override
  String get noReferencesForType => 'لا توجد طرازات مرجعية لهذا الجهاز بعد.';

  @override
  String get reference => 'المرجع';

  @override
  String get noReferenceChosen => 'لم تختر طرازاً مرجعياً، فلا توجد مقارنة.';

  @override
  String get ratedPower => 'القدرة';

  @override
  String get unitW => 'واط';

  @override
  String get unitHours => 'ساعة';

  @override
  String get powerHelp => 'مكتوبة على ملصق الجهاز';

  @override
  String get powerFromReference => 'اتركها فارغة لتُستخدم قدرة المرجع';

  @override
  String get powerInvalid => 'أدخل قدرة أكبر من 0';

  @override
  String get hoursPerDay => 'ساعات التشغيل يومياً';

  @override
  String get hoursInvalid => 'أدخل ساعات من 0 إلى 24';

  @override
  String get estimateAppearsHere => 'أدخل القدرة والساعات لترى التقدير.';

  @override
  String get estimatedUse => 'الاستهلاك المقدّر';

  @override
  String get saveAppliance => 'احفظ الجهاز';

  @override
  String get edit => 'تعديل';

  @override
  String get deleteAppliance => 'احذف الجهاز';

  @override
  String get deleteApplianceTitle => 'حذف هذا الجهاز؟';

  @override
  String get deleteApplianceBody =>
      'يُحذف تقديره فقط. قراءاتك وفواتيرك لا تتغير.';

  @override
  String get comparedWithReference => 'مقارنة بالمرجع';

  @override
  String get yourAppliance => 'جهازك';

  @override
  String get cmpHigh => 'مرتفع';

  @override
  String get cmpNormal => 'طبيعي';

  @override
  String get cmpLow => 'منخفض';

  @override
  String hoursADay(String n) {
    return '$n ساعة يومياً';
  }

  @override
  String shareOfLastMonth(String n) {
    return '$n% من استهلاك الشهر الماضي';
  }

  @override
  String morePowerThanRef(String n) {
    return 'يستهلك قدرة أكثر من المرجع بـ $n%';
  }

  @override
  String lessPowerThanRef(String n) {
    return 'يستهلك قدرة أقل من المرجع بـ $n%';
  }

  @override
  String get appAirConditioner => 'مكيف';

  @override
  String get appRefrigerator => 'ثلاجة';

  @override
  String get appWaterHeater => 'سخان ماء';

  @override
  String get appElectricHeater => 'مدفأة كهربائية';

  @override
  String get appWashingMachine => 'غسالة';

  @override
  String get appTelevision => 'تلفاز';

  @override
  String get appOven => 'فرن';

  @override
  String get appMicrowave => 'ميكروويف';

  @override
  String get appIron => 'مكواة';

  @override
  String get appLighting => 'إنارة';

  @override
  String get appWaterPump => 'مضخة ماء';

  @override
  String get appOther => 'أخرى';

  @override
  String paceTitle(String kwh) {
    return 'بمعدّلك الحالي $kwh ك.و.س يومياً';
  }

  @override
  String paceReachTier(int tier, int days, String rate) {
    return 'ستصل إلى الشريحة $tier خلال $days أيام تقريباً، وفيها يرتفع السعر إلى $rate فلس.';
  }

  @override
  String paceStayTier(int tier) {
    return 'ستبقى في الشريحة $tier حتى نهاية الشهر. أحسنت.';
  }

  @override
  String get lastSevenDays => 'آخر 7 أيام';

  @override
  String avgADay(String kwh) {
    return '$kwh ك.و.س/يوم';
  }

  @override
  String get usesTheMost => 'الأكثر استهلاكاً';

  @override
  String aboutKwhAMonth(String kwh) {
    return 'حوالي $kwh ك.و.س شهرياً';
  }

  @override
  String get addAppliancesHint => 'أي جهاز يستهلك أكثر؟ أضف أجهزتك لتعرف.';

  @override
  String get qaReadings => 'القراءات';

  @override
  String get qaCalculator => 'الحاسبة';

  @override
  String get qaDevice => 'المحاكي';
}
