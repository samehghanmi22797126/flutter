/// The time in Tunisia, whatever the phone's time zone: the timetables are in
/// Tunisian time (UTC+1, no daylight saving).
class TunisTime {
  TunisTime(DateTime instant)
    : wall = instant.toUtc().add(const Duration(hours: 1));

  factory TunisTime.now() => TunisTime(DateTime.now());

  /// The wall-clock time in Tunis, as a UTC [DateTime] (so it never shifts).
  final DateTime wall;

  /// The date, at midnight UTC.
  DateTime get date => DateTime.utc(wall.year, wall.month, wall.day);

  /// Minutes after midnight, with a fraction.
  double get minute =>
      wall.hour * 60 +
      wall.minute +
      wall.second / 60 +
      wall.millisecond / 60000;

  /// The instant [minute] minutes after midnight on [date] (a Tunis date).
  static DateTime instantAt(DateTime date, int minute) => DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).add(Duration(minutes: minute)).subtract(const Duration(hours: 1));
}
