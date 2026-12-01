import 'dart:math' as math;

/// The three kinds of service day the printed timetables tell apart.
/// [sunday] also covers public holidays.
enum DayType { weekday, saturday, sunday }

/// A suburban line, with the stations of each of its two directions in the
/// order a train reaches them.
class Line {
  const Line({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.region,
    required this.color,
    required this.stations,
    required this.directions,
  });

  factory Line.fromJson(Map<String, dynamic> json) => Line(
    id: json['id'] as String,
    name: json['name'] as String,
    nameAr: json['nameAr'] as String,
    region: json['region'] as String,
    color: int.parse((json['color'] as String).substring(1), radix: 16),
    stations: List<String>.from(json['stations'] as List),
    directions: [
      for (final d in json['directions'] as List)
        // Firestore stores each direction as {stations: [...]}; the bundled
        // file as a plain list.
        List<String>.from(d is Map ? d['stations'] as List : d as List),
    ],
  );

  final String id;
  final String name;
  final String nameAr;
  final String region;

  /// 0xRRGGBB.
  final int color;
  final List<String> stations;
  final List<List<String>> directions;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'nameAr': nameAr,
    'region': region,
    'color': '#${color.toRadixString(16).padLeft(6, '0')}',
    'stations': stations,
    'directions': directions,
  };
}

/// A stop of a line at a [Station].
class LineStop {
  const LineStop(this.line, this.station);

  final String line;

  /// The station's name on that line ("Tunis" on line E is "Tunis Ville").
  final String station;
}

/// A place a traveller can stand at. Stations of different lines at the same
/// place are one [Station] with several [lines].
class Station {
  const Station({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.lat,
    required this.lon,
    required this.region,
    required this.lines,
  });

  factory Station.fromJson(Map<String, dynamic> json) => Station(
    id: json['id'] as String,
    name: json['name'] as String,
    nameAr: json['nameAr'] as String,
    lat: (json['lat'] as num).toDouble(),
    lon: (json['lon'] as num).toDouble(),
    region: json['region'] as String,
    lines: [
      for (final l in json['lines'] as List)
        LineStop(l['line'] as String, l['station'] as String),
    ],
  );

  final String id;
  final String name;
  final String nameAr;
  final double lat;
  final double lon;
  final String region;
  final List<LineStop> lines;

  String localName(String languageCode) => languageCode == 'ar' ? nameAr : name;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'nameAr': nameAr,
    'lat': lat,
    'lon': lon,
    'region': region,
    'lines': [
      for (final l in lines) {'line': l.line, 'station': l.station},
    ],
  };
}

/// One train of the timetable: its times at each station of its direction,
/// in minutes after midnight, or -1 where it doesn't stop.
class Train {
  const Train({
    required this.id,
    required this.line,
    required this.direction,
    required this.number,
    required this.days,
    required this.times,
  });

  factory Train.fromJson(Map<String, dynamic> json) => Train(
    id: json['id'] as String,
    line: json['line'] as String,
    direction: (json['direction'] as num).toInt(),
    number: (json['number'] as num).toInt(),
    days: json['days'] as String,
    times: [for (final t in json['times'] as List) (t as num).toInt()],
  );

  final String id;
  final String line;
  final int direction;
  final int number;

  /// The printed day code: '-' every day, 'A' except Sundays and holidays,
  /// 'B' Sundays and holidays only, 'C' weekdays only, 'D' except Saturdays.
  /// Empty when none is printed, read as every day.
  final String days;
  final List<int> times;

  int get firstIndex => times.indexWhere((t) => t >= 0);
  int get lastIndex => times.lastIndexWhere((t) => t >= 0);

  Map<String, dynamic> toJson() => {
    'id': id,
    'line': line,
    'direction': direction,
    'number': number,
    'days': days,
    'times': times,
  };
}

/// Whether a train with the printed code [days] runs on [day].
bool runsOn(String days, DayType day) => switch (days) {
  'A' => day != DayType.sunday,
  'B' => day == DayType.sunday,
  'C' => day == DayType.weekday,
  'D' => day != DayType.saturday,
  _ => true,
};

/// A train boarding at a station.
class Departure {
  const Departure({
    required this.train,
    required this.stopIndex,
    required this.time,
    required this.terminus,
  });

  final Train train;

  /// The station's index in the train's direction.
  final int stopIndex;

  /// Minutes after midnight.
  final int time;
  final String terminus;
}

/// The trains of one line and direction that can be boarded at a station.
class DirectionDepartures {
  const DirectionDepartures({
    required this.line,
    required this.direction,
    required this.station,
    required this.towards,
    required this.departures,
  });

  final Line line;
  final int direction;
  final String station;

  /// Where most of these trains go.
  final String towards;
  final List<Departure> departures;

  /// The first departure at or after [minute], or `null` after the last one.
  Departure? nextAfter(num minute) {
    for (final d in departures) {
      if (d.time >= minute) return d;
    }
    return null;
  }
}

/// A stop of a train's run, for the train detail screen.
class TrainStop {
  const TrainStop({required this.station, required this.time});

  final String station;
  final int time;
}

/// The whole timetable, and the questions the app asks of it.
class Timetable {
  Timetable({
    required this.version,
    required this.validFrom,
    required this.validTo,
    required this.lines,
    required this.stations,
    required this.trains,
  }) : _lines = {for (final l in lines) l.id: l},
       _trains = {for (final t in trains) t.id: t};

  factory Timetable.fromJson(Map<String, dynamic> json) => Timetable(
    version: json['version'] as String,
    validFrom: json['validFrom'] as String,
    validTo: json['validTo'] as String,
    lines: [
      for (final l in json['lines'] as List)
        Line.fromJson(Map<String, dynamic>.from(l as Map)),
    ],
    stations: [
      for (final s in json['stations'] as List)
        Station.fromJson(Map<String, dynamic>.from(s as Map)),
    ],
    trains: [
      for (final t in json['trains'] as List)
        Train.fromJson(Map<String, dynamic>.from(t as Map)),
    ],
  );

  final String version;
  final String validFrom;
  final String validTo;
  final List<Line> lines;
  final List<Station> stations;
  final List<Train> trains;
  final Map<String, Line> _lines;
  final Map<String, Train> _trains;

  Map<String, dynamic> toJson() => {
    'version': version,
    'validFrom': validFrom,
    'validTo': validTo,
    'lines': [for (final l in lines) l.toJson()],
    'stations': [for (final s in stations) s.toJson()],
    'trains': [for (final t in trains) t.toJson()],
  };

  Line? line(String id) => _lines[id];
  Train? train(String id) => _trains[id];

  Station? station(String id) {
    for (final s in stations) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// The [Station] a line calls [name].
  Station? stationOnLine(String lineId, String name) {
    for (final s in stations) {
      if (s.lines.any((l) => l.line == lineId && l.station == name)) return s;
    }
    return null;
  }

  /// The train numbered [number] on [lineId] (numbers repeat across lines).
  Train? trainByNumber(String lineId, int number) {
    for (final t in trains) {
      if (t.line == lineId && t.number == number) return t;
    }
    return null;
  }

  List<String> directionStations(Train train) =>
      _lines[train.line]!.directions[train.direction];

  /// The stops [train] makes, in order.
  List<TrainStop> stopsOf(Train train) {
    final stations = directionStations(train);
    return [
      for (var i = 0; i < train.times.length; i++)
        if (train.times[i] >= 0)
          TrainStop(station: stations[i], time: train.times[i]),
    ];
  }

  String terminusOf(Train train) => directionStations(train)[train.lastIndex];
  String originOf(Train train) => directionStations(train)[train.firstIndex];

  /// The station nearest a position, with its distance in metres.
  (Station, double)? nearest(double lat, double lon) {
    (Station, double)? best;
    for (final s in stations) {
      final d = metres(lat, lon, s.lat, s.lon);
      if (best == null || d < best.$2) best = (s, d);
    }
    return best;
  }

  /// The trains that can be boarded at [station] on [day], by line and
  /// direction, earliest first. Trains ending their run there are left out,
  /// and so is a direction nobody boards in (the one into a terminus).
  List<DirectionDepartures> departuresAt(Station station, DayType day) {
    final groups = <DirectionDepartures>[];
    for (final stop in station.lines) {
      final line = _lines[stop.line];
      if (line == null) continue;
      for (var dir = 0; dir < line.directions.length; dir++) {
        final at = line.directions[dir].indexOf(stop.station);
        if (at < 0) continue;
        final found = <Departure>[];
        final ends = <String, int>{};
        for (final t in trains) {
          if (t.line != line.id || t.direction != dir) continue;
          if (t.times[at] < 0 || !runsOn(t.days, day)) continue;
          final last = t.lastIndex;
          if (last <= at) continue;
          final terminus = line.directions[dir][last];
          found.add(
            Departure(
              train: t,
              stopIndex: at,
              time: t.times[at],
              terminus: terminus,
            ),
          );
          ends[terminus] = (ends[terminus] ?? 0) + 1;
        }
        if (found.isEmpty) continue;
        found.sort((a, b) => a.time.compareTo(b.time));
        final towards = ends.entries
            .reduce((a, b) => b.value > a.value ? b : a)
            .key;
        groups.add(
          DirectionDepartures(
            line: line,
            direction: dir,
            station: stop.station,
            towards: towards,
            departures: found,
          ),
        );
      }
    }
    return groups;
  }

  /// Where [train] is at [minute] (with a fraction), by the timetable, or
  /// `null` when it isn't running then. Returns the stops it is between and
  /// how far along (0–1) it is.
  TrainProgress? progressOf(Train train, double minute) {
    final times = train.times;
    var previous = -1;
    final last = train.lastIndex;
    for (var i = 0; i < times.length; i++) {
      if (times[i] < 0) continue;
      if (previous >= 0) {
        final arrives = times[i];
        final leaves = times[previous];
        if ((leaves <= minute && minute < arrives) ||
            (i == last && minute.floor() == arrives)) {
          final span = (arrives - leaves).toDouble();
          final t = span > 0 ? ((minute - leaves) / span).clamp(0.0, 1.0) : 1.0;
          return TrainProgress(from: previous, to: i, fraction: t);
        }
      }
      previous = i;
    }
    return null;
  }

  /// Every train of [lineId] running at [minute] on [day]. [delayOf] moves a
  /// late train back along its run (one 5 minutes late is where the
  /// timetable had it 5 minutes ago); [cancelled] leaves trains out.
  List<(Train, TrainProgress, int)> running(
    String lineId,
    double minute,
    DayType day, {
    int Function(Train)? delayOf,
    bool Function(Train)? cancelled,
  }) {
    return [
      for (final t in trains)
        if (t.line == lineId &&
            runsOn(t.days, day) &&
            !(cancelled?.call(t) ?? false))
          if (progressOf(t, minute - (delayOf?.call(t) ?? 0)) case final p?)
            (t, p, delayOf?.call(t) ?? 0),
    ];
  }
}

/// Between which stops (indexes in the direction) a train is, and how far
/// along.
class TrainProgress {
  const TrainProgress({
    required this.from,
    required this.to,
    required this.fraction,
  });

  final int from;
  final int to;
  final double fraction;
}

/// Metres between two points, on a round Earth.
double metres(double lat1, double lon1, double lat2, double lon2) {
  double rad(double d) => d * math.pi / 180;
  final la1 = rad(lat1), la2 = rad(lat2);
  final h =
      math.pow(math.sin((la2 - la1) / 2), 2) +
      math.cos(la1) *
          math.cos(la2) *
          math.pow(math.sin(rad(lon2 - lon1) / 2), 2);
  return 2 * 6371000 * math.asin(math.sqrt(h));
}

/// "08:05" for 485.
String clock(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';
