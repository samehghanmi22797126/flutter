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
}
