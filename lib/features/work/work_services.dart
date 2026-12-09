import '../../core/camera/photo_capture.dart';
import 'data/work_repository.dart';

/// What My targets and Expenses need (AXILR-115), for both roles.
class WorkServices {
  const WorkServices({required this.repository, required this.camera});

  final WorkRepository repository;

  /// Takes the receipt photo.
  final PhotoCapture camera;
}
