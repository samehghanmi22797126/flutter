import 'dart:async';

import 'package:prochain_train/core/auth.dart';

const testUser = AppUser(
  uid: 'u1',
  email: 'amel@example.com',
  displayName: 'Amel',
);

/// An [AuthRepository] in memory. [failWith] makes the next actions fail.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? signedIn}) : _user = signedIn;

  AppUser? _user;
  final _changes = StreamController<AppUser?>.broadcast();
  AuthFailure? failWith;
  bool googleCancels = false;
  final resetRequests = <String>[];
  final registered = <String>[];

  AppUser? get user => _user;

  void _set(AppUser? user) {
    _user = user;
    _changes.add(user);
  }

  Future<void> _maybeFail() async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (failWith case final failure?) throw AuthException(failure);
  }

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _user;
    yield* _changes.stream;
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _maybeFail();
    _set(AppUser(uid: 'u2', email: email));
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _maybeFail();
    registered.add(email);
    _set(AppUser(uid: 'u3', email: email, displayName: name));
  }

  @override
  Future<void> sendPasswordReset({
    required String email,
    required String languageCode,
  }) async {
    await _maybeFail();
    resetRequests.add('$email/$languageCode');
  }

  @override
  Future<bool> signInWithGoogle() async {
    await _maybeFail();
    if (googleCancels) return false;
    _set(testUser);
    return true;
  }

  @override
  Future<void> signOut() async => _set(null);

  @override
  Future<String?> idToken() async => _user == null ? null : 'id-token';

  @override
  Future<void> updateDisplayName(String name) async {
    await _maybeFail();
    final user = _user!;
    _set(AppUser(uid: user.uid, email: user.email, displayName: name));
  }
}
