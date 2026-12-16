import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth.dart';
import '../features/about/about_screen.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/holidays/holidays_screen.dart';
import '../features/home/home_screen.dart';
import '../features/live/live_trains_screen.dart';
import '../features/map/map_screen.dart';
import '../features/my_trains/my_trains_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/report/report_screen.dart';
import '../features/report/reports_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/main_shell.dart';
import '../features/stations/station_detail_screen.dart';
import '../features/stations/stations_screen.dart';
import '../features/trains/train_detail_screen.dart';

/// Route names, used with `context.goNamed` / `context.pushNamed`.
abstract final class Routes {
  static const splash = 'splash';
  static const login = 'login';
  static const register = 'register';
  static const forgotPassword = 'forgot-password';
  static const home = 'home';
  static const pickStation = 'pick-station';
  static const stations = 'stations';
  static const stationDetail = 'station-detail';
  static const map = 'map';
  static const myTrains = 'my-trains';
  static const train = 'train';
  static const live = 'live';
  static const holidays = 'holidays';
  static const report = 'report';
  static const reports = 'reports';
  static const profile = 'profile';
  static const editProfile = 'edit-profile';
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

/// A screen a tapped notification asked for before the user was signed in.
class PendingRoute {
  String? route;
}

final pendingRouteProvider = Provider<PendingRoute>((ref) => PendingRoute());

final routerProvider = Provider<GoRouter>((ref) {
  // Re-runs the redirect when the user signs in or out, without rebuilding
  // the router (which would reset the navigation stacks).
  final authChanges = ValueNotifier<AsyncValue<AppUser?>>(const AsyncLoading());
  ref.listen(
    authStateProvider,
    (_, next) => authChanges.value = next,
    fireImmediately: true,
  );
  final pending = ref.watch(pendingRouteProvider);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: authChanges,
    redirect: (context, state) {
      final target = authRedirect(authChanges.value, state.matchedLocation);
      // Once signed in, open the screen a notification asked for.
      if (target == '/home' && pending.route != null) {
        final route = pending.route;
        pending.route = null;
        return route;
      }
      return target;
    },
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
      // The bottom navigation bar. Each tab is a branch with its own
      // navigator, so a tab keeps its screen stack when the user switches
      // away and back.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: Routes.home,
                builder: (_, _) => const HomeScreen(),
                routes: [
                  // Returns the chosen station's id to the home screen.
                  GoRoute(
                    path: 'pick-station',
                    name: Routes.pickStation,
                    builder: (_, _) => const StationPickerScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stations',
                name: Routes.stations,
                builder: (_, _) => const StationsScreen(),
                routes: [
                  // Nested in the tab: /stations/rades.
                  GoRoute(
                    path: ':stationId',
                    name: Routes.stationDetail,
                    builder: (_, state) => StationDetailScreen(
                      stationId: state.pathParameters['stationId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                name: Routes.map,
                // ?station= centres the map on a station.
                builder: (_, state) =>
                    MapScreen(stationId: state.uri.queryParameters['station']),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/my-trains',
                name: Routes.myTrains,
                builder: (_, _) => const MyTrainsScreen(),
              ),
            ],
          ),
        ],
      ),
      // Over the whole shell. Notifications open /train/<id>?station=<id>.
      GoRoute(
        path: '/train/:trainId',
        name: Routes.train,
        builder: (_, state) => TrainDetailScreen(
          trainId: state.pathParameters['trainId']!,
          stationId: state.uri.queryParameters['station'],
        ),
      ),
      GoRoute(
        path: '/live',
        name: Routes.live,
        builder: (_, _) => const LiveTrainsScreen(),
      ),
      GoRoute(
        path: '/holidays',
        name: Routes.holidays,
        builder: (_, _) => const HolidaysScreen(),
      ),
      GoRoute(
        path: '/report',
        name: Routes.report,
        builder: (_, _) => const ReportScreen(),
      ),
      GoRoute(
        path: '/reports',
        name: Routes.reports,
        builder: (_, _) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: Routes.profile,
        builder: (_, _) => const ProfileScreen(),
        routes: [
          GoRoute(
            path: 'edit',
            name: Routes.editProfile,
            builder: (_, _) => const EditProfileScreen(),
          ),
        ],
      ),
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
