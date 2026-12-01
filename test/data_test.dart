import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prochain_train/data/holidays.dart';
import 'package:prochain_train/data/live_feed.dart';
import 'package:prochain_train/data/local_cache.dart';
import 'package:prochain_train/data/repositories.dart';
import 'package:prochain_train/data/timetable.dart';
import 'package:prochain_train/data/tracks.dart';
import 'package:prochain_train/data/tunis_time.dart';

Timetable loadTimetable() => Timetable.fromJson(
  jsonDecode(File('assets/data/timetable.json').readAsStringSync())
      as Map<String, dynamic>,
);

int minuteOf(String hhmm) =>
    int.parse(hhmm.substring(0, 2)) * 60 + int.parse(hhmm.substring(3));

void main() {
  final timetable = loadTimetable();
  Station st(String name) =>
      timetable.stations.firstWhere((s) => s.name == name);

  group('timetable', () {
    test('has every line, station and train', () {
      expect(timetable.lines.map((l) => l.id), [
        'erriadh',
        'bougatfa',
        'gobaa',
        'sahel',
      ]);
      expect(timetable.trains, hasLength(346));
      expect(timetable.stations, hasLength(63));
    });

    test('Tunis Ville is one station for three lines', () {
      final tunis = st('Tunis Ville');
      expect(
        {for (final l in tunis.lines) l.line},
        {'erriadh', 'bougatfa', 'gobaa'},
      );
      expect(tunis.nameAr, 'تونس');
      expect(timetable.departuresAt(tunis, DayType.weekday), hasLength(3));
    });

    test('day codes', () {
      expect(runsOn('A', DayType.sunday), isFalse);
      expect(runsOn('A', DayType.saturday), isTrue);
      expect(runsOn('B', DayType.sunday), isTrue);
      expect(runsOn('B', DayType.weekday), isFalse);
      expect(runsOn('C', DayType.saturday), isFalse);
      expect(runsOn('D', DayType.saturday), isFalse);
      expect(runsOn('D', DayType.sunday), isTrue);
      expect(runsOn('', DayType.sunday), isTrue);
    });

    test('first trains match the printed timetable', () {
      final tunis = st('Tunis Ville');
      final toErriadh = timetable
          .departuresAt(tunis, DayType.weekday)
          .firstWhere((g) => g.line.id == 'erriadh');
      expect(toErriadh.towards, 'Erriadh');
      expect(toErriadh.departures.first.train.number, 101);
      expect(clock(toErriadh.departures.first.time), '04:30');
      // 101 doesn't run on Sundays: the first is 103 at 05:00.
      final sunday = timetable
          .departuresAt(tunis, DayType.sunday)
          .firstWhere((g) => g.line.id == 'erriadh');
      expect(sunday.departures.first.train.number, 103);
      expect(clock(sunday.departures.first.time), '05:00');
    });

    test('Erriadh is a terminus: one direction only', () {
      final groups = timetable.departuresAt(st('Erriadh'), DayType.weekday);
      expect(groups, hasLength(1));
      expect(groups.single.towards, 'Tunis Ville');
      expect(groups.single.departures.first.train.number, 102);
    });

    test('Radès has departures both ways', () {
      final groups = timetable.departuresAt(st('Rades'), DayType.weekday);
      expect(groups.map((g) => g.towards).toSet(), {'Erriadh', 'Tunis Ville'});
    });

    test('the nearest station to a point in Radès', () {
      final (station, distance) = timetable.nearest(36.7712, 10.2675)!;
      expect(station.name, 'Rades');
      expect(distance, lessThan(400));
    });

    test('a train is between two stops while running, not before or after', () {
      final train = timetable.trainByNumber('erriadh', 101)!;
      final stops = timetable.stopsOf(train);
      expect(stops.first.station, 'Tunis Ville');
      expect(timetable.terminusOf(train), 'Erriadh');
      expect(timetable.progressOf(train, stops.first.time - 1.0), isNull);
      final mid = timetable.progressOf(train, stops.first.time + 0.5)!;
      expect(mid.from, 0);
      expect(mid.fraction, greaterThan(0));
      expect(mid.fraction, lessThan(1));
      expect(timetable.progressOf(train, stops.last.time + 1.0), isNull);
    });

    test('a late train is placed where the timetable had it earlier', () {
      final train = timetable.trainByNumber('erriadh', 101)!;
      final minute = train.times[train.firstIndex] + 5.0;
      final late = timetable.running(
        'erriadh',
        minute,
        DayType.weekday,
        delayOf: (t) => t.id == train.id ? 5 : 0,
      );
      final entry = late.firstWhere((e) => e.$1.id == train.id);
      expect(entry.$3, 5);
      expect(entry.$2.from, 0);
      expect(entry.$2.fraction, closeTo(0, 0.01));
      final cancelled = timetable.running(
        'erriadh',
        minute,
        DayType.weekday,
        cancelled: (t) => t.id == train.id,
      );
      expect(cancelled.where((e) => e.$1.id == train.id), isEmpty);
    });

    test('tracks put a train on the line between its stops', () {
      final tracks = Tracks(
        jsonDecode(File('assets/data/tracks.json').readAsStringSync())
            as Map<String, dynamic>,
      );
      final start = tracks.along('erriadh', 'Tunis Ville', 'Jebel Jelloud', 0)!;
      final tunis = st('Tunis Ville');
      expect(metres(start.$1, start.$2, tunis.lat, tunis.lon), lessThan(50));
      final half = tracks.along(
        'erriadh',
        'Tunis Ville',
        'Jebel Jelloud',
        0.5,
      )!;
      expect(metres(half.$1, half.$2, tunis.lat, tunis.lon), greaterThan(500));
      expect(tracks.segments('sahel'), isNotEmpty);
    });
  });

  group('Tunis time', () {
    test('is UTC+1 whatever the phone says', () {
      final t = TunisTime(DateTime.utc(2026, 12, 1, 23, 30));
      expect(t.date, DateTime.utc(2026, 12, 2));
      expect(t.minute, 30);
      expect(
        TunisTime.instantAt(DateTime.utc(2026, 12, 2), 30),
        DateTime.utc(2026, 12, 1, 23, 30),
      );
    });
  });

  group('holidays', () {
    final ics = File('test/fixtures/holidays.ics').readAsStringSync();
    final holidays = parseHolidayCalendar(ics);

    test('keeps public holidays, drops observances', () {
      expect(holidays.map((h) => h.name), contains('Eid al-Fitr'));
      expect(holidays.map((h) => h.name), isNot(contains('Ramadan Start')));
    });

    test('marks religious dates not yet confirmed as tentative', () {
      final eid = holidays.firstWhere((h) => h.name == 'Eid al-Fitr');
      expect(eid.date, DateTime.utc(2027, 3, 9));
      expect(eid.tentative, isTrue);
      final revolution = holidays.firstWhere(
        (h) => h.date == DateTime.utc(2026, 12, 17),
      );
      expect(revolution.tentative, isFalse);
    });

    test('a holiday gets the Sunday service', () {
      // Thursday 17 December 2026.
      expect(dayTypeOf(DateTime.utc(2026, 12, 17), holidays), DayType.sunday);
      expect(dayTypeOf(DateTime.utc(2026, 12, 16), holidays), DayType.weekday);
      expect(dayTypeOf(DateTime.utc(2026, 12, 19), holidays), DayType.saturday);
      expect(dayTypeOf(DateTime.utc(2026, 12, 20), holidays), DayType.sunday);
      // A religious holiday only the calendar knows: Eid, Tuesday 9 March 2027.
      expect(dayTypeOf(DateTime.utc(2027, 3, 9), holidays), DayType.sunday);
      expect(
        dayTypeOf(DateTime.utc(2027, 3, 9), fixedHolidays(2027)),
        DayType.weekday,
      );
    });
  });

  group('live feed', () {
    final feed = [
      for (final e in jsonDecode(
        File('test/fixtures/live_feed.json').readAsStringSync(),
      ) as List)
        LiveTrain.fromJson(e as Map<String, dynamic>),
    ];
    final reports = liveReports(feed, timetable);

    test('parses every entry', () {
      expect(feed, isNotEmpty);
      expect(feed.where((t) => t.suburban), isNotEmpty);
    });

    test('matches trains by line and number', () {
      final lines = {for (final id in reports.keys) timetable.train(id)!.line};
      expect(lines, everyElement(isIn(['erriadh', 'sahel'])));
      // Jedeida's 639 is not Gobaa's.
      expect(reports.keys.where((id) => id.startsWith('gobaa')), isEmpty);
    });

    test('163: 10 min late at Borj Cedria, until it should have arrived', () {
      final id = timetable.trainByNumber('erriadh', 163)!.id;
      final r = reports[id]!;
      expect(r.status, LiveStatus.running);
      expect(r.delay, 10);
      expect(r.seenAt, 'Borj Cedria');
      expect(r.seenTime, minuteOf('12:27'));
      expect(r.isCurrent(minuteOf('12:41').toDouble()), isTrue);
      expect(r.isCurrent(minuteOf('12:42').toDouble()), isFalse);
    });

    test('route names map to our lines', () {
      expect(lineOfRoute('TUNIS - ERRIADH'), 'erriadh');
      expect(
        lineOfRoute('SOUSSE BAB JEDID - MAHDIA ZONE TOURISTIQUE'),
        'sahel',
      );
      expect(lineOfRoute('TUNIS - GHARDIMAOU'), isNull);
    });
  });

  group('timetable repository', () {
    final bundled = File('assets/data/timetable.json').readAsStringSync();

    test('uses the bundled copy first, then the cached one', () async {
      final cache = MemoryCache();
      final repo = TimetableRepository(
        cache: cache,
        bundled: () async => bundled,
        remote: _FakeRemote(timetable, 'newer'),
      );
      final first = await repo.local();
      expect(first.source, TimetableSource.bundled);

      final newer = await repo.fetchNewer(first.timetable);
      expect(newer?.version, 'newer');
      final second = await repo.local();
      expect(second.source, TimetableSource.cache);
      expect(second.timetable.version, 'newer');
      expect(await repo.fetchNewer(second.timetable), isNull);
    });

    test('keeps the local copy when Firestore has no timetable', () async {
      final repo = TimetableRepository(
        cache: MemoryCache(),
        bundled: () async => bundled,
        remote: _FakeRemote(timetable, null),
      );
      expect(await repo.fetchNewer(timetable), isNull);
    });
  });
}

class _FakeRemote implements TimetableRemote {
  _FakeRemote(this.base, this.version);

  final Timetable base;
  final String? version;

  @override
  Future<String?> latestVersion() async => version;

  @override
  Future<Timetable> download(String version) async =>
      Timetable.fromJson({...base.toJson(), 'version': version});
}
