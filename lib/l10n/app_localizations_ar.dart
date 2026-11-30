// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'القطار القادم';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navStations => 'المحطات';

  @override
  String get navMap => 'الخريطة';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get menuSettings => 'الإعدادات';

  @override
  String get menuAbout => 'حول التطبيق';

  @override
  String get switchToDarkTheme => 'التبديل إلى المظهر الداكن';

  @override
  String get switchToLightTheme => 'التبديل إلى المظهر الفاتح';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get comingSoon => 'هذه الشاشة قادمة قريبًا.';

  @override
  String get aboutDescription =>
      'قطارات الضواحي القادمة للشركة الوطنية للسكك الحديدية التونسية حول تونس وفي الساحل.';

  @override
  String get aboutTimetableSource =>
      'المواعيد: الشركة الوطنية للسكك الحديدية التونسية، مواعيد شتاء 2026–2027.';

  @override
  String get aboutMapSource =>
      'الخريطة والسكك: © المساهمون في OpenStreetMap ‏(ODbL).';

  @override
  String get authWelcome => 'مرحبًا';

  @override
  String get authWelcomeSubtitle => 'سجّل الدخول لمتابعة قطاراتك.';

  @override
  String get authSignInTitle => 'تسجيل الدخول';

  @override
  String get authRegisterTitle => 'إنشاء حساب';

  @override
  String get authRegisterSubtitle => 'بعض المعلومات للبدء.';

  @override
  String get authForgotTitle => 'نسيت كلمة المرور';

  @override
  String get authForgotHelp =>
      'أدخل بريدك الإلكتروني. سنرسل لك رابطًا لاختيار كلمة مرور جديدة.';

  @override
  String authResetSent(String email) {
    return 'إذا كان هناك حساب مرتبط بـ $email، فقد أُرسل إليه رابط. تحقّق أيضًا من مجلد الرسائل غير المرغوب فيها.';
  }

  @override
  String get fieldName => 'الاسم';

  @override
  String get fieldEmail => 'البريد الإلكتروني';

  @override
  String get fieldPassword => 'كلمة المرور';

  @override
  String get fieldConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get passwordHint => '8 أحرف على الأقل، منها حرف ورقم';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get actionSignIn => 'تسجيل الدخول';

  @override
  String get actionRegister => 'إنشاء حساب';

  @override
  String get actionGoogle => 'المتابعة باستخدام Google';

  @override
  String get actionForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get actionSendResetLink => 'إرسال الرابط';

  @override
  String get actionBackToSignIn => 'العودة إلى تسجيل الدخول';

  @override
  String get actionSignOut => 'تسجيل الخروج';

  @override
  String get noAccountYet => 'ليس لديك حساب؟';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get orSeparator => 'أو';

  @override
  String get errNameRequired => 'أدخل اسمك.';

  @override
  String get errNameTooShort => 'يجب أن يتكوّن الاسم من حرفين على الأقل.';

  @override
  String get errEmailRequired => 'أدخل بريدك الإلكتروني.';

  @override
  String get errEmailInvalid =>
      'عنوان البريد الإلكتروني غير صالح. مثال: name@example.com';

  @override
  String get errPasswordRequired => 'أدخل كلمة المرور.';

  @override
  String get errPasswordTooShort =>
      'يجب أن تتكوّن كلمة المرور من 8 أحرف على الأقل.';

  @override
  String get errPasswordWeak =>
      'يجب أن تحتوي كلمة المرور على حرف ورقم على الأقل.';

  @override
  String get errPasswordMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get authErrInvalidEmail => 'عنوان البريد الإلكتروني غير صالح.';

  @override
  String get authErrWrongCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authErrEmailInUse =>
      'يوجد حساب بهذا البريد الإلكتروني بالفعل. سجّل الدخول بدلًا من ذلك.';

  @override
  String get authErrWeakPassword =>
      'كلمة المرور هذه ضعيفة جدًا. اختر كلمة أطول.';

  @override
  String get authErrUserDisabled => 'تم تعطيل هذا الحساب.';

  @override
  String get authErrTooManyRequests =>
      'محاولات كثيرة جدًا. أعد المحاولة بعد بضع دقائق.';

  @override
  String get authErrNetwork =>
      'لا يوجد اتصال بالإنترنت. تحقّق من الشبكة وأعد المحاولة.';

  @override
  String get authErrUnknown => 'حدث خطأ. أعد المحاولة.';

  @override
  String get profileNoName => 'مسافر';

  @override
  String get loading => 'جارٍ التحميل…';
}
