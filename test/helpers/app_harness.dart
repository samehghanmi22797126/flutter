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

import 'fake_auth.dart';

/// Starts the app with [saved] as what is already stored on the device, and
/// [auth] as the sign-in backend (signed in by default).
Future<SharedPreferencesWithCache> pumpApp(
  WidgetTester tester, {
  Map<String, Object> saved = const {},
  FakeAuthRepository? auth,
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
