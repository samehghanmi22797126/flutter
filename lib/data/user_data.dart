import 'package:cloud_firestore/cloud_firestore.dart';

/// A user's profile document, `users/{uid}`.
class UserProfile {
  const UserProfile({required this.name, this.favoriteStations = const []});

  final String name;
  final List<String> favoriteStations;
}

/// A train the user follows from a station: `users/{uid}/follows/{id}`. The
/// notification backend sends a reminder at [notifyAt].
class Follow {
  const Follow({
    required this.id,
    required this.line,
    required this.trainId,
    required this.number,
    required this.station,
    required this.stationId,
    this.stationLabel,
    required this.departure,
    required this.notifyAt,
    required this.notified,
  });

  final String id;
  final String line;
  final String trainId;
  final int number;

  /// The station's name on the line.
  final String station;
  final String stationId;

  /// The station's name in the user's language, for the notifications.
  final String? stationLabel;

  /// When the train leaves [station].
  final DateTime departure;
  final DateTime notifyAt;
  final bool notified;
}

/// A notification the backend sent: `users/{uid}/notifications/{id}`.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.read,
    this.route,
  });

  final String id;
  final String title;
  final String body;

  /// The screen it opens, e.g. `/train/erriadh-0-161`.
  final String? route;
  final DateTime createdAt;
  final bool read;
}

enum ReportKind { delay, cancellation, station, app, other }

/// A problem submitted by the signed-in user in `reports/{id}`.
class UserReport {
  const UserReport({
    required this.id,
    required this.kind,
    required this.message,
    required this.createdAt,
    this.train,
  });

  final String id;
  final ReportKind kind;
  final String message;
  final String? train;
  final DateTime createdAt;
}

/// Reads and writes the signed-in user's data. Firestore in the app; a fake
/// in tests.
abstract interface class UserData {
  Future<void> ensureProfile(String uid, {required String name, String? email});
  Stream<UserProfile?> profile(String uid);
  Future<void> updateName(String uid, String name);
  Future<void> setFavorite(
    String uid,
    String stationId, {
    required bool favorite,
  });

  /// Records this device's FCM token, and the language notifications are
  /// written in.
  Future<void> addMessagingToken(String uid, String token, String languageCode);

  Stream<List<Follow>> follows(String uid);
  Future<String> addFollow(String uid, Follow follow);
  Future<void> removeFollow(String uid, String followId);

  Stream<List<AppNotification>> notifications(String uid);
  Future<void> markRead(String uid, String notificationId);
  Future<void> removeNotification(String uid, String notificationId);

  Future<void> addReport(
    String uid, {
    required ReportKind kind,
    required String message,
    String? train,
  });

  Stream<List<UserReport>> userReports(String uid);
}

class FirestoreUserData implements UserData {
  FirestoreUserData(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Future<void> ensureProfile(
    String uid, {
    required String name,
    String? email,
  }) async {
    final doc = await _user(uid).get();
    if (doc.exists) return;
    await _user(uid).set({
      'name': name,
      'email': ?email,
      'favoriteStations': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Stream<UserProfile?> profile(String uid) => _user(uid).snapshots().map((s) {
    final data = s.data();
    if (data == null) return null;
    return UserProfile(
      name: data['name'] as String? ?? '',
      favoriteStations: List<String>.from(
        data['favoriteStations'] as List? ?? [],
      ),
    );
  });

  @override
  Future<void> updateName(String uid, String name) =>
      _user(uid).set({'name': name}, SetOptions(merge: true));

  @override
  Future<void> setFavorite(
    String uid,
    String stationId, {
    required bool favorite,
  }) => _user(uid).update({
    'favoriteStations': favorite
        ? FieldValue.arrayUnion([stationId])
        : FieldValue.arrayRemove([stationId]),
  });

  @override
  Future<void> addMessagingToken(
    String uid,
    String token,
    String languageCode,
  ) => _user(uid).update({
    'fcmTokens': FieldValue.arrayUnion([token]),
    'lang': languageCode,
  });

  @override
  Stream<List<Follow>> follows(String uid) =>
      _user(uid)
          .collection('follows')
          .orderBy('departure')
          .snapshots()
          .map(
            (q) => [
              for (final d in q.docs)
                Follow(
                  id: d.id,
                  line: d['line'] as String,
                  trainId: d['trainId'] as String,
                  number: d['number'] as int,
                  station: d['station'] as String,
                  stationId: d['stationId'] as String,
                  departure: (d['departure'] as Timestamp).toDate(),
                  notifyAt: (d['notifyAt'] as Timestamp).toDate(),
                  notified: d['notified'] as bool? ?? false,
                ),
            ],
          );

  @override
  Future<String> addFollow(String uid, Follow follow) async {
    final doc = await _user(uid).collection('follows').add({
      'line': follow.line,
      'trainId': follow.trainId,
      'number': follow.number,
      'station': follow.station,
      'stationId': follow.stationId,
      'stationLabel': follow.stationLabel ?? follow.station,
      'departure': Timestamp.fromDate(follow.departure),
      'notifyAt': Timestamp.fromDate(follow.notifyAt),
      'notified': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  @override
  Future<void> removeFollow(String uid, String followId) =>
      _user(uid).collection('follows').doc(followId).delete();

  @override
  Stream<List<AppNotification>> notifications(String uid) => _user(uid)
      .collection('notifications')
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map(
        (q) => [
          for (final d in q.docs)
            AppNotification(
              id: d.id,
              title: d['title'] as String? ?? '',
              body: d['body'] as String? ?? '',
              route: d.data()['route'] as String?,
              createdAt:
                  (d.data()['createdAt'] as Timestamp?)?.toDate() ??
                  DateTime.now(),
              read: d.data()['read'] as bool? ?? false,
            ),
        ],
      );

  @override
  Future<void> markRead(String uid, String notificationId) =>
      _user(uid)
          .collection('notifications')
          .doc(notificationId)
          .update({'read': true});

  @override
  Future<void> removeNotification(String uid, String notificationId) =>
      _user(uid).collection('notifications').doc(notificationId).delete();

  @override
  Future<void> addReport(
    String uid, {
    required ReportKind kind,
    required String message,
    String? train,
  }) => _db.collection('reports').add({
    'uid': uid,
    'kind': kind.name,
    'message': message,
    if (train != null && train.isNotEmpty) 'train': train,
    'createdAt': FieldValue.serverTimestamp(),
  });

  @override
  Stream<List<UserReport>> userReports(String uid) => _db
      .collection('reports')
      .where('uid', isEqualTo: uid)
      .limit(50)
      .snapshots()
      .map((snapshot) {
        final reports = [
          for (final doc in snapshot.docs)
            // Keep the account boundary explicit in the UI too. Firestore
            // rules and the query enforce this on the server; this also
            // prevents an unexpected cached/malformed document from being
            // shown under the wrong account.
            if (doc.data()['uid'] == uid)
              UserReport(
                id: doc.id,
                kind: ReportKind.values.firstWhere(
                  (kind) => kind.name == doc.data()['kind'],
                  orElse: () => ReportKind.other,
                ),
                message: doc.data()['message'] as String? ?? '',
                train: doc.data()['train'] as String?,
                createdAt:
                    (doc.data()['createdAt'] as Timestamp?)?.toDate() ??
                    DateTime.now(),
              ),
        ];
        reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return reports;
      });
}
