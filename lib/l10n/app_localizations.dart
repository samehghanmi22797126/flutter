import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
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

  /// Bottom navigation tab
  ///
  /// In fr, this message translates to:
  /// **'Mes trains'**
  String get navMyTrains;

  /// Drawer item
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get menuProfile;

  /// Drawer item and screen title
  ///
  /// In fr, this message translates to:
  /// **'Trains en direct'**
  String get menuLive;

  /// Drawer item and screen title
  ///
  /// In fr, this message translates to:
  /// **'Jours fériés'**
  String get menuHolidays;

  /// Drawer item and screen title
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get menuReport;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get actionRetry;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get actionCancel;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get actionSave;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get actionDelete;

  /// Home header
  ///
  /// In fr, this message translates to:
  /// **'Gare la plus proche'**
  String get homeNearest;

  /// Home header
  ///
  /// In fr, this message translates to:
  /// **'Gare choisie'**
  String get homeChosen;

  /// Distance to the station
  ///
  /// In fr, this message translates to:
  /// **'à {distance} · {minutes} min à pied'**
  String homeDistance(String distance, int minutes);

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Changer de gare'**
  String get homeChangeStation;

  /// Button: go back to the nearest station
  ///
  /// In fr, this message translates to:
  /// **'La plus proche'**
  String get homeUseNearest;

  /// Shown while locating
  ///
  /// In fr, this message translates to:
  /// **'Recherche de votre position…'**
  String get homeLocating;

  /// Button and title
  ///
  /// In fr, this message translates to:
  /// **'Choisir une gare'**
  String get homePickStation;

  /// Location problem
  ///
  /// In fr, this message translates to:
  /// **'La localisation est désactivée sur votre téléphone.'**
  String get locationServiceOff;

  /// Location problem
  ///
  /// In fr, this message translates to:
  /// **'L\'application n\'a pas accès à votre position.'**
  String get locationDenied;

  /// Location problem
  ///
  /// In fr, this message translates to:
  /// **'Votre position est introuvable pour le moment.'**
  String get locationUnavailable;

  /// Location help
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une gare, ou autorisez la localisation pour voir la plus proche.'**
  String get locationExplain;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages'**
  String get locationOpenSettings;

  /// Direction of travel
  ///
  /// In fr, this message translates to:
  /// **'Vers {station}'**
  String towards(String station);

  /// Countdown when the train leaves now
  ///
  /// In fr, this message translates to:
  /// **'Maintenant'**
  String get departingNow;

  /// Countdown
  ///
  /// In fr, this message translates to:
  /// **'dans {minutes} min'**
  String inMinutes(int minutes);

  /// Countdown
  ///
  /// In fr, this message translates to:
  /// **'dans {hours} h {minutes}'**
  String inHoursMinutes(int hours, int minutes);

  /// Train label
  ///
  /// In fr, this message translates to:
  /// **'Train {number}'**
  String trainNumber(int number);

  /// Before the next departure times
  ///
  /// In fr, this message translates to:
  /// **'Ensuite'**
  String get thenAt;

  /// After the last train
  ///
  /// In fr, this message translates to:
  /// **'Plus de train aujourd\'hui.'**
  String get noMoreTrainsToday;

  /// After the last train
  ///
  /// In fr, this message translates to:
  /// **'Premier train demain à {time}'**
  String firstTomorrow(String time);

  /// Today's service
  ///
  /// In fr, this message translates to:
  /// **'Horaire de semaine'**
  String get serviceWeekday;

  /// Today's service
  ///
  /// In fr, this message translates to:
  /// **'Horaire du samedi'**
  String get serviceSaturday;

  /// Today's service
  ///
  /// In fr, this message translates to:
  /// **'Horaire du dimanche'**
  String get serviceSunday;

  /// Today's service on a holiday
  ///
  /// In fr, this message translates to:
  /// **'{holiday} : horaire du dimanche'**
  String serviceHoliday(String holiday);

  /// Delay badge
  ///
  /// In fr, this message translates to:
  /// **'+{minutes} min'**
  String liveDelay(int minutes);

  /// Live badge
  ///
  /// In fr, this message translates to:
  /// **'À l\'heure'**
  String get liveOnTime;

  /// Live badge
  ///
  /// In fr, this message translates to:
  /// **'Supprimé'**
  String get liveCancelled;

  /// Live status
  ///
  /// In fr, this message translates to:
  /// **'Retard de {minutes} min à {station}'**
  String liveDelayAt(int minutes, String station);

  /// Live status
  ///
  /// In fr, this message translates to:
  /// **'À l\'heure à {station}'**
  String liveOnTimeAt(String station);

  /// Live status
  ///
  /// In fr, this message translates to:
  /// **'Dernier passage signalé vers {time}'**
  String liveLastSeen(String time);

  /// Live status
  ///
  /// In fr, this message translates to:
  /// **'Pas de suivi en direct sur cette ligne : horaires théoriques.'**
  String get liveNotTracked;

  /// Live status
  ///
  /// In fr, this message translates to:
  /// **'Aucune information en direct pour ce train.'**
  String get liveNoReport;

  /// Search field
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une gare'**
  String get stationsSearchHint;

  /// Empty search
  ///
  /// In fr, this message translates to:
  /// **'Aucune gare ne correspond à « {query} ».'**
  String stationsNoResult(String query);

  /// Section
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get stationsFavorites;

  /// Section
  ///
  /// In fr, this message translates to:
  /// **'Toutes les gares'**
  String get stationsAll;

  /// Tooltip
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get addFavorite;

  /// Tooltip
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get removeFavorite;

  /// Region
  ///
  /// In fr, this message translates to:
  /// **'Banlieue de Tunis'**
  String get regionTunis;

  /// Region
  ///
  /// In fr, this message translates to:
  /// **'Sahel'**
  String get regionSahel;

  /// Empty list
  ///
  /// In fr, this message translates to:
  /// **'Aucun train ne part d\'ici dans ce sens aujourd\'hui.'**
  String get stationNoDepartures;

  /// Past departure
  ///
  /// In fr, this message translates to:
  /// **'Parti'**
  String get departed;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Voir sur la carte'**
  String get seeOnMap;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Afficher à l\'accueil'**
  String get chooseThisStation;

  /// Train state
  ///
  /// In fr, this message translates to:
  /// **'En circulation'**
  String get trainRunning;

  /// Train state
  ///
  /// In fr, this message translates to:
  /// **'Pas encore parti'**
  String get trainNotStarted;

  /// Train state
  ///
  /// In fr, this message translates to:
  /// **'Arrivé'**
  String get trainArrived;

  /// No description provided for @trainSchedule.
  ///
  /// In fr, this message translates to:
  /// **'Horaires du trajet'**
  String get trainSchedule;

  /// No description provided for @trainDeparture.
  ///
  /// In fr, this message translates to:
  /// **'Départ'**
  String get trainDeparture;

  /// No description provided for @trainArrival.
  ///
  /// In fr, this message translates to:
  /// **'Arrivée'**
  String get trainArrival;

  /// Train state
  ///
  /// In fr, this message translates to:
  /// **'Ne circule pas aujourd\'hui'**
  String get trainNotToday;

  /// Day code
  ///
  /// In fr, this message translates to:
  /// **'Tous les jours'**
  String get daysEveryDay;

  /// Day code
  ///
  /// In fr, this message translates to:
  /// **'Sauf dimanches et fêtes'**
  String get daysExceptSundays;

  /// Day code
  ///
  /// In fr, this message translates to:
  /// **'Dimanches et fêtes seulement'**
  String get daysSundaysOnly;

  /// Day code
  ///
  /// In fr, this message translates to:
  /// **'Du lundi au vendredi, sauf fêtes'**
  String get daysWeekdaysOnly;

  /// Day code
  ///
  /// In fr, this message translates to:
  /// **'Sauf le samedi'**
  String get daysExceptSaturdays;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Suivre ce train'**
  String get followTrain;

  /// Follow sheet title
  ///
  /// In fr, this message translates to:
  /// **'Me prévenir 10 minutes avant le départ de :'**
  String get followPickStation;

  /// Snackbar
  ///
  /// In fr, this message translates to:
  /// **'Vous suivez le train {number}.'**
  String followDone(int number);

  /// Snackbar
  ///
  /// In fr, this message translates to:
  /// **'Train suivi, mais la notification de confirmation n\'a pas pu être envoyée.'**
  String get followPushFailed;

  /// Snackbar
  ///
  /// In fr, this message translates to:
  /// **'Impossible de suivre ce train. Vérifiez votre connexion.'**
  String get followFailed;

  /// Snackbar
  ///
  /// In fr, this message translates to:
  /// **'Ce train ne part plus d\'aucune gare aujourd\'hui.'**
  String get followNoStop;

  /// Map/train note
  ///
  /// In fr, this message translates to:
  /// **'Position estimée d\'après l\'horaire'**
  String get estimatedPosition;

  /// Speed
  ///
  /// In fr, this message translates to:
  /// **'{speed} km/h'**
  String speedKmh(int speed);

  /// Map summary
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun train en circulation} =1{1 train en circulation} other{{count} trains en circulation}}'**
  String mapTrainsRunning(int count);

  /// Tooltip
  ///
  /// In fr, this message translates to:
  /// **'Ma position'**
  String get mapLocateMe;

  /// Tab
  ///
  /// In fr, this message translates to:
  /// **'Suivis'**
  String get myTrainsFollowed;

  /// Tab
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get myTrainsNotifications;

  /// Empty state
  ///
  /// In fr, this message translates to:
  /// **'Vous ne suivez aucun train.'**
  String get noFollows;

  /// Empty state
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez un train et touchez « Suivre ce train » pour être prévenu avant son départ.'**
  String get noFollowsHint;

  /// Follow list item
  ///
  /// In fr, this message translates to:
  /// **'Départ de {station} à {time}'**
  String followReminder(String station, String time);

  /// Follow list item
  ///
  /// In fr, this message translates to:
  /// **'Rappel envoyé'**
  String get followReminderSent;

  /// Snackbar
  ///
  /// In fr, this message translates to:
  /// **'Train retiré de vos suivis.'**
  String get followRemoved;

  /// Empty state
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification pour l\'instant.'**
  String get noNotifications;

  /// Error state
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger vos données. Vérifiez votre connexion.'**
  String get dataError;

  /// Filter
  ///
  /// In fr, this message translates to:
  /// **'Banlieue'**
  String get liveSuburban;

  /// Filter
  ///
  /// In fr, this message translates to:
  /// **'Grandes lignes'**
  String get liveMainLines;

  /// Error state
  ///
  /// In fr, this message translates to:
  /// **'Le site de la SNCFT ne répond pas pour le moment.'**
  String get liveUnreachable;

  /// Error state
  ///
  /// In fr, this message translates to:
  /// **'La SNCFT a renvoyé des données illisibles.'**
  String get liveInvalid;

  /// Empty state
  ///
  /// In fr, this message translates to:
  /// **'Aucun train en circulation pour le moment.'**
  String get liveEmpty;

  /// Status
  ///
  /// In fr, this message translates to:
  /// **'Prévu'**
  String get liveStatusPlanned;

  /// Status
  ///
  /// In fr, this message translates to:
  /// **'En route'**
  String get liveStatusRunning;

  /// Status
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get liveStatusDone;

  /// Arrival time
  ///
  /// In fr, this message translates to:
  /// **'Arrivée {time}'**
  String liveArrival(String time);

  /// Footer
  ///
  /// In fr, this message translates to:
  /// **'Source : SNCFT, suivi des trains en temps réel'**
  String get liveSource;

  /// Explanation
  ///
  /// In fr, this message translates to:
  /// **'Les jours fériés, les trains suivent l\'horaire du dimanche. Ce calendrier est mis à jour automatiquement, y compris les fêtes religieuses quand leur date est confirmée.'**
  String get holidaysExplain;

  /// Footer
  ///
  /// In fr, this message translates to:
  /// **'Mis à jour le {date}'**
  String holidaysUpdated(String date);

  /// Warning
  ///
  /// In fr, this message translates to:
  /// **'Calendrier pas encore téléchargé : seuls les jours fériés à date fixe sont connus.'**
  String get holidaysFixedOnly;

  /// Badge
  ///
  /// In fr, this message translates to:
  /// **'Date provisoire'**
  String get holidaysTentative;

  /// Badge
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get holidaysToday;

  /// Snackbar
  ///
  /// In fr, this message translates to:
  /// **'Impossible de mettre à jour le calendrier. Vérifiez votre connexion.'**
  String get holidaysRefreshFailed;

  /// Snackbar
  ///
  /// In fr, this message translates to:
  /// **'Calendrier mis à jour.'**
  String get holidaysRefreshed;

  /// Form intro
  ///
  /// In fr, this message translates to:
  /// **'Un retard, un train supprimé, un souci en gare ou dans l\'application ? Dites-nous ce qui s\'est passé.'**
  String get reportIntro;

  /// Title and navigation item
  ///
  /// In fr, this message translates to:
  /// **'Mes signalements'**
  String get myReports;

  /// Empty state
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez encore envoyé aucun signalement.'**
  String get reportsEmpty;

  /// Error state
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger vos signalements. Vérifiez votre connexion.'**
  String get reportsLoadFailed;

  /// Field
  ///
  /// In fr, this message translates to:
  /// **'Type de problème'**
  String get reportKind;

  /// Option
  ///
  /// In fr, this message translates to:
  /// **'Retard'**
  String get reportKindDelay;

  /// Option
  ///
  /// In fr, this message translates to:
  /// **'Train supprimé'**
  String get reportKindCancellation;

  /// Option
  ///
  /// In fr, this message translates to:
  /// **'Problème en gare'**
  String get reportKindStation;

  /// Option
  ///
  /// In fr, this message translates to:
  /// **'Problème dans l\'application'**
  String get reportKindApp;

  /// Option
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get reportKindOther;

  /// Field
  ///
  /// In fr, this message translates to:
  /// **'Numéro du train (facultatif)'**
  String get reportTrain;

  /// Field
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get reportMessage;

  /// Field hint
  ///
  /// In fr, this message translates to:
  /// **'Que s\'est-il passé ? Où et quand ?'**
  String get reportMessageHint;

  /// Validation
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un type de problème.'**
  String get errKindRequired;

  /// Validation
  ///
  /// In fr, this message translates to:
  /// **'Un numéro de train ne contient que des chiffres, par exemple 161.'**
  String get errTrainNumber;

  /// Validation
  ///
  /// In fr, this message translates to:
  /// **'Décrivez le problème en au moins 10 caractères.'**
  String get errMessageShort;

  /// Validation
  ///
  /// In fr, this message translates to:
  /// **'1000 caractères au maximum.'**
  String get errMessageLong;

  /// Button
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get reportSend;

  /// Snackbar
  ///
  /// In fr, this message translates to:
  /// **'Merci ! Votre signalement a bien été envoyé.'**
  String get reportSent;

  /// Snackbar
  ///
  /// In fr, this message translates to:
  /// **'L\'envoi a échoué. Vérifiez votre connexion et réessayez.'**
  String get reportFailed;

  /// Button and title
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get profileEdit;

  /// Snackbar
  ///
  /// In fr, this message translates to:
  /// **'Profil enregistré.'**
  String get profileSaved;

  /// Snackbar
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer. Vérifiez votre connexion.'**
  String get profileSaveFailed;

  /// Profile stat
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune gare favorite} =1{1 gare favorite} other{{count} gares favorites}}'**
  String profileFavoritesCount(int count);

  /// Profile stat
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun train suivi} =1{1 train suivi} other{{count} trains suivis}}'**
  String profileFollowsCount(int count);

  /// Android notification channel
  ///
  /// In fr, this message translates to:
  /// **'Trains suivis'**
  String get notifChannelName;

  /// Android notification channel
  ///
  /// In fr, this message translates to:
  /// **'Confirmations et rappels avant le départ des trains que vous suivez.'**
  String get notifChannelDescription;

  /// About
  ///
  /// In fr, this message translates to:
  /// **'Horaires : version {version}, {source}'**
  String aboutTimetableVersion(String version, String source);

  /// Timetable source
  ///
  /// In fr, this message translates to:
  /// **'intégrée à l\'application'**
  String get sourceBundled;

  /// Timetable source
  ///
  /// In fr, this message translates to:
  /// **'copie sur le téléphone'**
  String get sourceCache;

  /// Timetable source
  ///
  /// In fr, this message translates to:
  /// **'Cloud Firestore'**
  String get sourceFirestore;

  /// About
  ///
  /// In fr, this message translates to:
  /// **'Valables du {from} au {to}'**
  String aboutValidity(String from, String to);

  /// About
  ///
  /// In fr, this message translates to:
  /// **'Jours fériés : calendrier public Google des fêtes tunisiennes.'**
  String get aboutHolidaySource;

  /// About
  ///
  /// In fr, this message translates to:
  /// **'En direct : suivi des trains de la SNCFT.'**
  String get aboutLiveSource;

  /// About
  ///
  /// In fr, this message translates to:
  /// **'Application étudiante, non officielle. Les positions sur la carte sont estimées.'**
  String get aboutDisclaimer;

  /// Above the banner
  ///
  /// In fr, this message translates to:
  /// **'Publicité'**
  String get adLabel;

  /// Home when far from every line
  ///
  /// In fr, this message translates to:
  /// **'Aucune gare de banlieue à moins de 50 km de vous.'**
  String get homeFar;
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
