import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// The signed-in user, as the app needs it.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
}

/// Why a sign-in action failed. The screens turn each one into a message.
enum AuthFailure {
  invalidEmail,
  wrongCredentials,
  emailAlreadyInUse,
  weakPassword,
  userDisabled,
  tooManyRequests,
  network,
  unknown,
}

class AuthException implements Exception {
  const AuthException(this.failure);

  final AuthFailure failure;

  @override
  String toString() => 'AuthException(${failure.name})';
}

/// Sign-in actions. Firebase in the app; a fake in tests.
abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();

  Future<void> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset({
    required String email,
    required String languageCode,
  });

  /// Returns `false` when the user closes the Google account picker.
  Future<bool> signInWithGoogle();

  Future<void> signOut();

  /// The signed-in user's ID token, to call the notification backend.
  Future<String?> idToken();

  Future<void> updateDisplayName(String name);
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._google);

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  Future<void>? _googleReady;

  @override
  Stream<AppUser?> authStateChanges() {
    // userChanges also fires when the display name is set after sign-up.
    return _auth.userChanges().map(
      (user) => user == null
          ? null
          : AppUser(
              uid: user.uid,
              email: user.email,
              displayName: user.displayName,
              photoUrl: user.photoURL,
            ),
    );
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _guard(
      () => _auth.signInWithEmailAndPassword(email: email, password: password),
    );
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.updateDisplayName(name);
    });
  }

  @override
  Future<void> sendPasswordReset({
    required String email,
    required String languageCode,
  }) {
    return _guard(() async {
      // The reset email is written in the app's language.
      await _auth.setLanguageCode(languageCode);
      await _auth.sendPasswordResetEmail(email: email);
    });
  }

  @override
  Future<bool> signInWithGoogle() async {
    // google_sign_in_web deliberately does not support authenticate(): on
    // Web, Firebase Auth owns the popup and its Google OAuth configuration.
    if (kIsWeb) {
      try {
        await _auth.signInWithPopup(GoogleAuthProvider());
        return true;
      } on FirebaseAuthException catch (error) {
        if (error.code == 'popup-closed-by-user' ||
            error.code == 'cancelled-popup-request') {
          return false;
        }
        throw AuthException(failureFromCode(error.code));
      }
    }

    // Native platforms use the Google Sign-In plugin to obtain an ID token.
    await (_googleReady ??= _google.initialize());
    final GoogleSignInAccount account;
    try {
      account = await _google.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return false;
      }
      throw const AuthException(AuthFailure.unknown);
    }
    final idToken = account.authentication.idToken;
    await _guard(
      () => _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      ),
    );
    return true;
  }

  @override
  Future<void> signOut() async {
    if (_googleReady != null) await _google.signOut();
    await _auth.signOut();
  }

  @override
  Future<String?> idToken() async => _auth.currentUser?.getIdToken();

  @override
  Future<void> updateDisplayName(String name) =>
      _guard(() async => _auth.currentUser?.updateDisplayName(name));

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthException(failureFromCode(e.code));
    }
  }
}

/// Maps Firebase Auth error codes to the failures the screens explain.
AuthFailure failureFromCode(String code) => switch (code) {
  'invalid-email' => AuthFailure.invalidEmail,
  // Recent Firebase projects answer invalid-credential for both a wrong
  // password and an unknown email, so the two can't be told apart.
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' => AuthFailure.wrongCredentials,
  'email-already-in-use' ||
  'credential-already-in-use' ||
  'account-exists-with-different-credential' => AuthFailure.emailAlreadyInUse,
  'weak-password' => AuthFailure.weakPassword,
  'user-disabled' => AuthFailure.userDisabled,
  'too-many-requests' => AuthFailure.tooManyRequests,
  'network-request-failed' => AuthFailure.network,
  _ => AuthFailure.unknown,
};

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(FirebaseAuth.instance, GoogleSignIn.instance),
);

/// The signed-in user, or `null`. Loading until Firebase answers at startup.
final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);
