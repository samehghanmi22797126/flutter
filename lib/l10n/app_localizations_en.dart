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

  @override
  String get navMyTrains => 'My trains';

  @override
  String get menuProfile => 'My profile';

  @override
  String get menuLive => 'Live trains';

  @override
  String get menuHolidays => 'Public holidays';

  @override
  String get menuReport => 'Report a problem';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get homeNearest => 'Nearest station';

  @override
  String get homeChosen => 'Chosen station';

  @override
  String homeDistance(String distance, int minutes) {
    return '$distance away · $minutes min walk';
  }

  @override
  String get homeChangeStation => 'Change station';

  @override
  String get homeUseNearest => 'Nearest';

  @override
  String get homeLocating => 'Finding your location…';

  @override
  String get homePickStation => 'Choose a station';

  @override
  String get locationServiceOff => 'Location is turned off on your phone.';

  @override
  String get locationDenied => 'The app doesn\'t have access to your location.';

  @override
  String get locationUnavailable => 'Your location can\'t be found right now.';

  @override
  String get locationExplain =>
      'Choose a station, or allow location to see the nearest one.';

  @override
  String get locationOpenSettings => 'Open settings';

  @override
  String towards(String station) {
    return 'To $station';
  }

  @override
  String get departingNow => 'Now';

  @override
  String inMinutes(int minutes) {
    return 'in $minutes min';
  }

  @override
  String inHoursMinutes(int hours, int minutes) {
    return 'in $hours h $minutes';
  }

  @override
  String trainNumber(int number) {
    return 'Train $number';
  }

  @override
  String get thenAt => 'Then';

  @override
  String get noMoreTrainsToday => 'No more trains today.';

  @override
  String firstTomorrow(String time) {
    return 'First train tomorrow at $time';
  }

  @override
  String get serviceWeekday => 'Weekday timetable';

  @override
  String get serviceSaturday => 'Saturday timetable';

  @override
  String get serviceSunday => 'Sunday timetable';

  @override
  String serviceHoliday(String holiday) {
    return '$holiday: Sunday timetable';
  }

  @override
  String liveDelay(int minutes) {
    return '+$minutes min';
  }

  @override
  String get liveOnTime => 'On time';

  @override
  String get liveCancelled => 'Cancelled';

  @override
  String liveDelayAt(int minutes, String station) {
    return '$minutes min late at $station';
  }

  @override
  String liveOnTimeAt(String station) {
    return 'On time at $station';
  }

  @override
  String liveLastSeen(String time) {
    return 'Last reported passing around $time';
  }

  @override
  String get liveNotTracked => 'No live tracking on this line: timetable only.';

  @override
  String get liveNoReport => 'No live information for this train.';

  @override
  String get stationsSearchHint => 'Search for a station';

  @override
  String stationsNoResult(String query) {
    return 'No station matches “$query”.';
  }

  @override
  String get stationsFavorites => 'Favourites';

  @override
  String get stationsAll => 'All stations';

  @override
  String get addFavorite => 'Add to favourites';

  @override
  String get removeFavorite => 'Remove from favourites';

  @override
  String get regionTunis => 'Tunis suburbs';

  @override
  String get regionSahel => 'Sahel';

  @override
  String get stationNoDepartures =>
      'No train leaves from here in this direction today.';

  @override
  String get departed => 'Left';

  @override
  String get seeOnMap => 'See on the map';

  @override
  String get chooseThisStation => 'Show on home';

  @override
  String get trainRunning => 'Running';

  @override
  String get trainNotStarted => 'Not left yet';

  @override
  String get trainArrived => 'Arrived';

  @override
  String get trainSchedule => 'Journey times';

  @override
  String get trainDeparture => 'Departure';

  @override
  String get trainArrival => 'Arrival';

  @override
  String get trainNotToday => 'Not running today';

  @override
  String get daysEveryDay => 'Every day';

  @override
  String get daysExceptSundays => 'Except Sundays and holidays';

  @override
  String get daysSundaysOnly => 'Sundays and holidays only';

  @override
  String get daysWeekdaysOnly => 'Monday to Friday, except holidays';

  @override
  String get daysExceptSaturdays => 'Except Saturdays';

  @override
  String get followTrain => 'Follow this train';

  @override
  String get followPickStation => 'Remind me 10 minutes before it leaves:';

  @override
  String followDone(int number) {
    return 'You\'re following train $number.';
  }

  @override
  String get followPushFailed =>
      'Train followed, but the confirmation notification couldn\'t be sent.';

  @override
  String get followFailed =>
      'Couldn\'t follow this train. Check your connection.';

  @override
  String get followNoStop => 'This train has no departures left today.';

  @override
  String get estimatedPosition => 'Position estimated from the timetable';

  @override
  String speedKmh(int speed) {
    return '$speed km/h';
  }

  @override
  String mapTrainsRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trains running',
      one: '1 train running',
      zero: 'No trains running',
    );
    return '$_temp0';
  }

  @override
  String get mapLocateMe => 'My location';

  @override
  String get myTrainsFollowed => 'Followed';

  @override
  String get myTrainsNotifications => 'Notifications';

  @override
  String get noFollows => 'You\'re not following any train.';

  @override
  String get noFollowsHint =>
      'Open a train and tap “Follow this train” to be reminded before it leaves.';

  @override
  String followReminder(String station, String time) {
    return 'Leaves $station at $time';
  }

  @override
  String get followReminderSent => 'Reminder sent';

  @override
  String get followRemoved => 'Train removed from your list.';

  @override
  String get noNotifications => 'No notifications yet.';

  @override
  String get dataError => 'Couldn\'t load your data. Check your connection.';

  @override
  String get liveSuburban => 'Suburban';

  @override
  String get liveMainLines => 'Main lines';

  @override
  String get liveUnreachable => 'SNCFT\'s website isn\'t answering right now.';

  @override
  String get liveInvalid => 'SNCFT sent back data that can\'t be read.';

  @override
  String get liveEmpty => 'No trains running right now.';

  @override
  String get liveStatusPlanned => 'Scheduled';

  @override
  String get liveStatusRunning => 'On its way';

  @override
  String get liveStatusDone => 'Arrived';

  @override
  String liveArrival(String time) {
    return 'Arrives $time';
  }

  @override
  String get liveSource => 'Source: SNCFT live train tracking';

  @override
  String get holidaysExplain =>
      'On public holidays, trains run the Sunday timetable. This calendar updates itself, including religious holidays once their date is confirmed.';

  @override
  String holidaysUpdated(String date) {
    return 'Updated on $date';
  }

  @override
  String get holidaysFixedOnly =>
      'Calendar not downloaded yet: only fixed-date holidays are known.';

  @override
  String get holidaysTentative => 'Date not confirmed';

  @override
  String get holidaysToday => 'Today';

  @override
  String get holidaysRefreshFailed =>
      'Couldn\'t update the calendar. Check your connection.';

  @override
  String get holidaysRefreshed => 'Calendar updated.';

  @override
  String get reportIntro =>
      'A delay, a cancelled train, a problem at a station or in the app? Tell us what happened.';

  @override
  String get myReports => 'My reports';

  @override
  String get reportsEmpty => 'You haven\'t sent any reports yet.';

  @override
  String get reportsLoadFailed =>
      'Couldn\'t load your reports. Check your connection.';

  @override
  String get reportKind => 'Kind of problem';

  @override
  String get reportKindDelay => 'Delay';

  @override
  String get reportKindCancellation => 'Cancelled train';

  @override
  String get reportKindStation => 'Problem at a station';

  @override
  String get reportKindApp => 'Problem in the app';

  @override
  String get reportKindOther => 'Other';

  @override
  String get reportTrain => 'Train number (optional)';

  @override
  String get reportMessage => 'Description';

  @override
  String get reportMessageHint => 'What happened? Where and when?';

  @override
  String get errKindRequired => 'Choose a kind of problem.';

  @override
  String get errTrainNumber =>
      'A train number is digits only, for example 161.';

  @override
  String get errMessageShort =>
      'Describe the problem in at least 10 characters.';

  @override
  String get errMessageLong => '1000 characters at most.';

  @override
  String get reportSend => 'Send';

  @override
  String get reportSent => 'Thank you! Your report has been sent.';

  @override
  String get reportFailed =>
      'Sending failed. Check your connection and try again.';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get profileSaveFailed => 'Couldn\'t save. Check your connection.';

  @override
  String profileFavoritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favourite stations',
      one: '1 favourite station',
      zero: 'No favourite stations',
    );
    return '$_temp0';
  }

  @override
  String profileFollowsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trains followed',
      one: '1 train followed',
      zero: 'No trains followed',
    );
    return '$_temp0';
  }

  @override
  String get notifChannelName => 'Followed trains';

  @override
  String get notifChannelDescription =>
      'Confirmations and reminders before the trains you follow leave.';

  @override
  String aboutTimetableVersion(String version, String source) {
    return 'Timetable: version $version, $source';
  }

  @override
  String get sourceBundled => 'bundled with the app';

  @override
  String get sourceCache => 'copy on the phone';

  @override
  String get sourceFirestore => 'Cloud Firestore';

  @override
  String aboutValidity(String from, String to) {
    return 'Valid from $from to $to';
  }

  @override
  String get aboutHolidaySource =>
      'Public holidays: Google\'s public calendar of Tunisian holidays.';

  @override
  String get aboutLiveSource => 'Live: SNCFT\'s train tracking.';

  @override
  String get aboutDisclaimer =>
      'Student app, not official. Positions on the map are estimates.';

  @override
  String get adLabel => 'Ad';

  @override
  String get homeFar => 'No suburban station within 50 km of you.';
}
