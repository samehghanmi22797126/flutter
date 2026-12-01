import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prochain_train/app.dart';
import 'package:prochain_train/core/auth.dart';
import 'package:prochain_train/core/preferences.dart';
import 'package:prochain_train/features/shell/tab_scaffold.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prochain_train/core/ads.dart';
import 'package:prochain_train/core/location.dart';
import 'package:prochain_train/core/notifications.dart';
import 'package:prochain_train/core/providers.dart';
import 'package:prochain_train/data/local_cache.dart';
import 'package:prochain_train/data/tunis_time.dart';

import 'fake_auth.dart';
import 'fakes.dart';

/// Rades, a little before 08:00 on a weekday (Tuesday 1 December 2026).
final defaultNow = DateTime.utc(2026, 12, 1, 6, 50);
const radesPosition = LocationResult.found(36.7712, 10.2675);

/// Network calls in tests: the SNCFT feed and the holiday calendar fail
/// unless [respond] answers.
http.Client fakeHttp([Future<http.Response> Function(http.Request)? respond]) =>
    MockClient(respond ?? (_) async => http.Response('offline', 503));

/// Starts the app with [saved] as what is already stored on the device, and
/// [auth] as the sign-in backend (signed in by default).
Future<SharedPreferencesWithCache> pumpApp(
  WidgetTester tester, {
  Map<String, Object> saved = const {},
  FakeAuthRepository? auth,
  FakeUserData? userData,
  FakeNotificationService? notifications,
  LocationResult location = radesPosition,
  DateTime? now,
  http.Client? client,
}) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData({...saved});
  final preferences = await openPreferences();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        preferencesProvider.overrideWithValue(preferences),
        authRepositoryProvider.overrideWithValue(
          auth ?? FakeAuthRepository(signedIn: testUser),
        ),
        localCacheProvider.overrideWithValue(MemoryCache()),
        firestoreProvider.overrideWithValue(null),
        userDataProvider.overrideWithValue(userData ?? FakeUserData()),
        notificationServiceProvider.overrideWithValue(
          notifications ?? FakeNotificationService(),
        ),
        notificationsEnabledProvider.overrideWithValue(false),
        adsEnabledProvider.overrideWithValue(false),
        locationServiceProvider.overrideWithValue(
          FakeLocationService(location),
        ),
        clockProvider.overrideWithValue(() => TunisTime(now ?? defaultNow)),
        httpClientProvider.overrideWithValue(client ?? fakeHttp()),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  return preferences;
}

Brightness shownBrightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(TabScaffold).first)).brightness;

TextDirection shownDirection(WidgetTester tester) =>
    Directionality.of(tester.element(find.byType(TabScaffold).first));

void setDeviceLocale(WidgetTester tester, Locale locale) {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

/// A phone screen: 1080 x 2400 pixels at 420 dpi (411 x 914 dp).
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}
