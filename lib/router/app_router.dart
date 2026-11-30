import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth.dart';
import '../features/about/about_screen.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/home/home_screen.dart';
import '../features/map/map_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/main_shell.dart';
import '../features/stations/stations_screen.dart';

/// Route names, used with `context.goNamed` / `context.pushNamed`.
abstract final class Routes {
  static const splash = 'splash';
  static const login = 'login';
  static const register = 'register';
  static const forgotPassword = 'forgot-password';
  static const home = 'home';
  static const stations = 'stations';
  static const map = 'map';
  static const profile = 'profile';
  static const settings = 'settings';
  static const about = 'about';
}

/// The screens someone who isn't signed in may see.
const _signedOutPaths = {'/login', '/register', '/forgot-password'};

/// Where to send the user, given the sign-in state and where they're going.
/// `null` lets them through.
@visibleForTesting
String? authRedirect(AsyncValue<AppUser?> auth, String path) {
  if (auth.isLoading && !auth.hasValue) {
    return path == '/splash' ? null : '/splash';
  }
  // An error reading the state counts as signed out.
  final signedIn = auth.value != null;
  if (!signedIn) return _signedOutPaths.contains(path) ? null : '/login';
  if (path == '/splash' || _signedOutPaths.contains(path)) return '/home';
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  // Re-runs the redirect when the user signs in or out, without rebuilding
  // the router (which would reset the navigation stacks).
  final authChanges = ValueNotifier<AsyncValue<AppUser?>>(const AsyncLoading());
  ref.listen(
    authStateProvider,
    (_, next) => authChanges.value = next,
    fireImmediately: true,
  );

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: authChanges,
    redirect: (context, state) =>
        authRedirect(authChanges.value, state.matchedLocation),
    routes: [
      GoRoute(
        path: '/splash',
        name: Routes.splash,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: Routes.login,
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: Routes.register,
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: Routes.forgotPassword,
        // The login screen passes the email typed so far as ?email=.
        builder: (_, state) => ForgotPasswordScreen(
          initialEmail: state.uri.queryParameters['email'],
        ),
      ),
      // The bottom navigation bar. Each tab is a branch with its own navigator,
      // so a tab keeps its screen stack when the user switches away and back.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: Routes.home,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stations',
                name: Routes.stations,
                builder: (_, _) => const StationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                name: Routes.map,
                builder: (_, _) => const MapScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: Routes.profile,
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      // Opened from the drawer, over the whole shell.
      GoRoute(
        path: '/settings',
        name: Routes.settings,
        builder: (_, _) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/about',
        name: Routes.about,
        builder: (_, _) => const AboutScreen(),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    authChanges.dispose();
  });
  return router;
});
