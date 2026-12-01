import 'timetable.dart';

/// A Tunisian public holiday, on which trains run the Sunday service.
class Holiday {
  const Holiday({
    required this.date,
    required this.name,
    this.tentative = false,
  });

  factory Holiday.fromJson(Map<String, dynamic> json) => Holiday(
    date: DateTime.parse(json['date'] as String),
    name: json['name'] as String,
    tentative: json['tentative'] as bool? ?? false,
  );

  /// The day, at midnight UTC.
  final DateTime date;

  /// The calendar's English name, without "(tentative)".
  final String name;

  /// Religious holidays depend on the moon: their date is confirmed shortly
  /// before, and the calendar is updated then.
  final bool tentative;

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String().substring(0, 10),
    'name': name,
    'tentative': tentative,
  };
}

/// The public holidays in Google's public calendar of Tunisian holidays (an
/// iCalendar file). Observances (Ramadan start, …) are left out: trains run
/// normally on those.
List<Holiday> parseHolidayCalendar(String ics) {
  // Long lines are folded: a line starting with a space continues the last.
  final unfolded = ics.replaceAll(RegExp(r'\r?\n[ \t]'), '');
  final holidays = <Holiday>[];
  for (final block in unfolded.split('BEGIN:VEVENT').skip(1)) {
    String? field(String name) {
      final match = RegExp(
        '^$name(?:;[^:\\r\\n]*)?:(.*)\$',
        multiLine: true,
      ).firstMatch(block);
      return match?.group(1)?.trim();
    }

    final start = field('DTSTART');
    final summary = field('SUMMARY');
    final description = field('DESCRIPTION') ?? '';
    if (start == null || summary == null || start.length < 8) continue;
    if (!description.startsWith('Public holiday')) continue;
    final date = DateTime.utc(
      int.parse(start.substring(0, 4)),
      int.parse(start.substring(4, 6)),
      int.parse(start.substring(6, 8)),
    );
    final tentative =
        summary.contains('(tentative)') || description.contains('tentative');
    holidays.add(
      Holiday(
        date: date,
        name: summary.replaceAll('(tentative)', '').trim(),
        tentative: tentative,
      ),
    );
  }
  holidays.sort((a, b) => a.date.compareTo(b.date));
  return holidays;
}

/// The holidays on fixed dates, used until the calendar has been downloaded
/// once. The religious ones move every year and only come from the calendar.
List<Holiday> fixedHolidays(int year) => [
  for (final (month, day, name) in const [
    (1, 1, 'New Year'),
    (1, 14, 'Revolution and Youth Day'),
    (3, 20, 'Independence Day'),
    (4, 9, "Martyrs' Day"),
    (5, 1, 'Labour Day'),
    (7, 25, 'Republic Day'),
    (8, 13, 'Women’s Day'),
    (10, 15, 'Evacuation Day'),
    (12, 17, 'Revolution and Youth Day'),
  ])
    Holiday(date: DateTime.utc(year, month, day), name: name),
];

/// The service a date gets: Sunday's on Sundays and public holidays.
DayType dayTypeOf(DateTime date, Iterable<Holiday> holidays) {
  final day = DateTime.utc(date.year, date.month, date.day);
  if (date.weekday == DateTime.sunday || holidays.any((h) => h.date == day)) {
    return DayType.sunday;
  }
  if (date.weekday == DateTime.saturday) return DayType.saturday;
  return DayType.weekday;
}

/// The holiday on [date], if there is one.
Holiday? holidayOn(DateTime date, Iterable<Holiday> holidays) {
  final day = DateTime.utc(date.year, date.month, date.day);
  for (final h in holidays) {
    if (h.date == day) return h;
  }
  return null;
}
