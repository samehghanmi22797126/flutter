import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import 'holidays.dart';
import 'local_cache.dart';
import 'timetable.dart';

/// Where the timetable on screen came from.
enum TimetableSource { bundled, cache, firestore }

class LoadedTimetable {
  const LoadedTimetable(this.timetable, this.source);

  final Timetable timetable;
  final TimetableSource source;
}

/// The timetable in Firestore: `meta/timetable` holds its version, and the
/// `lines`, `stations` and `trains` collections the data.
abstract interface class TimetableRemote {
  /// The version in Firestore, or `null` when it holds none yet.
  Future<String?> latestVersion();
  Future<Timetable> download(String version);
}

class FirestoreTimetableRemote implements TimetableRemote {
  FirestoreTimetableRemote(this._db);

  final FirebaseFirestore _db;

  @override
  Future<String?> latestVersion() async {
    final meta = await _db.doc('meta/timetable').get();
    return meta.data()?['version'] as String?;
  }

  @override
  Future<Timetable> download(String version) async {
    final (meta, lines, stations, trains) = await (
      _db.doc('meta/timetable').get(),
      _db.collection('lines').get(),
      _db.collection('stations').get(),
      _db.collection('trains').get(),
    ).wait;
    List<Map<String, dynamic>> docs(QuerySnapshot<Map<String, dynamic>> q) => [
      for (final d in q.docs) {'id': d.id, ...d.data()},
    ];
    return Timetable.fromJson({
      'version': version,
      'validFrom': meta.data()?['validFrom'] ?? '',
      'validTo': meta.data()?['validTo'] ?? '',
      'lines': docs(lines),
      'stations': docs(stations),
      'trains': docs(trains),
    });
  }
}

/// Loads the timetable: the copy kept on the device if there is one, the one
/// bundled in the app otherwise; then checks Firestore for a newer version.
class TimetableRepository {
  TimetableRepository({
    required this.cache,
    required this.bundled,
    required this.remote,
  });

  static const cacheKey = 'timetable';

  final LocalCache cache;

  /// The bundled `assets/data/timetable.json`.
  final Future<String> Function() bundled;
  final TimetableRemote? remote;

  Future<LoadedTimetable> local() async {
    final cached = cache.read(cacheKey);
    if (cached != null) {
      try {
        return LoadedTimetable(
          Timetable.fromJson(jsonDecode(cached) as Map<String, dynamic>),
          TimetableSource.cache,
        );
      } on Object {
        // A damaged copy: fall back to the bundled one.
      }
    }
    return LoadedTimetable(
      Timetable.fromJson(jsonDecode(await bundled()) as Map<String, dynamic>),
      TimetableSource.bundled,
    );
  }

  /// Whether Firestore holds [current]'s version.
  Future<bool> matchesFirestore(Timetable current) async =>
      await remote?.latestVersion() == current.version;

  /// The Firestore timetable when its version differs from [current]'s, kept
  /// on the device; `null` when there is nothing newer.
  Future<Timetable?> fetchNewer(Timetable current) async {
    final remote = this.remote;
    if (remote == null) return null;
    final version = await remote.latestVersion();
    if (version == null || version == current.version) return null;
    final timetable = await remote.download(version);
    if (timetable.trains.isEmpty) return null;
    await cache.write(cacheKey, jsonEncode(timetable.toJson()));
    return timetable;
  }
}

/// Google's public calendar of Tunisian holidays, which includes the
/// religious ones, updated when their dates are confirmed.
const holidayCalendarUrl =
    'https://calendar.google.com/calendar/ical/'
    'en.tn%23holiday%40group.v.calendar.google.com/public/basic.ics';

class HolidayState {
  const HolidayState({required this.holidays, this.updatedAt});

  final List<Holiday> holidays;

  /// When the calendar was last downloaded; `null` when only the fixed-date
  /// holidays are known.
  final DateTime? updatedAt;
}

class HolidayRepository {
  HolidayRepository({required this.cache, required this.client});

  static const cacheKey = 'holidays';

  final LocalCache cache;
  final http.Client client;

  HolidayState local(DateTime today) {
    final cached = cache.read(cacheKey);
    if (cached != null) {
      try {
        final json = jsonDecode(cached) as Map<String, dynamic>;
        return HolidayState(
          holidays: [
            for (final h in json['holidays'] as List)
              Holiday.fromJson(h as Map<String, dynamic>),
          ],
          updatedAt: DateTime.parse(json['updatedAt'] as String),
        );
      } on Object {
        // Damaged: use the fixed dates.
      }
    }
    return HolidayState(
      holidays: [
        ...fixedHolidays(today.year),
        ...fixedHolidays(today.year + 1),
      ],
    );
  }

  /// Downloads the calendar and keeps it.
  Future<HolidayState> refresh(DateTime now) async {
    final response = await client
        .get(Uri.parse(holidayCalendarUrl))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}');
    }
    final holidays = parseHolidayCalendar(utf8.decode(response.bodyBytes));
    if (holidays.isEmpty) throw const FormatException('no holidays');
    final state = HolidayState(holidays: holidays, updatedAt: now.toUtc());
    await cache.write(
      cacheKey,
      jsonEncode({
        'updatedAt': state.updatedAt!.toIso8601String(),
        'holidays': [for (final h in holidays) h.toJson()],
      }),
    );
    return state;
  }
}
