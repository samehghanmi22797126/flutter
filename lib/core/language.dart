import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'preferences.dart';

/// The languages the user can pick, each named in its own language.
const languageNames = {'fr': 'Français', 'en': 'English', 'ar': 'العربية'};

/// The language the user picked, or `null` to follow the device.
/// Saved on the device, so it is the same when the app is opened again.
class LanguageNotifier extends Notifier<Locale?> {
  @override
  Locale? build() {
    final code = ref
        .watch(preferencesProvider)
        .getString(PreferenceKeys.languageCode);
    final supported = AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == code,
    );
    return supported ? Locale(code!) : null;
  }

  Future<void> set(Locale? locale) async {
    state = locale;
    final preferences = ref.read(preferencesProvider);
    if (locale == null) {
      await preferences.remove(PreferenceKeys.languageCode);
    } else {
      await preferences.setString(
        PreferenceKeys.languageCode,
        locale.languageCode,
      );
    }
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, Locale?>(
  LanguageNotifier.new,
);

/// Picks the device's language when the app has it, and French otherwise.
Locale resolveLocale(List<Locale>? deviceLocales, Iterable<Locale> supported) {
  for (final device in deviceLocales ?? const <Locale>[]) {
    for (final locale in supported) {
      if (locale.languageCode == device.languageCode) return locale;
    }
  }
  return supported.first;
}
