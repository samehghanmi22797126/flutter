import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

/// Why the position isn't known.
enum LocationProblem { serviceOff, denied, deniedForever, unavailable }

/// The phone's position, or why there is none.
class LocationResult {
  const LocationResult.found(double this.lat, double this.lon) : problem = null;
  const LocationResult.failed(LocationProblem this.problem)
    : lat = null,
      lon = null;

  final double? lat;
  final double? lon;
  final LocationProblem? problem;
}

abstract interface class LocationService {
  Future<LocationResult> locate();
  Future<void> openSettings(LocationProblem problem);
}

class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationResult> locate() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationResult.failed(LocationProblem.serviceOff);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationResult.failed(LocationProblem.deniedForever);
    }
    if (permission == LocationPermission.denied) {
      return const LocationResult.failed(LocationProblem.denied);
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationResult.found(position.latitude, position.longitude);
    } on Exception {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        return LocationResult.found(last.latitude, last.longitude);
      }
      return const LocationResult.failed(LocationProblem.unavailable);
    }
  }

  @override
  Future<void> openSettings(LocationProblem problem) async {
    if (problem == LocationProblem.serviceOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => GeolocatorLocationService(),
);

/// The position, asked once; `ref.invalidate` asks again.
final locationProvider = FutureProvider<LocationResult>(
  (ref) => ref.watch(locationServiceProvider).locate(),
);
