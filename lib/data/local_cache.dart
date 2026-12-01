import 'package:hive_ce/hive_ce.dart';

/// Text kept on the device between launches (Hive), so the app works
/// offline: the last timetable and the holiday calendar.
abstract interface class LocalCache {
  String? read(String key);
  Future<void> write(String key, String value);
}

class HiveCache implements LocalCache {
  HiveCache(this._box);

  static const boxName = 'cache';

  /// Opens the box. `Hive.initFlutter()` must have run.
  static Future<HiveCache> open() async =>
      HiveCache(await Hive.openBox<String>(boxName));

  final Box<String> _box;

  @override
  String? read(String key) => _box.get(key);

  @override
  Future<void> write(String key, String value) => _box.put(key, value);
}

/// For tests.
class MemoryCache implements LocalCache {
  MemoryCache([Map<String, String>? initial]) : _data = {...?initial};

  final Map<String, String> _data;

  @override
  String? read(String key) => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;
}
