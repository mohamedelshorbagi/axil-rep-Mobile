import 'dart:math';

import 'package:geolocator/geolocator.dart';

/// What asking for the phone's position gave.
sealed class LocationResult {
  const LocationResult();
}

/// A position fix.
class LocationFix extends LocationResult {
  const LocationFix({
    required this.lat,
    required this.lng,
    required this.accuracyM,
    this.mocked = false,
  });

  final double lat;
  final double lng;
  final double accuracyM;

  /// The OS reports a mock-location provider (Android). Recorded and sent;
  /// the BE flags it for the supervisor.
  final bool mocked;
}

/// The rep refused location; [permanently] means only Settings can fix it.
class LocationDenied extends LocationResult {
  const LocationDenied({required this.permanently});

  final bool permanently;
}

/// Location is switched off on the phone.
class LocationOff extends LocationResult {
  const LocationOff();
}

/// No fix in time (indoors, no signal).
class LocationUnavailable extends LocationResult {
  const LocationUnavailable();
}

/// The phone's position, asked for just in time (at check-in).
abstract class LocationService {
  Future<LocationResult> current();

  /// Opens the app's settings so the rep can allow location.
  Future<void> openSettings();
}

/// Real GPS through geolocator.
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<LocationResult> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationOff();
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.denied:
          return const LocationDenied(permanently: false);
        case LocationPermission.deniedForever:
          return const LocationDenied(permanently: true);
        case LocationPermission.whileInUse:
        case LocationPermission.always:
        case LocationPermission.unableToDetermine:
          break;
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return LocationFix(
        lat: p.latitude,
        lng: p.longitude,
        accuracyM: p.accuracy,
        mocked: p.isMocked,
      );
    } on Exception {
      // Timeout or a platform error: the rep can try again.
      return const LocationUnavailable();
    }
  }

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();
}

/// Mock builds only: a fixed spot in the demo area, so the demo works on a
/// desk and in the browser. Never used against a real BE.
class DemoLocationService implements LocationService {
  const DemoLocationService({this.lat = demoLat, this.lng = demoLng});

  static const demoLat = 30.0590;
  static const demoLng = 31.3300;

  final double lat;
  final double lng;

  @override
  Future<LocationResult> current() async =>
      LocationFix(lat: lat, lng: lng, accuracyM: 12);

  @override
  Future<void> openSettings() async {}
}

/// Great-circle distance in metres (haversine, mean Earth radius).
double distanceMeters(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371000.0;
  double rad(double d) => d * pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      pow(sin(dLat / 2), 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * pow(sin(dLng / 2), 2);
  return 2 * r * asin(min(1, sqrt(a)));
}
