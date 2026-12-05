import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/camera/photo_capture.dart';
import '../../../core/location/check_in.dart';
import '../../../core/location/location_service.dart';
import '../../../core/sync/client_id.dart';
import '../../plan/data/plan_models.dart' show dateOnly, isoDate;
import '../data/delivery_models.dart';
import '../data/sales_repository.dart';

class PharmacyVisitState {
  const PharmacyVisitState({
    required this.pharmacy,
    required this.radiusM,
    this.visit,
    this.checks = const {},
    this.note = '',
    this.locating = false,
    this.problem,
    this.far,
    this.counts = const {},
    this.shelfPhoto,
    this.cameraDenied = false,
  });

  final Pharmacy pharmacy;
  final int radiusM;

  /// Null until the rep checks in.
  final PharmacyVisit? visit;
  final Set<VisitCheck> checks;
  final String note;
  final bool locating;
  final LocationResult? problem;
  final FarCheckIn? far;

  /// Packs counted on the shelf per product; absent = not counted.
  final Map<String, int> counts;
  final Photo? shelfPhoto;
  final bool cameraDenied;

  bool get checkedIn => visit != null;

  PharmacyVisitState copyWith({
    PharmacyVisit? visit,
    Set<VisitCheck>? checks,
    String? note,
    bool? locating,
    LocationResult? Function()? problem,
    FarCheckIn? Function()? far,
    Map<String, int>? counts,
    Photo? shelfPhoto,
    bool? cameraDenied,
  }) => PharmacyVisitState(
    pharmacy: pharmacy,
    radiusM: radiusM,
    visit: visit ?? this.visit,
    checks: checks ?? this.checks,
    note: note ?? this.note,
    locating: locating ?? this.locating,
    problem: problem == null ? this.problem : problem(),
    far: far == null ? this.far : far(),
    counts: counts ?? this.counts,
    shelfPhoto: shelfPhoto ?? this.shelfPhoto,
    cameraDenied: cameraDenied ?? this.cameraDenied,
  );
}

/// A sales rep visit to a pharmacy (SR-03): check-in within the zone, then
/// three checks, the packs on the shelf, a shelf photo and a note
/// (AXILR-131). Both steps are queued, so it works offline.
class PharmacyVisitCubit extends Cubit<PharmacyVisitState> {
  PharmacyVisitCubit({
    required this._repo,
    required this._location,
    this._camera,
    required Pharmacy pharmacy,
    required int radiusM,
    PharmacyVisit? visit,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(
         PharmacyVisitState(
           pharmacy: pharmacy,
           radiusM: radiusM,
           visit: visit,
           checks: visit?.checks ?? const {},
           note: visit?.note ?? '',
           counts: visit?.availability ?? const {},
         ),
       );

  final SalesRepository _repo;
  final LocationService _location;
  final DateTime Function() _clock;
  final PhotoCapture? _camera;

  /// The most packs counted for one product; a typo guard.
  static const maxCount = 9999;

  Future<void> checkIn() async {
    if (state.locating || state.checkedIn) return;
    emit(state.copyWith(locating: true, problem: () => null, far: () => null));
    final attempt = await attemptCheckIn(
      _location,
      lat: state.pharmacy.lat,
      lng: state.pharmacy.lng,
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
    final now = _clock();
    final visit = PharmacyVisit(
      id: newClientId(),
      pharmacyId: state.pharmacy.id,
      day: isoDate(dateOnly(now)),
      checkIn: CheckIn(
        at: now,
        lat: fix.lat,
        lng: fix.lng,
        accuracyM: fix.accuracyM,
        distanceM: distance,
        mocked: fix.mocked,
        farReason: reason,
      ),
    );
    await _repo.checkInPharmacy(visit);
    if (!isClosed) {
      emit(state.copyWith(visit: visit, locating: false, far: () => null));
    }
  }

  void toggle(VisitCheck check) {
    final checks = {...state.checks};
    if (!checks.remove(check)) checks.add(check);
    emit(state.copyWith(checks: checks));
  }

  void setNote(String note) => emit(state.copyWith(note: note));

  /// Sets the shelf count of [productId]; null clears it (not counted).
  void setCount(String productId, int? qty) {
    final counts = {...state.counts};
    if (qty == null) {
      counts.remove(productId);
    } else {
      counts[productId] = qty.clamp(0, maxCount);
    }
    emit(state.copyWith(counts: counts));
  }

  /// Steps the count; from "not counted", minus means 0 (not on the
  /// shelf) and plus means 1.
  void step(String productId, int by) {
    final now = state.counts[productId];
    setCount(productId, now == null ? (by > 0 ? 1 : 0) : now + by);
  }

  Future<void> takeShelfPhoto() async {
    final camera = _camera;
    if (camera == null) return;
    final result = await camera.take();
    if (isClosed) return;
    switch (result) {
      case PhotoTaken(:final photo):
        emit(state.copyWith(shelfPhoto: photo, cameraDenied: false));
      case PhotoDenied():
        emit(state.copyWith(cameraDenied: true));
      case PhotoCancelled():
        break;
    }
  }

  /// Queues the form; false before check-in or when already saved.
  Future<bool> save() async {
    final visit = state.visit;
    if (visit == null || visit.done) return false;
    await _repo.savePharmacyVisit(
      visit.copyWith(
        checks: state.checks,
        note: state.note,
        availability: state.counts,
      ),
      _clock(),
      shelfPhoto: state.shelfPhoto,
    );
    return true;
  }
}
