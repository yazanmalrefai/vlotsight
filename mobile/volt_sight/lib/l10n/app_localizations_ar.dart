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
}
