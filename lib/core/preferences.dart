import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keys of the values the app keeps on the device.
abstract final class PreferenceKeys {
  static const themeMode = 'theme_mode';
  static const languageCode = 'language_code';

  static const all = {themeMode, languageCode};
}

/// Opens the device preferences. Called once in `main`, before the app starts,
/// so the saved theme and language are there for the first frame.
Future<SharedPreferencesWithCache> openPreferences() {
  return SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: PreferenceKeys.all,
    ),
  );
}

/// The device preferences, opened in `main` and passed in with an override.
final preferencesProvider = Provider<SharedPreferencesWithCache>(
  (ref) => throw UnimplementedError(
    'preferencesProvider must be overridden in ProviderScope',
  ),
);
