import 'dart:async';

import 'package:prochain_train/core/location.dart';
import 'package:prochain_train/core/notifications.dart';
import 'package:prochain_train/data/user_data.dart';

/// [UserData] in memory.
class FakeUserData implements UserData {
  final profiles = <String, UserProfile>{};
  final followList = <Follow>[];
  final notificationList = <AppNotification>[];
  final reports = <String>[];
  final reportEntries = <String, List<UserReport>>{};
  final tokens = <String>[];
  bool failWrites = false;
  final _changes = StreamController<void>.broadcast();

  void _changed() => _changes.add(null);

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  void _check() {
    if (failWrites) throw Exception('offline');
  }

  @override
  Future<void> ensureProfile(
    String uid, {
    required String name,
    String? email,
  }) async {
    profiles.putIfAbsent(uid, () => UserProfile(name: name));
    _changed();
  }

  @override
  Stream<UserProfile?> profile(String uid) => _watch(() => profiles[uid]);

  @override
  Future<void> updateName(String uid, String name) async {
    _check();
    profiles[uid] = UserProfile(
      name: name,
      favoriteStations: profiles[uid]?.favoriteStations ?? const [],
    );
    _changed();
  }

  @override
  Future<void> setFavorite(
    String uid,
    String stationId, {
    required bool favorite,
  }) async {
    final current = [...?profiles[uid]?.favoriteStations];
    favorite ? current.add(stationId) : current.remove(stationId);
    profiles[uid] = UserProfile(
      name: profiles[uid]?.name ?? '',
      favoriteStations: current,
    );
    _changed();
  }

  @override
  Future<void> addMessagingToken(
    String uid,
    String token,
    String languageCode,
  ) async => tokens.add(token);

  @override
  Stream<List<Follow>> follows(String uid) => _watch(() => [...followList]);

  @override
  Future<String> addFollow(String uid, Follow follow) async {
    _check();
    final id = 'f${followList.length + 1}';
    followList.add(
      Follow(
        id: id,
        line: follow.line,
        trainId: follow.trainId,
        number: follow.number,
        station: follow.station,
        stationId: follow.stationId,
        departure: follow.departure,
        notifyAt: follow.notifyAt,
        notified: false,
      ),
    );
    _changed();
    return id;
  }

  @override
  Future<void> removeFollow(String uid, String followId) async {
    followList.removeWhere((f) => f.id == followId);
    _changed();
  }

  @override
  Stream<List<AppNotification>> notifications(String uid) =>
      _watch(() => [...notificationList]);

  @override
  Future<void> markRead(String uid, String notificationId) async {}

  @override
  Future<void> removeNotification(String uid, String notificationId) async {}

  @override
  Future<void> addReport(
    String uid, {
    required ReportKind kind,
    required String message,
    String? train,
  }) async {
    _check();
    reports.add('${kind.name}:$train:$message');
    final entries = reportEntries.putIfAbsent(uid, () => []);
    entries.insert(
      0,
      UserReport(
        id: 'r${entries.length + 1}',
        kind: kind,
        message: message,
        train: train,
        createdAt: DateTime.now(),
      ),
    );
    _changed();
  }

  @override
  Stream<List<UserReport>> userReports(String uid) =>
      _watch(() => [...?reportEntries[uid]]);
}

class FakeLocationService implements LocationService {
  FakeLocationService(this.result);

  LocationResult result;
  int opened = 0;

  @override
  Future<LocationResult> locate() async => result;

  @override
  Future<void> openSettings(LocationProblem problem) async => opened++;
}

/// Records the confirmations it is asked for. [fail] makes them fail.
class FakeNotificationService implements NotificationService {
  final confirmed = <String>[];
  bool fail = false;

  @override
  Future<void> init({
    required void Function(String route) onOpen,
    required String channelName,
    required String channelDescription,
  }) async {}

  @override
  Future<String?> token() async => 'fcm-token';

  @override
  Future<void> confirmFollow({
    required String idToken,
    required String followId,
    required String languageCode,
  }) async {
    if (fail) throw const NotifyException('test');
    confirmed.add(followId);
  }
}
