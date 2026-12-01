import 'timetable.dart';

/// The track between consecutive stops of each line (from OpenStreetMap), and
/// where along it a train is.
class Tracks {
  Tracks(Map<String, dynamic> json)
    : _paths = {
        for (final line in json.entries)
          for (final path in (line.value as Map<String, dynamic>).entries)
            '${line.key}/${path.key}': _Path([
              for (final p in path.value as List)
                (((p as List)[0] as num).toDouble(), (p[1] as num).toDouble()),
            ]),
      };

  final Map<String, _Path> _paths;

  /// Every segment of a line, to draw it.
  Iterable<List<(double, double)>> segments(String lineId) sync* {
    for (final e in _paths.entries) {
      if (e.key.startsWith('$lineId/')) yield e.value.points;
    }
  }

  /// The position [fraction] (0–1) of the way from [from] to [to] on
  /// [lineId], or `null` when that stretch isn't known.
  (double, double)? along(
    String lineId,
    String from,
    String to,
    double fraction,
  ) {
    return _paths['$lineId/$from|$to']?.at(fraction);
  }

  /// The stretch's length in metres.
  double? length(String lineId, String from, String to) =>
      _paths['$lineId/$from|$to']?.total;
}

class _Path {
  _Path(this.points) {
    var sum = 0.0;
    _distances.add(0);
    for (var i = 1; i < points.length; i++) {
      sum += metres(
        points[i - 1].$1,
        points[i - 1].$2,
        points[i].$1,
        points[i].$2,
      );
      _distances.add(sum);
    }
  }

  final List<(double, double)> points;
  final _distances = <double>[];

  double get total => _distances.isEmpty ? 0 : _distances.last;

  (double, double) at(double fraction) {
    if (points.length == 1) return points.first;
    final target = total * fraction.clamp(0.0, 1.0);
    for (var i = 1; i < points.length; i++) {
      if (target <= _distances[i]) {
        final span = _distances[i] - _distances[i - 1];
        final t = span > 0 ? (target - _distances[i - 1]) / span : 0.0;
        final a = points[i - 1], b = points[i];
        return (a.$1 + (b.$1 - a.$1) * t, a.$2 + (b.$2 - a.$2) * t);
      }
    }
    return points.last;
  }
}
