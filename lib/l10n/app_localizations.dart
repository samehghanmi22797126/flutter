import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('fr'),
    Locale('ar'),
    Locale('en'),
  ];

  /// Name of the app
  ///
  /// In fr, this message translates to:
  /// **'Prochain Train'**
  String get appTitle;

  /// Bottom navigation: home tab
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// Bottom navigation: stations tab
  ///
  /// In fr, this message translates to:
  /// **'Gares'**
  String get navStations;

  /// Bottom navigation: map tab
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get navMap;

  /// Bottom navigation: profile tab
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// Drawer item and title of the settings screen
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get menuSettings;

  /// Drawer item and title of the about screen
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get menuAbout;

  /// Tooltip of the theme button when the light theme is shown
  ///
  /// In fr, this message translates to:
  /// **'Passer au thème sombre'**
  String get switchToDarkTheme;

  /// Tooltip of the theme button when the dark theme is shown
  ///
  /// In fr, this message translates to:
  /// **'Passer au thème clair'**
  String get switchToLightTheme;

  /// Settings section title
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get settingsTheme;

  /// Theme option: follow the device
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get themeSystem;

  /// Theme option: light
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// Theme option: dark
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;

  /// Settings section title
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguage;

  /// Language option: follow the device language
  ///
  /// In fr, this message translates to:
  /// **'Langue de l\'appareil'**
  String get languageSystem;

  /// Shown on screens that are not built yet
  ///
  /// In fr, this message translates to:
  /// **'Cet écran arrive bientôt.'**
  String get comingSoon;

  /// Short description on the about screen
  ///
  /// In fr, this message translates to:
  /// **'Les prochains trains de banlieue SNCFT autour de Tunis et au Sahel.'**
  String get aboutDescription;

  /// Credit for the timetable data
  ///
  /// In fr, this message translates to:
  /// **'Horaires : SNCFT, horaires d\'hiver 2026–2027.'**
  String get aboutTimetableSource;

  /// Credit for the map data
  ///
  /// In fr, this message translates to:
  /// **'Carte et voies : © contributeurs OpenStreetMap (ODbL).'**
  String get aboutMapSource;

  /// Login screen heading
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get authWelcome;

  /// Login screen subheading
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour suivre vos trains.'**
  String get authWelcomeSubtitle;

  /// Title of the login screen
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get authSignInTitle;

  /// Title of the sign-up screen
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get authRegisterTitle;

  /// Sign-up screen subheading
  ///
  /// In fr, this message translates to:
  /// **'Quelques informations pour commencer.'**
  String get authRegisterSubtitle;

  /// Title of the forgot-password screen
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get authForgotTitle;

  /// Explanation on the forgot-password screen
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre adresse e-mail. Nous vous enverrons un lien pour choisir un nouveau mot de passe.'**
  String get authForgotHelp;

  /// Shown after a reset email is requested
  ///
  /// In fr, this message translates to:
  /// **'Si un compte existe pour {email}, un lien vient d\'y être envoyé. Pensez à vérifier les spams.'**
  String authResetSent(String email);

  /// Form field label
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get fieldName;

  /// Form field label
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get fieldEmail;

  /// Form field label
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get fieldPassword;

  /// Form field label
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get fieldConfirmPassword;

  /// Helper text under the new password field
  ///
  /// In fr, this message translates to:
  /// **'Au moins 8 caractères, avec une lettre et un chiffre'**
  String get passwordHint;

  /// Tooltip of the eye button
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get showPassword;

  /// Tooltip of the eye button
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get hidePassword;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get actionSignIn;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get actionRegister;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get actionGoogle;

  /// Link on the login screen
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get actionForgotPassword;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get actionSendResetLink;

  /// Button after the reset email is sent
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get actionBackToSignIn;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get actionSignOut;

  /// Before the sign-up link
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get noAccountYet;

  /// Before the sign-in link
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ?'**
  String get alreadyHaveAccount;

  /// Between the email form and the Google button
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get orSeparator;

  /// Validation
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre nom.'**
  String get errNameRequired;

  /// Validation
  ///
  /// In fr, this message translates to:
  /// **'Le nom doit contenir au moins 2 caractères.'**
  String get errNameTooShort;

  /// Validation
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre adresse e-mail.'**
  String get errEmailRequired;

  /// Validation
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse e-mail n\'est pas valide. Exemple : nom@exemple.com'**
  String get errEmailInvalid;

  /// Validation
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre mot de passe.'**
  String get errPasswordRequired;

  /// Validation
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins 8 caractères.'**
  String get errPasswordTooShort;

  /// Validation
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins une lettre et un chiffre.'**
  String get errPasswordWeak;

  /// Validation
  ///
  /// In fr, this message translates to:
  /// **'Les deux mots de passe ne correspondent pas.'**
  String get errPasswordMismatch;

  /// Firebase error
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse e-mail n\'est pas valide.'**
  String get authErrInvalidEmail;

  /// Firebase error
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou mot de passe incorrect.'**
  String get authErrWrongCredentials;

  /// Firebase error
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà avec cette adresse e-mail. Connectez-vous plutôt.'**
  String get authErrEmailInUse;

  /// Firebase error
  ///
  /// In fr, this message translates to:
  /// **'Ce mot de passe est trop faible. Choisissez-en un plus long.'**
  String get authErrWeakPassword;

  /// Firebase error
  ///
  /// In fr, this message translates to:
  /// **'Ce compte a été désactivé.'**
  String get authErrUserDisabled;

  /// Firebase error
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessayez dans quelques minutes.'**
  String get authErrTooManyRequests;

  /// Firebase error
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion Internet. Vérifiez votre réseau et réessayez.'**
  String get authErrNetwork;

  /// Firebase error
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessayez.'**
  String get authErrUnknown;

  /// Shown when the account has no name
  ///
  /// In fr, this message translates to:
  /// **'Voyageur'**
  String get profileNoName;

  /// Accessibility label of the splash screen
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get loading;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
