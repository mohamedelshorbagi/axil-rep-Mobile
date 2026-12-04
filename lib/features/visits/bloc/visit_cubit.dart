import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/audio/voice_recorder.dart';
import '../../../core/location/location_service.dart';
import '../../../core/sync/client_id.dart';
import '../../plan/data/plan_models.dart';
import '../data/visit_models.dart';
import '../data/visit_repository.dart';

/// A check-in outside the zone, waiting for the rep's reason.
class FarCheckIn {
  const FarCheckIn({required this.fix, required this.distanceM});

  final LocationFix fix;
  final double distanceM;
}

class VisitState {
  const VisitState({
    required this.visit,
    required this.account,
    required this.radiusM,
    this.products = const [],
    this.locating = false,
    this.problem,
    this.far,
    this.recording = false,
    this.recordSeconds = 0,
    this.micDenied = false,
  });

  final VisitRecord visit;
  final PlanAccount? account;
  final int radiusM;
  final List<Product> products;

  /// Waiting for a GPS fix.
  final bool locating;

  /// Why there is no fix (denied, off, unavailable).
  final LocationResult? problem;
  final FarCheckIn? far;
  final bool recording;
  final int recordSeconds;
  final bool micDenied;

  bool get checkedIn => visit.checkIn != null;

  VisitState copyWith({
    VisitRecord? visit,
    List<Product>? products,
    bool? locating,
    LocationResult? Function()? problem,
    FarCheckIn? Function()? far,
    bool? recording,
    int? recordSeconds,
    bool? micDenied,
  }) => VisitState(
    visit: visit ?? this.visit,
    account: account,
    radiusM: radiusM,
    products: products ?? this.products,
    locating: locating ?? this.locating,
    problem: problem == null ? this.problem : problem(),
    far: far == null ? this.far : far(),
    recording: recording ?? this.recording,
    recordSeconds: recordSeconds ?? this.recordSeconds,
    micDenied: micDenied ?? this.micDenied,
  );
}

/// One visit: GPS check-in (MR-07), then the report (MR-08) with voice
/// notes, saved on the phone and queued for the BE.
class VisitCubit extends Cubit<VisitState> {
  VisitCubit({
    required this._repo,
    required this._location,
    required this._recorder,
    required VisitRecord visit,
    required PlanAccount? account,
    required int radiusM,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(VisitState(visit: visit, account: account, radiusM: radiusM)) {
    _products = _repo.watchProducts().listen(
      (p) => emit(
        state.copyWith(products: [...p]..sort((a, b) => a.id.compareTo(b.id))),
      ),
    );
  }

  /// Longest voice note; the recording stops by itself.
  static const maxVoiceSeconds = 120;

  final VisitRepository _repo;
  final LocationService _location;
  final VoiceRecorder _recorder;
  final DateTime Function() _clock;
  late final StreamSubscription<List<Product>> _products;
  Timer? _ticker;

  Future<void> checkIn() async {
    if (state.locating || state.checkedIn) return;
    emit(state.copyWith(locating: true, problem: () => null, far: () => null));
    final result = await _location.current();
    if (isClosed) return;
    if (result is! LocationFix) {
      emit(state.copyWith(locating: false, problem: () => result));
      return;
    }
    final account = state.account;
    final lat = account?.lat, lng = account?.lng;
    final distance = lat == null || lng == null
        ? null
        : distanceMeters(result.lat, result.lng, lat, lng);
    if (distance != null && distance > state.radiusM) {
      emit(
        state.copyWith(
          locating: false,
          far: () => FarCheckIn(fix: result, distanceM: distance),
        ),
      );
      return;
    }
    await _commit(result, distance, null);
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
    final visit = state.visit.copyWith(
      checkIn: CheckIn(
        at: _clock(),
        lat: fix.lat,
        lng: fix.lng,
        accuracyM: fix.accuracyM,
        distanceM: distance,
        mocked: fix.mocked,
        farReason: reason,
      ),
    );
    await _repo.checkIn(visit);
    if (!isClosed) {
      emit(state.copyWith(visit: visit, locating: false, far: () => null));
    }
  }

  Future<void> toggleProduct(String id) {
    final products = {...state.visit.products};
    if (!products.remove(id)) products.add(id);
    return _update(state.visit.copyWith(products: products));
  }

  Future<void> setFeedback(DoctorFeedback feedback) =>
      _update(state.visit.copyWith(feedback: feedback));

  Future<void> setNotes(String notes) =>
      _update(state.visit.copyWith(notes: notes));

  Future<void> startRecording() async {
    if (state.recording) return;
    if (!await _recorder.start()) {
      emit(state.copyWith(micDenied: true));
      return;
    }
    emit(state.copyWith(recording: true, recordSeconds: 0, micDenied: false));
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final s = state.recordSeconds + 1;
      emit(state.copyWith(recordSeconds: s));
      if (s >= maxVoiceSeconds) stopRecording();
    });
  }

  Future<void> stopRecording() async {
    if (!state.recording) return;
    _ticker?.cancel();
    final seconds = state.recordSeconds;
    emit(state.copyWith(recording: false));
    final clip = await _recorder.stop();
    if (clip == null || isClosed) return;
    final note = VoiceNote(
      id: newClientId(),
      seconds: seconds < 1 ? 1 : seconds,
      mime: clip.mime,
      audio: VoiceNote.encode(clip.bytes),
    );
    await _update(
      state.visit.copyWith(voiceNotes: [...state.visit.voiceNotes, note]),
    );
  }

  Future<void> removeVoiceNote(String id) => _update(
    state.visit.copyWith(
      voiceNotes: [
        for (final n in state.visit.voiceNotes)
          if (n.id != id) n,
      ],
    ),
  );

  /// Saves the report and queues it; false before check-in.
  Future<bool> finish() async {
    if (!state.checkedIn || state.visit.done) return false;
    if (state.recording) await stopRecording();
    await _repo.finish(state.visit, _clock());
    return true;
  }

  Future<void> _update(VisitRecord visit) async {
    emit(state.copyWith(visit: visit));
    if (visit.checkIn != null) await _repo.save(visit);
  }

  @override
  Future<void> close() async {
    _ticker?.cancel();
    if (state.recording) await _recorder.cancel();
    // Each visit screen gets its own recorder; release it with the screen.
    await _recorder.dispose();
    await _products.cancel();
    return super.close();
  }
}
