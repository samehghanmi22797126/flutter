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

  @override
  String get authWelcome => 'Welcome';

  @override
  String get authWelcomeSubtitle => 'Sign in to follow your trains.';

  @override
  String get authSignInTitle => 'Sign in';

  @override
  String get authRegisterTitle => 'Create an account';

  @override
  String get authRegisterSubtitle => 'A few details to get started.';

  @override
  String get authForgotTitle => 'Forgot password';

  @override
  String get authForgotHelp =>
      'Enter your email address. We\'ll send you a link to choose a new password.';

  @override
  String authResetSent(String email) {
    return 'If an account exists for $email, a link has been sent to it. Check your spam folder too.';
  }

  @override
  String get fieldName => 'Name';

  @override
  String get fieldEmail => 'Email address';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldConfirmPassword => 'Confirm password';

  @override
  String get passwordHint =>
      'At least 8 characters, with a letter and a number';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get actionSignIn => 'Sign in';

  @override
  String get actionRegister => 'Create account';

  @override
  String get actionGoogle => 'Continue with Google';

  @override
  String get actionForgotPassword => 'Forgot password?';

  @override
  String get actionSendResetLink => 'Send the link';

  @override
  String get actionBackToSignIn => 'Back to sign in';

  @override
  String get actionSignOut => 'Sign out';

  @override
  String get noAccountYet => 'No account yet?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get orSeparator => 'or';

  @override
  String get errNameRequired => 'Enter your name.';

  @override
  String get errNameTooShort => 'The name must be at least 2 characters.';

  @override
  String get errEmailRequired => 'Enter your email address.';

  @override
  String get errEmailInvalid =>
      'This email address isn\'t valid. Example: name@example.com';

  @override
  String get errPasswordRequired => 'Enter your password.';

  @override
  String get errPasswordTooShort =>
      'The password must be at least 8 characters.';

  @override
  String get errPasswordWeak =>
      'The password must contain at least one letter and one number.';

  @override
  String get errPasswordMismatch => 'The two passwords don\'t match.';

  @override
  String get authErrInvalidEmail => 'This email address isn\'t valid.';

  @override
  String get authErrWrongCredentials => 'Wrong email or password.';

  @override
  String get authErrEmailInUse =>
      'An account already exists with this email address. Sign in instead.';

  @override
  String get authErrWeakPassword =>
      'This password is too weak. Choose a longer one.';

  @override
  String get authErrUserDisabled => 'This account has been disabled.';

  @override
  String get authErrTooManyRequests =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String get authErrNetwork =>
      'No internet connection. Check your network and try again.';

  @override
  String get authErrUnknown => 'Something went wrong. Try again.';

  @override
  String get profileNoName => 'Traveller';

  @override
  String get loading => 'Loading…';
}
