import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/auth.dart';
import 'core/language.dart';
import 'core/notifications.dart';
import 'core/providers.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';
import 'router/app_router.dart';

/// Whether push notifications are set up at startup. Off in tests.
final notificationsEnabledProvider = Provider<bool>((ref) => !kIsWeb);

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  @override
  void initState() {
    super.initState();
    if (ref.read(notificationsEnabledProvider)) {
      final l10n = lookupAppLocalizations(_language());
      ref
          .read(notificationServiceProvider)
          .init(
            onOpen: _openRoute,
            channelName: l10n.notifChannelName,
            channelDescription: l10n.notifChannelDescription,
          )
          .catchError((Object e) => debugPrint('Notifications: $e'));
    }
  }

  /// Opens a tapped notification's screen: at once if signed in, after
  /// signing in otherwise.
  void _openRoute(String route) {
    if (!route.startsWith('/')) return;
    if (ref.read(authStateProvider).value != null) {
      ref.read(routerProvider).push(route);
    } else {
      ref.read(pendingRouteProvider).route = route;
    }
  }

  Locale _language() =>
      ref.read(languageProvider) ??
      resolveLocale(
        PlatformDispatcher.instance.locales,
        AppLocalizations.supportedLocales,
      );

  /// When someone signs in: makes sure they have a profile document, and
  /// records this device's FCM token and their language.
  Future<void> _onSignedIn(AppUser user) async {
    final data = ref.read(userDataProvider);
    try {
      await data.ensureProfile(
        user.uid,
        name: user.displayName ?? '',
        email: user.email,
      );
      if (!ref.read(notificationsEnabledProvider)) return;
      final token = await ref.read(notificationServiceProvider).token();
      if (token != null) {
        await data.addMessagingToken(user.uid, token, _language().languageCode);
      }
    } on Object catch (e) {
      debugPrint('Profile setup failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateProvider, (previous, next) {
      final user = next.value;
      if (user != null && previous?.value?.uid != user.uid) _onSignedIn(user);
    });
    // Notifications follow the app's language.
    ref.listen(languageProvider, (_, _) {
      final user = ref.read(authStateProvider).value;
      if (user != null) _onSignedIn(user);
    });

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      // `null` follows the device language; `resolveLocale` falls back to French.
      locale: ref.watch(languageProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveLocale,
      // Material's own localizations come from material_ui, not flutter_localizations.
      // They also set the text direction, so Arabic is laid out right to left.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
