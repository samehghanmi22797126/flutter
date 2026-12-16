import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/holidays.dart';
import '../data/live_feed.dart';
import '../data/local_cache.dart';
import '../data/repositories.dart';
import '../data/timetable.dart';
import '../data/tracks.dart';
import '../data/tunis_time.dart';
import '../data/user_data.dart';
import 'auth.dart';

/// The device cache, opened in `main` and passed in with an override.
final localCacheProvider = Provider<LocalCache>(
  (ref) => throw UnimplementedError('localCacheProvider must be overridden'),
);

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// `null` in tests, where there is no Firebase.
final firestoreProvider = Provider<FirebaseFirestore?>(
  (ref) => FirebaseFirestore.instance,
);

/// What time it is in Tunisia. Overridden in tests.
final clockProvider = Provider<TunisTime Function()>((ref) => TunisTime.now);

/// The Tunis time, every 10 seconds: enough for "in 4 min".
final nowProvider = StreamProvider<TunisTime>((ref) async* {
  final now = ref.watch(clockProvider);
  yield now();
  yield* Stream.periodic(const Duration(seconds: 10), (_) => now());
});

// --- Timetable --------------------------------------------------------------

/// A bundled text file. (`rootBundle.loadString` decodes files over 50 KB in
/// another isolate, which is slower for these and never ends in widget tests.)
Future<String> _asset(String key) async =>
    utf8.decode((await rootBundle.load(key)).buffer.asUint8List());

final timetableRepositoryProvider = Provider<TimetableRepository>((ref) {
  final db = ref.watch(firestoreProvider);
  return TimetableRepository(
    cache: ref.watch(localCacheProvider),
    bundled: () => _asset('assets/data/timetable.json'),
    remote: db == null ? null : FirestoreTimetableRemote(db),
  );
});

/// The timetable: shown at once from the device, then replaced if Firestore
/// has a newer version.
class TimetableNotifier extends AsyncNotifier<LoadedTimetable> {
  @override
  Future<LoadedTimetable> build() async {
    final repository = ref.watch(timetableRepositoryProvider);
    final local = await repository.local();
    unawaited(_checkFirestore(repository, local.timetable));
    return local;
  }

  Future<void> _checkFirestore(
    TimetableRepository repository,
    Timetable current,
  ) async {
    try {
      final newer = await repository.fetchNewer(current);
      if (newer != null) {
        state = AsyncData(LoadedTimetable(newer, TimetableSource.firestore));
      } else if (await repository.matchesFirestore(current)) {
        // The copy shown is Firestore's latest.
        state = AsyncData(LoadedTimetable(current, TimetableSource.firestore));
      }
    } on Object {
      // Offline or Firestore not seeded: keep what is shown.
    }
  }
}

final timetableProvider =
    AsyncNotifierProvider<TimetableNotifier, LoadedTimetable>(
      TimetableNotifier.new,
    );

final tracksProvider = FutureProvider<Tracks>((ref) async {
  final text = await _asset('assets/data/tracks.json');
  return Tracks(jsonDecode(text) as Map<String, dynamic>);
});

// --- Holidays ---------------------------------------------------------------

final holidayRepositoryProvider = Provider<HolidayRepository>(
  (ref) => HolidayRepository(
    cache: ref.watch(localCacheProvider),
    client: ref.watch(httpClientProvider),
  ),
);

/// The holidays known on the device, refreshed from the calendar when the
/// copy is more than a day old.
class HolidaysNotifier extends Notifier<HolidayState> {
  @override
  HolidayState build() {
    final repository = ref.watch(holidayRepositoryProvider);
    final now = DateTime.now();
    final local = repository.local(ref.read(clockProvider)().date);
    final updated = local.updatedAt;
    if (updated == null || now.difference(updated) > const Duration(days: 1)) {
      Future.microtask(() => refresh().catchError((_) => state));
    }
    return local;
  }

  /// Downloads the calendar. Throws when it can't be reached.
  Future<HolidayState> refresh() async {
    final fresh = await ref
        .read(holidayRepositoryProvider)
        .refresh(DateTime.now());
    state = fresh;
    return fresh;
  }
}

final holidaysProvider = NotifierProvider<HolidaysNotifier, HolidayState>(
  HolidaysNotifier.new,
);

/// Today's service, and the holiday that makes it a Sunday service, if any.
final todayServiceProvider = Provider<(DayType, Holiday?)>((ref) {
  final today =
      ref.watch(nowProvider).value?.date ?? ref.read(clockProvider)().date;
  final holidays = ref.watch(holidaysProvider).holidays;
  return (dayTypeOf(today, holidays), holidayOn(today, holidays));
});

// --- Live feed --------------------------------------------------------------

final liveFeedClientProvider = Provider<LiveFeedClient>(
  (ref) => LiveFeedClient(ref.watch(httpClientProvider)),
);

/// The live list, refreshed every minute while a screen watches it.
final liveFeedProvider = FutureProvider.autoDispose<List<LiveTrain>>((ref) {
  final timer = Timer(const Duration(minutes: 1), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(liveFeedClientProvider).fetch();
});

/// What the live list says about our trains, by train id. Empty while it
/// loads or when SNCFT can't be reached: the timetable alone is shown then.
final liveReportsProvider = Provider.autoDispose<Map<String, LiveReport>>((
  ref,
) {
  final feed = ref.watch(liveFeedProvider).value;
  final timetable = ref.watch(timetableProvider).value?.timetable;
  if (feed == null || timetable == null) return const {};
  final minute = ref.watch(nowProvider).value?.minute ?? 0;
  return {
    for (final e in liveReports(feed, timetable).entries)
      // A train not yet set off, with no delay announced, says nothing.
      if (e.value.isCurrent(minute) &&
          !(e.value.status == LiveStatus.planned && e.value.delay == 0))
        e.key: e.value,
  };
});

// --- User data --------------------------------------------------------------

final userDataProvider = Provider<UserData>(
  (ref) => FirestoreUserData(FirebaseFirestore.instance),
);

final currentUidProvider = Provider<String?>(
  (ref) => ref.watch(authStateProvider).value?.uid,
);

final profileProvider = StreamProvider<UserProfile?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(userDataProvider).profile(uid);
});

final followsProvider = StreamProvider<List<Follow>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(userDataProvider).follows(uid);
});

final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(userDataProvider).notifications(uid);
});

final reportsProvider = StreamProvider<List<UserReport>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(userDataProvider).userReports(uid);
});

/// The station the home screen shows when the user picked one; `null` to
/// use the nearest.
class ChosenStationNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void choose(String? stationId) => state = stationId;
}

final chosenStationProvider = NotifierProvider<ChosenStationNotifier, String?>(
  ChosenStationNotifier.new,
);
