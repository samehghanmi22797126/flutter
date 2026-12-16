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

  @override
  String get navMyTrains => 'قطاراتي';

  @override
  String get menuProfile => 'ملفي الشخصي';

  @override
  String get menuLive => 'القطارات مباشرة';

  @override
  String get menuHolidays => 'أيام العطل الرسمية';

  @override
  String get menuReport => 'الإبلاغ عن مشكلة';

  @override
  String get actionRetry => 'أعد المحاولة';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionDelete => 'حذف';

  @override
  String get homeNearest => 'أقرب محطة';

  @override
  String get homeChosen => 'المحطة المختارة';

  @override
  String homeDistance(String distance, int minutes) {
    return 'على بعد $distance · $minutes د مشيًا';
  }

  @override
  String get homeChangeStation => 'تغيير المحطة';

  @override
  String get homeUseNearest => 'الأقرب';

  @override
  String get homeLocating => 'جارٍ تحديد موقعك…';

  @override
  String get homePickStation => 'اختيار محطة';

  @override
  String get locationServiceOff => 'خدمة تحديد الموقع متوقفة في هاتفك.';

  @override
  String get locationDenied => 'لا يملك التطبيق إذن الوصول إلى موقعك.';

  @override
  String get locationUnavailable => 'تعذّر تحديد موقعك حاليًا.';

  @override
  String get locationExplain =>
      'اختر محطة، أو اسمح بتحديد الموقع لعرض أقرب محطة.';

  @override
  String get locationOpenSettings => 'فتح الإعدادات';

  @override
  String towards(String station) {
    return 'باتجاه $station';
  }

  @override
  String get departingNow => 'الآن';

  @override
  String inMinutes(int minutes) {
    return 'بعد $minutes د';
  }

  @override
  String inHoursMinutes(int hours, int minutes) {
    return 'بعد $hours س $minutes د';
  }

  @override
  String trainNumber(int number) {
    return 'القطار $number';
  }

  @override
  String get thenAt => 'بعد ذلك';

  @override
  String get noMoreTrainsToday => 'لا قطارات أخرى اليوم.';

  @override
  String firstTomorrow(String time) {
    return 'أول قطار غدًا على الساعة $time';
  }

  @override
  String get serviceWeekday => 'توقيت أيام الأسبوع';

  @override
  String get serviceSaturday => 'توقيت يوم السبت';

  @override
  String get serviceSunday => 'توقيت يوم الأحد';

  @override
  String serviceHoliday(String holiday) {
    return '$holiday: توقيت يوم الأحد';
  }

  @override
  String liveDelay(int minutes) {
    return '+$minutes د';
  }

  @override
  String get liveOnTime => 'في الموعد';

  @override
  String get liveCancelled => 'ملغى';

  @override
  String liveDelayAt(int minutes, String station) {
    return 'تأخير $minutes د في $station';
  }

  @override
  String liveOnTimeAt(String station) {
    return 'في الموعد في $station';
  }

  @override
  String liveLastSeen(String time) {
    return 'آخر مرور مسجّل حوالي $time';
  }

  @override
  String get liveNotTracked =>
      'لا تتبّع مباشر على هذا الخط: المواعيد النظرية فقط.';

  @override
  String get liveNoReport => 'لا معلومات مباشرة عن هذا القطار.';

  @override
  String get stationsSearchHint => 'ابحث عن محطة';

  @override
  String stationsNoResult(String query) {
    return 'لا توجد محطة تطابق «$query».';
  }

  @override
  String get stationsFavorites => 'المفضلة';

  @override
  String get stationsAll => 'كل المحطات';

  @override
  String get addFavorite => 'إضافة إلى المفضلة';

  @override
  String get removeFavorite => 'إزالة من المفضلة';

  @override
  String get regionTunis => 'أحواز تونس';

  @override
  String get regionSahel => 'الساحل';

  @override
  String get stationNoDepartures =>
      'لا يغادر أي قطار من هنا في هذا الاتجاه اليوم.';

  @override
  String get departed => 'غادر';

  @override
  String get seeOnMap => 'عرض على الخريطة';

  @override
  String get chooseThisStation => 'عرض في الرئيسية';

  @override
  String get trainRunning => 'في الطريق';

  @override
  String get trainNotStarted => 'لم ينطلق بعد';

  @override
  String get trainArrived => 'وصل';

  @override
  String get trainSchedule => 'مواعيد الرحلة';

  @override
  String get trainDeparture => 'الانطلاق';

  @override
  String get trainArrival => 'الوصول';

  @override
  String get trainNotToday => 'لا يسير اليوم';

  @override
  String get daysEveryDay => 'كل يوم';

  @override
  String get daysExceptSundays => 'ما عدا الآحاد والأعياد';

  @override
  String get daysSundaysOnly => 'الآحاد والأعياد فقط';

  @override
  String get daysWeekdaysOnly => 'من الاثنين إلى الجمعة، ما عدا الأعياد';

  @override
  String get daysExceptSaturdays => 'ما عدا يوم السبت';

  @override
  String get followTrain => 'متابعة هذا القطار';

  @override
  String get followPickStation => 'ذكّرني قبل 10 دقائق من انطلاقه من:';

  @override
  String followDone(int number) {
    return 'أنت تتابع القطار $number.';
  }

  @override
  String get followPushFailed =>
      'تمت متابعة القطار، لكن تعذّر إرسال إشعار التأكيد.';

  @override
  String get followFailed => 'تعذّرت متابعة هذا القطار. تحقّق من اتصالك.';

  @override
  String get followNoStop => 'لم تعد لهذا القطار أي انطلاقات اليوم.';

  @override
  String get estimatedPosition => 'موقع تقديري حسب المواعيد';

  @override
  String speedKmh(int speed) {
    return '$speed كم/س';
  }

  @override
  String mapTrainsRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطارات في الطريق',
      one: 'قطار واحد في الطريق',
      zero: 'لا قطارات في الطريق',
    );
    return '$_temp0';
  }

  @override
  String get mapLocateMe => 'موقعي';

  @override
  String get myTrainsFollowed => 'المتابَعة';

  @override
  String get myTrainsNotifications => 'الإشعارات';

  @override
  String get noFollows => 'لا تتابع أي قطار.';

  @override
  String get noFollowsHint =>
      'افتح قطارًا واضغط «متابعة هذا القطار» لتلقّي تذكير قبل انطلاقه.';

  @override
  String followReminder(String station, String time) {
    return 'ينطلق من $station على الساعة $time';
  }

  @override
  String get followReminderSent => 'تم إرسال التذكير';

  @override
  String get followRemoved => 'تمت إزالة القطار من قائمتك.';

  @override
  String get noNotifications => 'لا إشعارات حتى الآن.';

  @override
  String get dataError => 'تعذّر تحميل بياناتك. تحقّق من اتصالك.';

  @override
  String get liveSuburban => 'الضواحي';

  @override
  String get liveMainLines => 'الخطوط الكبرى';

  @override
  String get liveUnreachable =>
      'موقع الشركة الوطنية للسكك الحديدية لا يستجيب حاليًا.';

  @override
  String get liveInvalid => 'أرسلت الشركة بيانات غير مقروءة.';

  @override
  String get liveEmpty => 'لا قطارات في الطريق حاليًا.';

  @override
  String get liveStatusPlanned => 'مبرمج';

  @override
  String get liveStatusRunning => 'في الطريق';

  @override
  String get liveStatusDone => 'وصل';

  @override
  String liveArrival(String time) {
    return 'الوصول $time';
  }

  @override
  String get liveSource =>
      'المصدر: التتبع المباشر للقطارات، الشركة الوطنية للسكك الحديدية';

  @override
  String get holidaysExplain =>
      'في أيام العطل الرسمية تسير القطارات حسب توقيت يوم الأحد. يتم تحديث هذا التقويم تلقائيًا، بما في ذلك الأعياد الدينية عند تأكيد تاريخها.';

  @override
  String holidaysUpdated(String date) {
    return 'تم التحديث في $date';
  }

  @override
  String get holidaysFixedOnly =>
      'لم يتم تنزيل التقويم بعد: الأعياد ذات التاريخ الثابت فقط معروفة.';

  @override
  String get holidaysTentative => 'تاريخ غير مؤكد';

  @override
  String get holidaysToday => 'اليوم';

  @override
  String get holidaysRefreshFailed => 'تعذّر تحديث التقويم. تحقّق من اتصالك.';

  @override
  String get holidaysRefreshed => 'تم تحديث التقويم.';

  @override
  String get reportIntro =>
      'تأخير، قطار ملغى، مشكلة في محطة أو في التطبيق؟ أخبرنا بما حدث.';

  @override
  String get myReports => 'بلاغاتي';

  @override
  String get reportsEmpty => 'لم ترسل أي بلاغ بعد.';

  @override
  String get reportsLoadFailed =>
      'تعذر تحميل بلاغاتك. تحقق من اتصالك بالإنترنت.';

  @override
  String get reportKind => 'نوع المشكلة';

  @override
  String get reportKindDelay => 'تأخير';

  @override
  String get reportKindCancellation => 'قطار ملغى';

  @override
  String get reportKindStation => 'مشكلة في محطة';

  @override
  String get reportKindApp => 'مشكلة في التطبيق';

  @override
  String get reportKindOther => 'أخرى';

  @override
  String get reportTrain => 'رقم القطار (اختياري)';

  @override
  String get reportMessage => 'الوصف';

  @override
  String get reportMessageHint => 'ماذا حدث؟ أين ومتى؟';

  @override
  String get errKindRequired => 'اختر نوع المشكلة.';

  @override
  String get errTrainNumber => 'رقم القطار أرقام فقط، مثلًا 161.';

  @override
  String get errMessageShort => 'صف المشكلة في 10 أحرف على الأقل.';

  @override
  String get errMessageLong => '1000 حرف كحد أقصى.';

  @override
  String get reportSend => 'إرسال';

  @override
  String get reportSent => 'شكرًا! تم إرسال بلاغك.';

  @override
  String get reportFailed => 'فشل الإرسال. تحقّق من اتصالك وأعد المحاولة.';

  @override
  String get profileEdit => 'تعديل الملف الشخصي';

  @override
  String get profileSaved => 'تم حفظ الملف الشخصي.';

  @override
  String get profileSaveFailed => 'تعذّر الحفظ. تحقّق من اتصالك.';

  @override
  String profileFavoritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محطات مفضلة',
      one: 'محطة مفضلة واحدة',
      zero: 'لا محطات مفضلة',
    );
    return '$_temp0';
  }

  @override
  String profileFollowsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطارات متابَعة',
      one: 'قطار متابَع واحد',
      zero: 'لا قطارات متابَعة',
    );
    return '$_temp0';
  }

  @override
  String get notifChannelName => 'القطارات المتابَعة';

  @override
  String get notifChannelDescription =>
      'تأكيدات وتذكيرات قبل انطلاق القطارات التي تتابعها.';

  @override
  String aboutTimetableVersion(String version, String source) {
    return 'المواعيد: الإصدار $version، $source';
  }

  @override
  String get sourceBundled => 'مضمّنة في التطبيق';

  @override
  String get sourceCache => 'نسخة على الهاتف';

  @override
  String get sourceFirestore => 'Cloud Firestore';

  @override
  String aboutValidity(String from, String to) {
    return 'صالحة من $from إلى $to';
  }

  @override
  String get aboutHolidaySource =>
      'العطل الرسمية: تقويم Google العام للأعياد التونسية.';

  @override
  String get aboutLiveSource =>
      'المباشر: تتبّع القطارات للشركة الوطنية للسكك الحديدية.';

  @override
  String get aboutDisclaimer =>
      'تطبيق طلابي غير رسمي. المواقع على الخريطة تقديرية.';

  @override
  String get adLabel => 'إعلان';

  @override
  String get homeFar => 'لا توجد محطة ضواحٍ على بعد أقل من 50 كم منك.';
}
