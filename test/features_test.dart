import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:prochain_train/core/location.dart';
import 'package:prochain_train/data/user_data.dart';
import 'package:prochain_train/features/home/home_screen.dart';
import 'package:prochain_train/features/stations/station_detail_screen.dart';
import 'package:prochain_train/features/trains/train_detail_screen.dart';

import 'helpers/app_harness.dart';
import 'helpers/fake_auth.dart';
import 'helpers/fakes.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openDrawerItem(WidgetTester tester, String label) async {
  await tester.tap(find.byIcon(Icons.menu));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

final liveFixture = File('test/fixtures/live_feed.json').readAsStringSync();

void main() {
  group('home', () {
    testWidgets('shows the nearest station and its next trains', (
      tester,
    ) async {
      usePhoneScreen(tester);
      usePhoneScreen(tester);
      setDeviceLocale(tester, const Locale('en'));
      await pumpApp(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Nearest station'), findsOneWidget);
      expect(find.text('Rades'), findsOneWidget);
      expect(find.text('To Erriadh'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('To Tunis Ville'), 200);
      expect(find.text('To Tunis Ville'), findsOneWidget);
      // Tuesday 1 December: a weekday.
      expect(find.text('Weekday timetable'), findsOneWidget);
      expect(find.textContaining('in '), findsWidgets);
    });

    testWidgets(
      'explains a refused location and lets the user pick a station',
      (tester) async {
        usePhoneScreen(tester);
        usePhoneScreen(tester);
        setDeviceLocale(tester, const Locale('en'));
        await pumpApp(
          tester,
          location: const LocationResult.failed(LocationProblem.denied),
        );
        expect(
          find.text("The app doesn't have access to your location."),
          findsOneWidget,
        );

        // The picker returns the chosen station to the home screen.
        await tester.tap(find.text('Choose a station'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(SearchBar), 'monast');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Monastir').first);
        await tester.pumpAndSettle();
        expect(find.text('Chosen station'), findsOneWidget);
        expect(find.text('Monastir'), findsWidgets);
      },
    );

    testWidgets('far from every line, asks for a station', (tester) async {
      usePhoneScreen(tester);
      setDeviceLocale(tester, const Locale('en'));
      await pumpApp(tester, location: const LocationResult.found(48.85, 2.35));
      expect(
        find.text('No suburban station within 50 km of you.'),
        findsOneWidget,
      );
      expect(find.text('Choose a station'), findsOneWidget);
    });

    testWidgets('is in Arabic, right to left, with Arabic station names', (
      tester,
    ) async {
      usePhoneScreen(tester);
      usePhoneScreen(tester);
      setDeviceLocale(tester, const Locale('ar'));
      await pumpApp(tester);
      expect(find.text('رادس'), findsOneWidget);
      expect(find.text('باتجاه الرياض'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text('رادس'))),
        TextDirection.rtl,
      );
    });
  });

  testWidgets('station search says when nothing matches', (tester) async {
    usePhoneScreen(tester);
    setDeviceLocale(tester, const Locale('fr'));
    await pumpApp(tester);
    await tester.tap(find.text('Gares'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(SearchBar), 'xyz');
    await tester.pumpAndSettle();
    expect(find.text('Aucune gare ne correspond à « xyz ».'), findsOneWidget);
  });

  testWidgets('a station shows one tab per direction, and can be a favourite', (
    tester,
  ) async {
    final userData = FakeUserData();
    usePhoneScreen(tester);
    setDeviceLocale(tester, const Locale('en'));
    await pumpApp(tester, userData: userData);
    await tester.tap(find.text('Stations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rades').first);
    await tester.pumpAndSettle();
    expect(find.byType(StationDetailScreen), findsOneWidget);
    expect(find.byType(Tab), findsNWidgets(2));
    await tester.tap(find.byTooltip('Add to favourites'));
    await tester.pumpAndSettle();
    expect(userData.profiles[testUser.uid]?.favoriteStations, ['rades']);
  });

  group('train', () {
    Future<void> openFirstTrain(WidgetTester tester) async {
      await tester.tap(find.text('To Erriadh'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byIcon(Icons.chevron_right).first);
    }

    testWidgets('shows its stops, and following it sends the confirmation', (
      tester,
    ) async {
      final userData = FakeUserData();
      final notifications = FakeNotificationService();
      usePhoneScreen(tester);
      usePhoneScreen(tester);
      setDeviceLocale(tester, const Locale('en'));
      await pumpApp(tester, userData: userData, notifications: notifications);
      await openFirstTrain(tester);
      expect(find.byType(TrainDetailScreen), findsOneWidget);
      expect(find.text('To Erriadh'), findsOneWidget);

      await tester.tap(find.text('Follow this train'));
      await tester.pumpAndSettle();
      // The sheet offers the station the user came from.
      expect(
        find.text('Remind me 10 minutes before it leaves:'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Follow this train'));
      await tester.pumpAndSettle();

      expect(userData.followList, hasLength(1));
      final follow = userData.followList.single;
      expect(follow.station, 'Rades');
      // It leaves in 5 minutes: the reminder is due at once, not 10 minutes
      // before.
      expect(follow.departure.isAfter(defaultNow), isTrue);
      expect(follow.notifyAt, defaultNow);
      expect(notifications.confirmed, [follow.id]);
      expect(find.textContaining("You're following train"), findsOneWidget);
    });

    testWidgets('says so when the confirmation push could not be sent', (
      tester,
    ) async {
      final notifications = FakeNotificationService()..fail = true;
      usePhoneScreen(tester);
      usePhoneScreen(tester);
      setDeviceLocale(tester, const Locale('en'));
      await pumpApp(tester, notifications: notifications);
      await openFirstTrain(tester);
      await tester.tap(find.text('Follow this train'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Follow this train'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining("confirmation notification couldn't"),
        findsOneWidget,
      );
    });
  });

  group('my trains', () {
    testWidgets('empty state, then a followed train that can be removed', (
      tester,
    ) async {
      final userData = FakeUserData();
      usePhoneScreen(tester);
      usePhoneScreen(tester);
      setDeviceLocale(tester, const Locale('en'));
      await pumpApp(tester, userData: userData);
      await tester.tap(find.text('My trains'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text("You're not following any train."), findsOneWidget);

      await userData.addFollow(
        testUser.uid,
        Follow(
          id: '',
          line: 'erriadh',
          trainId: 'erriadh-0-121',
          number: 121,
          station: 'Rades',
          stationId: 'rades',
          departure: DateTime.utc(2026, 12, 1, 7, 10),
          notifyAt: DateTime.utc(2026, 12, 1, 7),
          notified: false,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Train 121'), findsOneWidget);
      expect(find.textContaining('Leaves Rades at 08:10'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(userData.followList, isEmpty);
      expect(find.text('Train removed from your list.'), findsOneWidget);
    });
  });

  group('live trains (REST)', () {
    testWidgets('shows an error with a retry, then the list', (tester) async {
      var online = false;
      final client = fakeHttp((request) async {
        if (!online || !request.url.path.endsWith('proxy.php')) {
          return http.Response('down', 503);
        }
        return http.Response.bytes(
          liveFixture.codeUnits,
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      usePhoneScreen(tester);
      usePhoneScreen(tester);
      setDeviceLocale(tester, const Locale('en'));
      await pumpApp(tester, client: client);
      await openDrawerItem(tester, 'Live trains');
      expect(
        find.text("SNCFT's website isn't answering right now."),
        findsOneWidget,
      );

      online = true;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('TUNIS - ERRIADH'), findsWidgets);
      await tester.tap(find.text('Main lines'));
      await tester.pumpAndSettle();
      expect(find.text('TUNIS - GHARDIMAOU'), findsWidgets);
    });
  });

  group('report form', () {
    testWidgets('validates, then sends', (tester) async {
      final userData = FakeUserData();
      usePhoneScreen(tester);
      usePhoneScreen(tester);
      setDeviceLocale(tester, const Locale('en'));
      await pumpApp(tester, userData: userData);
      await openDrawerItem(tester, 'Report a problem');

      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(find.text('Choose a kind of problem.'), findsOneWidget);
      expect(
        find.text('Describe the problem in at least 10 characters.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Train number (optional)'),
        '16a',
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('digits only'), findsOneWidget);

      await tester.tap(find.text('Kind of problem'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delay').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Train number (optional)'),
        '161',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'),
        'Twenty minutes late at Rades this morning.',
      );
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(userData.reports, [
        'delay:161:Twenty minutes late at Rades this morning.',
      ]);
      expect(
        find.text('Thank you! Your report has been sent.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('the profile name can be edited', (tester) async {
    final userData = FakeUserData();
    usePhoneScreen(tester);
    setDeviceLocale(tester, const Locale('en'));
    await pumpApp(tester, userData: userData);
    await openDrawerItem(tester, 'My profile');
    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'A');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('The name must be at least 2 characters.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField), 'Amel B.');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(userData.profiles[testUser.uid]?.name, 'Amel B.');
    expect(find.text('Profile saved.'), findsOneWidget);
  });

  testWidgets('the holiday calendar lists the coming holidays', (tester) async {
    usePhoneScreen(tester);
    setDeviceLocale(tester, const Locale('fr'));
    await pumpApp(tester);
    await openDrawerItem(tester, 'Jours fériés');
    // Offline in tests: the fixed-date holidays only, said so.
    expect(
      find.textContaining('seuls les jours fériés à date fixe'),
      findsOneWidget,
    );
    expect(find.text('Fête de la Révolution et de la Jeunesse'), findsWidgets);
  });
}
