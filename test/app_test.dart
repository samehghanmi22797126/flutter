import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prochain_train/app.dart';
import 'package:prochain_train/core/preferences.dart';
import 'package:prochain_train/features/shell/tab_scaffold.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Starts the app with [saved] as what is already stored on the device.
Future<SharedPreferencesWithCache> pumpApp(
  WidgetTester tester, {
  Map<String, Object> saved = const {},
}) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData({...saved});
  final preferences = await openPreferences();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [preferencesProvider.overrideWithValue(preferences)],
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

void main() {
  group('language', () {
    testWidgets('follows the device language when the app has it', (
      tester,
    ) async {
      setDeviceLocale(tester, const Locale('en', 'US'));
      await pumpApp(tester);
      expect(find.text('Home'), findsWidgets);
      expect(shownDirection(tester), TextDirection.ltr);
    });

    testWidgets('falls back to French for other device languages', (
      tester,
    ) async {
      setDeviceLocale(tester, const Locale('de'));
      await pumpApp(tester);
      expect(find.text('Accueil'), findsWidgets);
    });

    testWidgets('restores a saved Arabic choice, laid out right to left', (
      tester,
    ) async {
      setDeviceLocale(tester, const Locale('en'));
      await pumpApp(tester, saved: {PreferenceKeys.languageCode: 'ar'});
      expect(find.text('الرئيسية'), findsWidgets);
      expect(shownDirection(tester), TextDirection.rtl);
    });

    testWidgets('can be changed in the settings, and is saved', (tester) async {
      setDeviceLocale(tester, const Locale('fr'));
      final preferences = await pumpApp(tester);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paramètres'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();

      expect(preferences.getString(PreferenceKeys.languageCode), 'ar');
      expect(find.text('الإعدادات'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text('الإعدادات'))),
        TextDirection.rtl,
      );

      await tester.tap(find.text('لغة الجهاز'));
      await tester.pumpAndSettle();
      expect(preferences.getString(PreferenceKeys.languageCode), isNull);
      expect(find.text('Paramètres'), findsOneWidget);
    });
  });

  group('theme', () {
    testWidgets('follows the device by default', (tester) async {
      await pumpApp(tester);
      expect(shownBrightness(tester), Brightness.light);
    });

    testWidgets('the app bar button switches it, and the choice is saved', (
      tester,
    ) async {
      setDeviceLocale(tester, const Locale('en'));
      final preferences = await pumpApp(tester);

      await tester.tap(find.byTooltip('Switch to dark theme'));
      await tester.pumpAndSettle();
      expect(shownBrightness(tester), Brightness.dark);
      expect(preferences.getString(PreferenceKeys.themeMode), 'dark');

      await tester.tap(find.byTooltip('Switch to light theme'));
      await tester.pumpAndSettle();
      expect(shownBrightness(tester), Brightness.light);
      expect(preferences.getString(PreferenceKeys.themeMode), 'light');
    });

    testWidgets('restores the saved choice when the app opens', (tester) async {
      await pumpApp(tester, saved: {PreferenceKeys.themeMode: 'dark'});
      expect(shownBrightness(tester), Brightness.dark);
    });
  });

  testWidgets('the bottom navigation bar switches between the tabs', (
    tester,
  ) async {
    setDeviceLocale(tester, const Locale('en'));
    await pumpApp(tester);

    for (final tab in ['Stations', 'Map', 'Profile', 'Home']) {
      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(tab)),
        findsOneWidget,
      );
    }
  });

  for (final code in ['fr', 'en', 'ar']) {
    testWidgets('fits a small phone screen in "$code"', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpApp(tester, saved: {PreferenceKeys.languageCode: code});

      // Any overflow in these screens makes the test fail. 320 dp is the
      // narrowest Android phone width.
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(SegmentedButton<ThemeMode>), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.info_outline));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.train), findsOneWidget);
    });
  }
}
