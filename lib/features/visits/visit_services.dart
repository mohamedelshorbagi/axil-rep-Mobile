import '../../core/audio/voice_recorder.dart';
import '../../core/location/location_service.dart';
import '../doctors/data/doctor_repository.dart';
import 'data/visit_repository.dart';

/// What the medical rep's Today tab needs (AXILR-82).
class VisitServices {
  const VisitServices({
    required this.repository,
    required this.location,
    required this.recorder,
    this.doctors,
  });

  final VisitRepository repository;
  final LocationService location;

  /// A new recorder for each visit screen.
  final VoiceRecorder Function() recorder;

  /// My doctors (AXILR-168); null keeps the Doctors tab a placeholder.
  final DoctorRepository? doctors;
}
