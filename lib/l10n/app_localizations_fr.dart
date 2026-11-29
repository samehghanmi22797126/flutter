// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Prochain Train';

  @override
  String get navHome => 'Accueil';

  @override
  String get navStations => 'Gares';

  @override
  String get navMap => 'Carte';

  @override
  String get navProfile => 'Profil';

  @override
  String get menuSettings => 'Paramètres';

  @override
  String get menuAbout => 'À propos';

  @override
  String get switchToDarkTheme => 'Passer au thème sombre';

  @override
  String get switchToLightTheme => 'Passer au thème clair';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get languageSystem => 'Langue de l\'appareil';

  @override
  String get comingSoon => 'Cet écran arrive bientôt.';

  @override
  String get aboutDescription =>
      'Les prochains trains de banlieue SNCFT autour de Tunis et au Sahel.';

  @override
  String get aboutTimetableSource =>
      'Horaires : SNCFT, horaires d\'hiver 2026–2027.';

  @override
  String get aboutMapSource =>
      'Carte et voies : © contributeurs OpenStreetMap (ODbL).';
}
