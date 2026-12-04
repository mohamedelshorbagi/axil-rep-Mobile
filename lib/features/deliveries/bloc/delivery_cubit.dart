import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/camera/photo_capture.dart';
import '../../../core/location/check_in.dart';
import '../../../core/location/location_service.dart';
import '../data/delivery_models.dart';
import '../data/sales_repository.dart';

class DeliveryState {
  const DeliveryState({
    required this.delivery,
    required this.pharmacy,
    required this.radiusM,
    this.locating = false,
    this.problem,
    this.far,
    this.photo,
    this.photoDenied = false,
    this.photoMissing = false,
  });

  final Delivery delivery;
  final Pharmacy? pharmacy;
  final int radiusM;
  final bool locating;
  final LocationResult? problem;
  final FarCheckIn? far;

  /// The proof photo, kept in memory until the delivery is confirmed.
  final Photo? photo;
  final bool photoDenied;

  /// The rep tried to confirm without a photo.
  final bool photoMissing;

  bool get checkedIn => delivery.checkIn != null;

  DeliveryState copyWith({
    Delivery? delivery,
    bool? locating,
    LocationResult? Function()? problem,
    FarCheckIn? Function()? far,
    Photo? photo,
    bool? photoDenied,
    bool? photoMissing,
  }) => DeliveryState(
    delivery: delivery ?? this.delivery,
    pharmacy: pharmacy,
    radiusM: radiusM,
    locating: locating ?? this.locating,
    problem: problem == null ? this.problem : problem(),
    far: far == null ? this.far : far(),
    photo: photo ?? this.photo,
    photoDenied: photoDenied ?? this.photoDenied,
    photoMissing: photoMissing ?? this.photoMissing,
  );
}

/// One delivery (SR-09, SR-07): check-in at the pharmacy within the zone,
/// then the proof-of-delivery photo. No cash step (decision 2026-12-03).
class DeliveryCubit extends Cubit<DeliveryState> {
  DeliveryCubit({
    required this._repo,
    required this._location,
    required this._camera,
    required Delivery delivery,
    required Pharmacy? pharmacy,
    required int radiusM,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(
         DeliveryState(
           delivery: delivery,
           pharmacy: pharmacy,
           radiusM: radiusM,
         ),
       );

  final SalesRepository _repo;
  final LocationService _location;
  final PhotoCapture _camera;
  final DateTime Function() _clock;

  Future<void> checkIn() async {
    if (state.locating || state.checkedIn) return;
    emit(state.copyWith(locating: true, problem: () => null, far: () => null));
    final attempt = await attemptCheckIn(
      _location,
      lat: state.pharmacy?.lat,
      lng: state.pharmacy?.lng,
      radiusM: state.radiusM,
    );
    if (isClosed) return;
    switch (attempt) {
      case CheckInNoFix(:final problem):
        emit(state.copyWith(locating: false, problem: () => problem));
      case CheckInOutside(:final far):
        emit(state.copyWith(locating: false, far: () => far));
      case CheckInInside(:final fix, :final distanceM):
        await _commit(fix, distanceM, null);
    }
  }

  /// Checks in outside the zone; the reason goes to the supervisor.
  Future<void> confirmFar(String reason) async {
    final far = state.far;
    if (far == null || reason.trim().isEmpty) return;
    await _commit(far.fix, far.distanceM, reason.trim());
  }

  void cancelFar() => emit(state.copyWith(far: () => null));

  Future<void> openLocationSettings() => _location.openSettings();

  Future<void> _commit(
    LocationFix fix,
    double? distance,
    String? reason,
  ) async {
    final checkIn = CheckIn(
      at: _clock(),
      lat: fix.lat,
      lng: fix.lng,
      accuracyM: fix.accuracyM,
      distanceM: distance,
      mocked: fix.mocked,
      farReason: reason,
    );
    await _repo.checkInDelivery(state.delivery, checkIn);
    if (!isClosed) {
      emit(
        state.copyWith(
          delivery: state.delivery.copyWith(checkIn: checkIn),
          locating: false,
          far: () => null,
        ),
      );
    }
  }

  /// Opens the camera just in time.
  Future<void> takePhoto() async {
    final result = await _camera.take();
    if (isClosed) return;
    switch (result) {
      case PhotoTaken(:final photo):
        emit(
          state.copyWith(photo: photo, photoDenied: false, photoMissing: false),
        );
      case PhotoDenied():
        emit(state.copyWith(photoDenied: true));
      case PhotoCancelled():
        break;
    }
  }

  /// Queues the delivery with its photo; false while the photo is missing.
  Future<bool> confirm() async {
    if (!state.checkedIn || state.delivery.status == DeliveryStatus.delivered) {
      return false;
    }
    final photo = state.photo;
    if (photo == null) {
      emit(state.copyWith(photoMissing: true));
      return false;
    }
    await _repo.deliver(state.delivery, photo, _clock());
    return true;
  }
}
