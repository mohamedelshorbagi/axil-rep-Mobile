import 'location_service.dart';

/// Where the rep stood at check-in (a doctor visit, a delivery or a
/// pharmacy visit). The phone measures; the BE recomputes and decides.
class CheckIn {
  const CheckIn({
    required this.at,
    this.lat,
    this.lng,
    this.accuracyM,
    this.distanceM,
    this.mocked = false,
    this.farReason,
  });

  final DateTime at;
  final double? lat;
  final double? lng;
  final double? accuracyM;

  /// Distance to the place; null when it has no map pin.
  final double? distanceM;
  final bool mocked;

  /// Why the rep checked in outside the zone; the supervisor sees it.
  final String? farReason;

  /// Far from the place or a mock location: the supervisor is told.
  bool get flagged => farReason != null || mocked;

  Map<String, Object?> toJson() => {
    'at': at.toUtc().toIso8601String(),
    'lat': lat,
    'lng': lng,
    'accuracyM': accuracyM,
    'distanceM': distanceM?.round(),
    'mocked': mocked,
    'farReason': farReason,
  };

  static CheckIn? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final at = DateTime.tryParse('${json['at']}');
    if (at == null) return null;
    double? d(String k) => switch (json[k]) {
      final num n => n.toDouble(),
      _ => null,
    };
    return CheckIn(
      at: at,
      lat: d('lat'),
      lng: d('lng'),
      accuracyM: d('accuracyM'),
      distanceM: d('distanceM'),
      mocked: json['mocked'] == true,
      farReason: json['farReason'] is String
          ? json['farReason']! as String
          : null,
    );
  }
}

/// A check-in outside the zone, waiting for the rep's reason.
class FarCheckIn {
  const FarCheckIn({required this.fix, required this.distanceM});

  final LocationFix fix;
  final double distanceM;
}

/// What one try at checking in gave.
sealed class CheckInAttempt {
  const CheckInAttempt();
}

/// Inside the zone, or the place has no pin ([distanceM] null).
class CheckInInside extends CheckInAttempt {
  const CheckInInside(this.fix, this.distanceM);

  final LocationFix fix;
  final double? distanceM;
}

/// Outside the zone: the rep must give a reason.
class CheckInOutside extends CheckInAttempt {
  const CheckInOutside(this.far);

  final FarCheckIn far;
}

/// No position: refused, switched off or no fix.
class CheckInNoFix extends CheckInAttempt {
  const CheckInNoFix(this.problem);

  final LocationResult problem;
}

/// Asks for the position once and measures it against the place
/// ([lat], [lng]) and its zone ([radiusM]).
Future<CheckInAttempt> attemptCheckIn(
  LocationService location, {
  required double? lat,
  required double? lng,
  required int radiusM,
}) async {
  final result = await location.current();
  if (result is! LocationFix) return CheckInNoFix(result);
  final distance = lat == null || lng == null
      ? null
      : distanceMeters(result.lat, result.lng, lat, lng);
  if (distance != null && distance > radiusM) {
    return CheckInOutside(FarCheckIn(fix: result, distanceM: distance));
  }
  return CheckInInside(result, distance);
}
