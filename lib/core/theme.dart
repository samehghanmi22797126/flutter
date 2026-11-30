import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'preferences.dart';

const _seedColor = Color(0xFF00696B);

ThemeData buildTheme(Brightness brightness) {
  final colors = ColorScheme.fromSeed(
    seedColor: _seedColor,
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: colors,
    // The default selected color is too close to the others in the dark theme.
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      selectedItemColor: colors.primary,
      unselectedItemColor: colors.onSurfaceVariant,
    ),
  );
}

/// The theme the user picked: light, dark, or the device's (the default).
/// Saved on the device, so it is the same when the app is opened again.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final saved = ref
        .watch(preferencesProvider)
        .getString(PreferenceKeys.themeMode);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await ref
        .read(preferencesProvider)
        .setString(PreferenceKeys.themeMode, mode.name);
  }

  /// Switches between light and dark, starting from what is on screen now
  /// (which, in [ThemeMode.system], is the device's theme).
  Future<void> toggle(Brightness shown) {
    return set(shown == Brightness.dark ? ThemeMode.light : ThemeMode.dark);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
