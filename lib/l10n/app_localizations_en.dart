// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Prochain Train';

  @override
  String get navHome => 'Home';

  @override
  String get navStations => 'Stations';

  @override
  String get navMap => 'Map';

  @override
  String get navProfile => 'Profile';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuAbout => 'About';

  @override
  String get switchToDarkTheme => 'Switch to dark theme';

  @override
  String get switchToLightTheme => 'Switch to light theme';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get comingSoon => 'This screen is coming soon.';

  @override
  String get aboutDescription =>
      'The next SNCFT suburban trains around Tunis and in the Sahel.';

  @override
  String get aboutTimetableSource =>
      'Timetables: SNCFT, winter 2026–2027 timetables.';

  @override
  String get aboutMapSource =>
      'Map and tracks: © OpenStreetMap contributors (ODbL).';
}
