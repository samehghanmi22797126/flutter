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
}
