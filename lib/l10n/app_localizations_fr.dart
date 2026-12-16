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
  String get aboutDescription =>
      'Les prochains trains de banlieue SNCFT autour de Tunis et au Sahel.';

  @override
  String get aboutTimetableSource =>
      'Horaires : SNCFT, horaires d\'hiver 2026–2027.';

  @override
  String get aboutMapSource =>
      'Carte et voies : © contributeurs OpenStreetMap (ODbL).';

  @override
  String get authWelcome => 'Bienvenue';

  @override
  String get authWelcomeSubtitle => 'Connectez-vous pour suivre vos trains.';

  @override
  String get authSignInTitle => 'Connexion';

  @override
  String get authRegisterTitle => 'Créer un compte';

  @override
  String get authRegisterSubtitle => 'Quelques informations pour commencer.';

  @override
  String get authForgotTitle => 'Mot de passe oublié';

  @override
  String get authForgotHelp =>
      'Entrez votre adresse e-mail. Nous vous enverrons un lien pour choisir un nouveau mot de passe.';

  @override
  String authResetSent(String email) {
    return 'Si un compte existe pour $email, un lien vient d\'y être envoyé. Pensez à vérifier les spams.';
  }

  @override
  String get fieldName => 'Nom';

  @override
  String get fieldEmail => 'Adresse e-mail';

  @override
  String get fieldPassword => 'Mot de passe';

  @override
  String get fieldConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get passwordHint =>
      'Au moins 8 caractères, avec une lettre et un chiffre';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get actionSignIn => 'Se connecter';

  @override
  String get actionRegister => 'Créer un compte';

  @override
  String get actionGoogle => 'Continuer avec Google';

  @override
  String get actionForgotPassword => 'Mot de passe oublié ?';

  @override
  String get actionSendResetLink => 'Envoyer le lien';

  @override
  String get actionBackToSignIn => 'Retour à la connexion';

  @override
  String get actionSignOut => 'Se déconnecter';

  @override
  String get noAccountYet => 'Pas encore de compte ?';

  @override
  String get alreadyHaveAccount => 'Déjà un compte ?';

  @override
  String get orSeparator => 'ou';

  @override
  String get errNameRequired => 'Entrez votre nom.';

  @override
  String get errNameTooShort => 'Le nom doit contenir au moins 2 caractères.';

  @override
  String get errEmailRequired => 'Entrez votre adresse e-mail.';

  @override
  String get errEmailInvalid =>
      'Cette adresse e-mail n\'est pas valide. Exemple : nom@exemple.com';

  @override
  String get errPasswordRequired => 'Entrez votre mot de passe.';

  @override
  String get errPasswordTooShort =>
      'Le mot de passe doit contenir au moins 8 caractères.';

  @override
  String get errPasswordWeak =>
      'Le mot de passe doit contenir au moins une lettre et un chiffre.';

  @override
  String get errPasswordMismatch =>
      'Les deux mots de passe ne correspondent pas.';

  @override
  String get authErrInvalidEmail => 'Cette adresse e-mail n\'est pas valide.';

  @override
  String get authErrWrongCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get authErrEmailInUse =>
      'Un compte existe déjà avec cette adresse e-mail. Connectez-vous plutôt.';

  @override
  String get authErrWeakPassword =>
      'Ce mot de passe est trop faible. Choisissez-en un plus long.';

  @override
  String get authErrUserDisabled => 'Ce compte a été désactivé.';

  @override
  String get authErrTooManyRequests =>
      'Trop de tentatives. Réessayez dans quelques minutes.';

  @override
  String get authErrNetwork =>
      'Pas de connexion Internet. Vérifiez votre réseau et réessayez.';

  @override
  String get authErrUnknown => 'Une erreur est survenue. Réessayez.';

  @override
  String get profileNoName => 'Voyageur';

  @override
  String get loading => 'Chargement…';

  @override
  String get navMyTrains => 'Mes trains';

  @override
  String get menuProfile => 'Mon profil';

  @override
  String get menuLive => 'Trains en direct';

  @override
  String get menuHolidays => 'Jours fériés';

  @override
  String get menuReport => 'Signaler un problème';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get actionSave => 'Enregistrer';

  @override
  String get actionDelete => 'Supprimer';

  @override
  String get homeNearest => 'Gare la plus proche';

  @override
  String get homeChosen => 'Gare choisie';

  @override
  String homeDistance(String distance, int minutes) {
    return 'à $distance · $minutes min à pied';
  }

  @override
  String get homeChangeStation => 'Changer de gare';

  @override
  String get homeUseNearest => 'La plus proche';

  @override
  String get homeLocating => 'Recherche de votre position…';

  @override
  String get homePickStation => 'Choisir une gare';

  @override
  String get locationServiceOff =>
      'La localisation est désactivée sur votre téléphone.';

  @override
  String get locationDenied =>
      'L\'application n\'a pas accès à votre position.';

  @override
  String get locationUnavailable =>
      'Votre position est introuvable pour le moment.';

  @override
  String get locationExplain =>
      'Choisissez une gare, ou autorisez la localisation pour voir la plus proche.';

  @override
  String get locationOpenSettings => 'Ouvrir les réglages';

  @override
  String towards(String station) {
    return 'Vers $station';
  }

  @override
  String get departingNow => 'Maintenant';

  @override
  String inMinutes(int minutes) {
    return 'dans $minutes min';
  }

  @override
  String inHoursMinutes(int hours, int minutes) {
    return 'dans $hours h $minutes';
  }

  @override
  String trainNumber(int number) {
    return 'Train $number';
  }

  @override
  String get thenAt => 'Ensuite';

  @override
  String get noMoreTrainsToday => 'Plus de train aujourd\'hui.';

  @override
  String firstTomorrow(String time) {
    return 'Premier train demain à $time';
  }

  @override
  String get serviceWeekday => 'Horaire de semaine';

  @override
  String get serviceSaturday => 'Horaire du samedi';

  @override
  String get serviceSunday => 'Horaire du dimanche';

  @override
  String serviceHoliday(String holiday) {
    return '$holiday : horaire du dimanche';
  }

  @override
  String liveDelay(int minutes) {
    return '+$minutes min';
  }

  @override
  String get liveOnTime => 'À l\'heure';

  @override
  String get liveCancelled => 'Supprimé';

  @override
  String liveDelayAt(int minutes, String station) {
    return 'Retard de $minutes min à $station';
  }

  @override
  String liveOnTimeAt(String station) {
    return 'À l\'heure à $station';
  }

  @override
  String liveLastSeen(String time) {
    return 'Dernier passage signalé vers $time';
  }

  @override
  String get liveNotTracked =>
      'Pas de suivi en direct sur cette ligne : horaires théoriques.';

  @override
  String get liveNoReport => 'Aucune information en direct pour ce train.';

  @override
  String get stationsSearchHint => 'Rechercher une gare';

  @override
  String stationsNoResult(String query) {
    return 'Aucune gare ne correspond à « $query ».';
  }

  @override
  String get stationsFavorites => 'Favoris';

  @override
  String get stationsAll => 'Toutes les gares';

  @override
  String get addFavorite => 'Ajouter aux favoris';

  @override
  String get removeFavorite => 'Retirer des favoris';

  @override
  String get regionTunis => 'Banlieue de Tunis';

  @override
  String get regionSahel => 'Sahel';

  @override
  String get stationNoDepartures =>
      'Aucun train ne part d\'ici dans ce sens aujourd\'hui.';

  @override
  String get departed => 'Parti';

  @override
  String get seeOnMap => 'Voir sur la carte';

  @override
  String get chooseThisStation => 'Afficher à l\'accueil';

  @override
  String get trainRunning => 'En circulation';

  @override
  String get trainNotStarted => 'Pas encore parti';

  @override
  String get trainArrived => 'Arrivé';

  @override
  String get trainSchedule => 'Horaires du trajet';

  @override
  String get trainDeparture => 'Départ';

  @override
  String get trainArrival => 'Arrivée';

  @override
  String get trainNotToday => 'Ne circule pas aujourd\'hui';

  @override
  String get daysEveryDay => 'Tous les jours';

  @override
  String get daysExceptSundays => 'Sauf dimanches et fêtes';

  @override
  String get daysSundaysOnly => 'Dimanches et fêtes seulement';

  @override
  String get daysWeekdaysOnly => 'Du lundi au vendredi, sauf fêtes';

  @override
  String get daysExceptSaturdays => 'Sauf le samedi';

  @override
  String get followTrain => 'Suivre ce train';

  @override
  String get followPickStation => 'Me prévenir 10 minutes avant le départ de :';

  @override
  String followDone(int number) {
    return 'Vous suivez le train $number.';
  }

  @override
  String get followPushFailed =>
      'Train suivi, mais la notification de confirmation n\'a pas pu être envoyée.';

  @override
  String get followFailed =>
      'Impossible de suivre ce train. Vérifiez votre connexion.';

  @override
  String get followNoStop =>
      'Ce train ne part plus d\'aucune gare aujourd\'hui.';

  @override
  String get estimatedPosition => 'Position estimée d\'après l\'horaire';

  @override
  String speedKmh(int speed) {
    return '$speed km/h';
  }

  @override
  String mapTrainsRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trains en circulation',
      one: '1 train en circulation',
      zero: 'Aucun train en circulation',
    );
    return '$_temp0';
  }

  @override
  String get mapLocateMe => 'Ma position';

  @override
  String get myTrainsFollowed => 'Suivis';

  @override
  String get myTrainsNotifications => 'Notifications';

  @override
  String get noFollows => 'Vous ne suivez aucun train.';

  @override
  String get noFollowsHint =>
      'Ouvrez un train et touchez « Suivre ce train » pour être prévenu avant son départ.';

  @override
  String followReminder(String station, String time) {
    return 'Départ de $station à $time';
  }

  @override
  String get followReminderSent => 'Rappel envoyé';

  @override
  String get followRemoved => 'Train retiré de vos suivis.';

  @override
  String get noNotifications => 'Aucune notification pour l\'instant.';

  @override
  String get dataError =>
      'Impossible de charger vos données. Vérifiez votre connexion.';

  @override
  String get liveSuburban => 'Banlieue';

  @override
  String get liveMainLines => 'Grandes lignes';

  @override
  String get liveUnreachable =>
      'Le site de la SNCFT ne répond pas pour le moment.';

  @override
  String get liveInvalid => 'La SNCFT a renvoyé des données illisibles.';

  @override
  String get liveEmpty => 'Aucun train en circulation pour le moment.';

  @override
  String get liveStatusPlanned => 'Prévu';

  @override
  String get liveStatusRunning => 'En route';

  @override
  String get liveStatusDone => 'Terminé';

  @override
  String liveArrival(String time) {
    return 'Arrivée $time';
  }

  @override
  String get liveSource => 'Source : SNCFT, suivi des trains en temps réel';

  @override
  String get holidaysExplain =>
      'Les jours fériés, les trains suivent l\'horaire du dimanche. Ce calendrier est mis à jour automatiquement, y compris les fêtes religieuses quand leur date est confirmée.';

  @override
  String holidaysUpdated(String date) {
    return 'Mis à jour le $date';
  }

  @override
  String get holidaysFixedOnly =>
      'Calendrier pas encore téléchargé : seuls les jours fériés à date fixe sont connus.';

  @override
  String get holidaysTentative => 'Date provisoire';

  @override
  String get holidaysToday => 'Aujourd\'hui';

  @override
  String get holidaysRefreshFailed =>
      'Impossible de mettre à jour le calendrier. Vérifiez votre connexion.';

  @override
  String get holidaysRefreshed => 'Calendrier mis à jour.';

  @override
  String get reportIntro =>
      'Un retard, un train supprimé, un souci en gare ou dans l\'application ? Dites-nous ce qui s\'est passé.';

  @override
  String get myReports => 'Mes signalements';

  @override
  String get reportsEmpty => 'Vous n\'avez encore envoyé aucun signalement.';

  @override
  String get reportsLoadFailed =>
      'Impossible de charger vos signalements. Vérifiez votre connexion.';

  @override
  String get reportKind => 'Type de problème';

  @override
  String get reportKindDelay => 'Retard';

  @override
  String get reportKindCancellation => 'Train supprimé';

  @override
  String get reportKindStation => 'Problème en gare';

  @override
  String get reportKindApp => 'Problème dans l\'application';

  @override
  String get reportKindOther => 'Autre';

  @override
  String get reportTrain => 'Numéro du train (facultatif)';

  @override
  String get reportMessage => 'Description';

  @override
  String get reportMessageHint => 'Que s\'est-il passé ? Où et quand ?';

  @override
  String get errKindRequired => 'Choisissez un type de problème.';

  @override
  String get errTrainNumber =>
      'Un numéro de train ne contient que des chiffres, par exemple 161.';

  @override
  String get errMessageShort =>
      'Décrivez le problème en au moins 10 caractères.';

  @override
  String get errMessageLong => '1000 caractères au maximum.';

  @override
  String get reportSend => 'Envoyer';

  @override
  String get reportSent => 'Merci ! Votre signalement a bien été envoyé.';

  @override
  String get reportFailed =>
      'L\'envoi a échoué. Vérifiez votre connexion et réessayez.';

  @override
  String get profileEdit => 'Modifier le profil';

  @override
  String get profileSaved => 'Profil enregistré.';

  @override
  String get profileSaveFailed =>
      'Impossible d\'enregistrer. Vérifiez votre connexion.';

  @override
  String profileFavoritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gares favorites',
      one: '1 gare favorite',
      zero: 'Aucune gare favorite',
    );
    return '$_temp0';
  }

  @override
  String profileFollowsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trains suivis',
      one: '1 train suivi',
      zero: 'Aucun train suivi',
    );
    return '$_temp0';
  }

  @override
  String get notifChannelName => 'Trains suivis';

  @override
  String get notifChannelDescription =>
      'Confirmations et rappels avant le départ des trains que vous suivez.';

  @override
  String aboutTimetableVersion(String version, String source) {
    return 'Horaires : version $version, $source';
  }

  @override
  String get sourceBundled => 'intégrée à l\'application';

  @override
  String get sourceCache => 'copie sur le téléphone';

  @override
  String get sourceFirestore => 'Cloud Firestore';

  @override
  String aboutValidity(String from, String to) {
    return 'Valables du $from au $to';
  }

  @override
  String get aboutHolidaySource =>
      'Jours fériés : calendrier public Google des fêtes tunisiennes.';

  @override
  String get aboutLiveSource => 'En direct : suivi des trains de la SNCFT.';

  @override
  String get aboutDisclaimer =>
      'Application étudiante, non officielle. Les positions sur la carte sont estimées.';

  @override
  String get adLabel => 'Publicité';

  @override
  String get homeFar => 'Aucune gare de banlieue à moins de 50 km de vous.';
}
