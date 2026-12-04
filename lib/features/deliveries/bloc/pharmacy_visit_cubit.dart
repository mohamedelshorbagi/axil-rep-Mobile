import 'package:flutter_bloc/flutter_bloc.dart';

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

  bool get checkedIn => visit != null;

  PharmacyVisitState copyWith({
    PharmacyVisit? visit,
    Set<VisitCheck>? checks,
    String? note,
    bool? locating,
    LocationResult? Function()? problem,
    FarCheckIn? Function()? far,
  }) => PharmacyVisitState(
    pharmacy: pharmacy,
    radiusM: radiusM,
    visit: visit ?? this.visit,
    checks: checks ?? this.checks,
    note: note ?? this.note,
    locating: locating ?? this.locating,
    problem: problem == null ? this.problem : problem(),
    far: far == null ? this.far : far(),
  );
}

/// A sales rep visit to a pharmacy (SR-03): check-in within the zone, then
/// three checks and a note. Both steps are queued, so it works offline.
class PharmacyVisitCubit extends Cubit<PharmacyVisitState> {
  PharmacyVisitCubit({
    required this._repo,
    required this._location,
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
         ),
       );

  final SalesRepository _repo;
  final LocationService _location;
  final DateTime Function() _clock;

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

  /// Queues the form; false before check-in or when already saved.
  Future<bool> save() async {
    final visit = state.visit;
    if (visit == null || visit.done) return false;
    await _repo.savePharmacyVisit(
      visit.copyWith(checks: state.checks, note: state.note),
      _clock(),
    );
    return true;
  }
}
