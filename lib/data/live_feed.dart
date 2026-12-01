import 'dart:convert';

import 'package:http/http.dart' as http;

import 'timetable.dart';

/// SNCFT's live train list, the one behind "suivi des trains" on
/// sncft.com.tn. Public, no key.
const liveFeedUrl =
    'https://www.sncft.com.tn/wp-content/plugins/sncft-live-tracker/proxy.php';

enum LiveStatus { planned, running, done, cancelled }

/// One entry of the live list.
class LiveTrain {
  const LiveTrain({
    required this.id,
    required this.number,
    required this.suburban,
    required this.route,
    required this.routeAr,
    required this.status,
    required this.delay,
    this.lastStation,
    this.lastStationAr,
    this.nextStation,
    this.nextStationAr,
    this.arrivalPlanned,
    this.arrivalForecast,
    this.progress = 0,
  });

  factory LiveTrain.fromJson(Map<String, dynamic> json) => LiveTrain(
    id: '${json['id']}',
    number: '${json['num'] ?? ''}',
    suburban: json['unite'] == 'BL',
    route: '${json['name'] ?? ''}',
    routeAr: '${json['nameAr'] ?? json['name'] ?? ''}',
    status: switch (json['status']) {
      'EN_ROUTE' => LiveStatus.running,
      'TERMINATED' => LiveStatus.done,
      'CANCELLED' => LiveStatus.cancelled,
      _ => LiveStatus.planned,
    },
    delay: _nonNegative((json['delay'] as num?)?.toInt() ?? 0),
    lastStation: _text(json['curFr']),
    lastStationAr: _text(json['curAr']),
    nextStation: _text(json['nextFr']),
    nextStationAr: _text(json['nextAr']),
    arrivalPlanned: _text(json['arrivalPlan']),
    arrivalForecast: _text(json['arrivalForecast']),
    progress: ((json['prog'] as num?)?.toDouble() ?? 0).clamp(0, 100) / 100,
  );

  final String id;

  /// As printed: "163", "00TA014", "10/5/902".
  final String number;

  /// A suburban train (banlieue) rather than a main-line one.
  final bool suburban;
  final String route;
  final String routeAr;
  final LiveStatus status;

  /// Minutes late at [lastStation]; never negative.
  final int delay;

  /// The last station that recorded the train passing.
  final String? lastStation;
  final String? lastStationAr;
  final String? nextStation;
  final String? nextStationAr;

  /// "16:18", at the end of the run.
  final String? arrivalPlanned;
  final String? arrivalForecast;

  /// 0–1 along the run, by SNCFT's reckoning.
  final double progress;

  /// The train number without leading zeros, when it is a plain number.
  int? get plainNumber => int.tryParse(number.replaceFirst(RegExp('^0+'), ''));
}

int _nonNegative(int v) => v < 0 ? 0 : v;

String? _text(Object? value) {
  final s = value?.toString().trim();
  return (s == null || s.isEmpty || s == 'null') ? null : s;
}

/// Fetches the live list. Throws [LiveFeedException] when SNCFT can't be
/// reached or answers something unexpected.
class LiveFeedClient {
  LiveFeedClient(this._http);

  final http.Client _http;

  Future<List<LiveTrain>> fetch() async {
    final http.Response response;
    try {
      response = await _http
          .get(Uri.parse(liveFeedUrl), headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));
    } on Exception {
      throw const LiveFeedException(LiveFeedError.unreachable);
    }
    if (response.statusCode != 200) {
      throw const LiveFeedException(LiveFeedError.unreachable);
    }
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return [
        for (final e in decoded as List)
          if (e is Map) LiveTrain.fromJson(Map<String, dynamic>.from(e)),
      ];
    } on FormatException {
      throw const LiveFeedException(LiveFeedError.invalid);
    } on TypeError {
      throw const LiveFeedException(LiveFeedError.invalid);
    }
  }
}

enum LiveFeedError { unreachable, invalid }

class LiveFeedException implements Exception {
  const LiveFeedException(this.error);

  final LiveFeedError error;
}

/// What the live list says about one of our trains.
class LiveReport {
  const LiveReport({
    required this.status,
    required this.delay,
    required this.lastTime,
    this.seenAt,
    this.seenTime,
  });

  final LiveStatus status;
  final int delay;

  /// Our name of the station it last reported from.
  final String? seenAt;

  /// About when it passed there: our timetable's minute plus the delay.
  final int? seenTime;

  /// Its timetabled arrival at the end of its run.
  final int lastTime;

  /// Whether the report still says something at [minute]. SNCFT doesn't close
  /// an entry when the last station records nothing, so a delay only counts
  /// until the train should have arrived, late, with a margin. A cancellation
  /// holds all day.
  bool isCurrent(double minute) {
    if (status == LiveStatus.cancelled) return true;
    return minute <= lastTime + delay + (delay > 10 ? delay : 10);
  }
}

/// The live reports for our trains, by train id. Trains are matched by number
/// on the line their route names, since numbers repeat across lines.
Map<String, LiveReport> liveReports(List<LiveTrain> feed, Timetable timetable) {
  final reports = <String, LiveReport>{};
  for (final entry in feed) {
    final lineId = lineOfRoute(entry.route);
    final number = entry.plainNumber;
    if (lineId == null || number == null) continue;
    final train = timetable.trainByNumber(lineId, number);
    if (train == null) continue;
    final stations = timetable.directionStations(train);
    String? seenAt;
    int? seenTime;
    if (entry.status == LiveStatus.running || entry.status == LiveStatus.done) {
      seenAt = _ourStation(stations, train.times, entry.lastStation ?? '');
      if (seenAt != null) {
        seenTime = train.times[stations.indexOf(seenAt)] + entry.delay;
      }
    }
    reports[train.id] = LiveReport(
      status: entry.status,
      delay: entry.delay,
      seenAt: seenAt,
      seenTime: seenTime,
      lastTime: train.times[train.lastIndex],
    );
  }
  return reports;
}

/// Which of our lines a route name ("TUNIS - ERRIADH") is.
String? lineOfRoute(String route) {
  final name = normalizeName(route);
  for (final (word, line) in const [
    ('ERRIADH', 'erriadh'),
    ('MAHDIA', 'sahel'),
    ('BOUGATFA', 'bougatfa'),
    ('GOBAA', 'gobaa'),
  ]) {
    if (name.contains(word)) return line;
  }
  return null;
}

/// Upper case, no accents, letters and digits only.
String normalizeName(String name) {
  const fold = {
    'À': 'A', 'Â': 'A', 'Ä': 'A', 'Ç': 'C', 'É': 'E', 'È': 'E', 'Ê': 'E', //
    'Ë': 'E', 'Î': 'I', 'Ï': 'I', 'Ô': 'O', 'Ö': 'O', 'Ù': 'U', 'Û': 'U',
    'Ü': 'U',
  };
  final out = StringBuffer();
  for (final c in name.toUpperCase().split('')) {
    final f = fold[c] ?? c;
    if (RegExp(r'^[A-Z0-9]$').hasMatch(f)) out.write(f);
  }
  return out.toString();
}

/// Our name of the list's station [name], among those [times] stops at: the
/// same once normalized, or one the start of the other ("TUNIS" for "Tunis
/// Ville").
String? _ourStation(List<String> stations, List<int> times, String name) {
  final wanted = normalizeName(name);
  if (wanted.isEmpty) return null;
  String? loose;
  for (var i = 0; i < stations.length; i++) {
    if (times[i] < 0) continue;
    final ours = normalizeName(stations[i]);
    if (ours == wanted) return stations[i];
    if (loose == null && (ours.startsWith(wanted) || wanted.startsWith(ours))) {
      loose = stations[i];
    }
  }
  return loose;
}
