import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prochain_train/core/auth.dart';
import 'package:prochain_train/features/auth/login_screen.dart';
import 'package:prochain_train/features/shell/main_shell.dart';
import 'package:prochain_train/router/app_router.dart';

import 'helpers/app_harness.dart';
import 'helpers/fake_auth.dart';

Finder field(String label) => find.widgetWithText(TextFormField, label);

/// Scrolls [finder] into view first: the login screen is taller than the
/// test window.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

void main() {
  group('authRedirect', () {
    const loading = AsyncLoading<AppUser?>();
    const signedOut = AsyncData<AppUser?>(null);
    const signedIn = AsyncData<AppUser?>(testUser);

    test('waits on the splash screen while the state is unknown', () {
      expect(authRedirect(loading, '/home'), '/splash');
      expect(authRedirect(loading, '/splash'), isNull);
    });

    test('sends a signed-out user to the login screen', () {
      expect(authRedirect(signedOut, '/splash'), '/login');
      expect(authRedirect(signedOut, '/home'), '/login');
      expect(authRedirect(signedOut, '/settings'), '/login');
      for (final path in ['/login', '/register', '/forgot-password']) {
        expect(authRedirect(signedOut, path), isNull, reason: path);
      }
    });

    test('keeps a signed-in user out of the sign-in screens', () {
      for (final path in [
        '/splash',
        '/login',
        '/register',
        '/forgot-password',
      ]) {
        expect(authRedirect(signedIn, path), '/home', reason: path);
      }
      expect(authRedirect(signedIn, '/map'), isNull);
    });

    test('treats an error as signed out', () {
      final error = AsyncError<AppUser?>(Exception('x'), StackTrace.empty);
      expect(authRedirect(error, '/home'), '/login');
    });
  });

  group('login screen', () {
    late FakeAuthRepository auth;

    setUp(() => auth = FakeAuthRepository());

    Future<void> start(WidgetTester tester) async {
      setDeviceLocale(tester, const Locale('en'));
      await pumpApp(tester, auth: auth);
      expect(find.byType(LoginScreen), findsOneWidget);
    }

    testWidgets('explains what is missing when the form is empty', (
      tester,
    ) async {
      await start(tester);
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pump();
      expect(find.text('Enter your email address.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);
      expect(auth.user, isNull);
    });

    testWidgets('rejects a malformed email as it is typed', (tester) async {
      await start(tester);
      await tester.enterText(field('Email address'), 'amel@example');
      await tester.pump();
      expect(
        find.textContaining("This email address isn't valid"),
        findsOneWidget,
      );
    });

    testWidgets('signs in and opens the app', (tester) async {
      await start(tester);
      await tester.enterText(field('Email address'), ' amel@example.com ');
      await tester.enterText(field('Password'), 'secret');
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(auth.user?.email, 'amel@example.com');
      expect(find.byType(MainShell), findsOneWidget);
    });

    testWidgets('shows a wrong password in a SnackBar and stays', (
      tester,
    ) async {
      auth.failWith = AuthFailure.wrongCredentials;
      await start(tester);
      await tester.enterText(field('Email address'), 'amel@example.com');
      await tester.enterText(field('Password'), 'wrong');
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(SnackBar, 'Wrong email or password.'),
        findsOneWidget,
      );
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('signs in with Google', (tester) async {
      await start(tester);
      await tapVisible(tester, find.text('Continue with Google'));
      await tester.pumpAndSettle();
      expect(find.byType(MainShell), findsOneWidget);
    });

    testWidgets('stays quietly when the Google picker is closed', (
      tester,
    ) async {
      auth.googleCancels = true;
      await start(tester);
      await tapVisible(tester, find.text('Continue with Google'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('passes the typed email on to the forgot-password screen', (
      tester,
    ) async {
      await start(tester);
      await tester.enterText(field('Email address'), 'amel@example.com');
      await tapVisible(tester, find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.text('Forgot password'), findsOneWidget);
      expect(
        find.widgetWithText(TextFormField, 'amel@example.com'),
        findsOneWidget,
      );

      await tester.tap(find.text('Send the link'));
      await tester.pumpAndSettle();
      expect(auth.resetRequests, ['amel@example.com/en']);
      expect(
        find.textContaining('If an account exists for amel@example.com'),
        findsOneWidget,
      );

      await tester.tap(find.text('Back to sign in'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });

  group('sign-up screen', () {
    testWidgets('checks every field, then creates the account', (tester) async {
      final auth = FakeAuthRepository();
      setDeviceLocale(tester, const Locale('en'));
      await pumpApp(tester, auth: auth);
      await tapVisible(
        tester,
        find.widgetWithText(TextButton, 'Create account'),
      );
      await tester.pumpAndSettle();

      final submit = find.widgetWithText(FilledButton, 'Create account');
      await tester.enterText(field('Name'), 'Amel');
      await tester.enterText(field('Email address'), 'amel@example.com');
      await tester.enterText(field('Password'), 'short');
      await tester.enterText(field('Confirm password'), 'other');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pump();
      expect(
        find.text('The password must be at least 8 characters.'),
        findsOneWidget,
      );
      expect(find.text("The two passwords don't match."), findsOneWidget);
      expect(auth.registered, isEmpty);

      await tester.enterText(field('Password'), 'train2027');
      await tester.enterText(field('Confirm password'), 'train2027');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(auth.registered, ['amel@example.com']);
      expect(find.byType(MainShell), findsOneWidget);
    });

    testWidgets('explains that the email already has an account', (
      tester,
    ) async {
      final auth = FakeAuthRepository()
        ..failWith = AuthFailure.emailAlreadyInUse;
      setDeviceLocale(tester, const Locale('fr'));
      await pumpApp(tester, auth: auth);
      await tapVisible(
        tester,
        find.widgetWithText(TextButton, 'Créer un compte'),
      );
      await tester.pumpAndSettle();
      await tester.enterText(field('Nom'), 'Amel');
      await tester.enterText(field('Adresse e-mail'), 'amel@example.com');
      await tester.enterText(field('Mot de passe'), 'train2027');
      await tester.enterText(field('Confirmer le mot de passe'), 'train2027');
      final submit = find.widgetWithText(FilledButton, 'Créer un compte');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.textContaining('Un compte existe déjà'), findsOneWidget);
    });
  });

  testWidgets('signing out from the profile goes back to the login screen', (
    tester,
  ) async {
    final auth = FakeAuthRepository(signedIn: testUser);
    setDeviceLocale(tester, const Locale('en'));
    await pumpApp(tester, auth: auth);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My profile'));
    await tester.pumpAndSettle();
    expect(find.text('Amel'), findsOneWidget);
    expect(find.text('amel@example.com'), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(OutlinedButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(auth.user, isNull);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('the sign-in screens fit a small phone in Arabic', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    setDeviceLocale(tester, const Locale('ar'));
    await pumpApp(tester, auth: FakeAuthRepository());
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(LoginScreen))),
      TextDirection.rtl,
    );
    await tapVisible(tester, find.widgetWithText(TextButton, 'إنشاء حساب'));
    await tester.pumpAndSettle();
    expect(find.text('تأكيد كلمة المرور'), findsOneWidget);
  });
}
