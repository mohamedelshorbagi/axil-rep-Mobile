import '../../core/camera/photo_capture.dart';
import '../../core/location/location_service.dart';
import 'data/sales_repository.dart';

/// What the sales rep's tabs need (AXILR-107).
class SalesServices {
  const SalesServices({
    required this.repository,
    required this.location,
    required this.camera,
  });

  final SalesRepository repository;
  final LocationService location;

  /// Takes the proof-of-delivery photo.
  final PhotoCapture camera;
}
