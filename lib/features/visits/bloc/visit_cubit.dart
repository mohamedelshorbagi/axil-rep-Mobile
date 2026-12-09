import 'dart:async';
import 'dart:ui' show Offset;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/audio/voice_recorder.dart';
import '../../../core/location/check_in.dart';
import '../../../core/location/location_service.dart';
import '../../../core/sync/client_id.dart';
import '../../decks/data/deck_models.dart';
import '../../plan/data/plan_models.dart';
import '../../samples/data/sample_models.dart';
import '../data/visit_models.dart';
import '../data/visit_repository.dart';

/// Why the visit cannot be finished yet (G7).
enum FinishProblem { noProduct, unrated, unsigned }

class VisitState {
  const VisitState({
    required this.visit,
    required this.account,
    required this.radiusM,
    this.products = const [],
    this.decks = const [],
    this.bag = SampleBag.empty,
    this.locating = false,
    this.problem,
    this.far,
    this.recording = false,
    this.recordSeconds = 0,
    this.micDenied = false,
    this.finishProblem,
  });

  final VisitRecord visit;
  final PlanAccount? account;
  final int radiusM;
  final List<Product> products;

  /// Decks on the phone for the products the rep presents (AXILR-112).
  final List<Deck> decks;

  /// The rep's sample bag, before this visit's samples (AXILR-169).
  final SampleBag bag;

  /// What is left of [productId] after the samples picked in this visit.
  int leftAfterVisit(String productId) =>
      bag.left(productId) - (visit.samples[productId] ?? 0);

  /// Waiting for a GPS fix.
  final bool locating;

  /// Why there is no fix (denied, off, unavailable).
  final LocationResult? problem;
  final FarCheckIn? far;
  final bool recording;
  final int recordSeconds;
  final bool micDenied;

  /// Set when the rep tried to finish an incomplete report.
  final FinishProblem? finishProblem;

  bool get checkedIn => visit.checkIn != null;

  /// What still blocks finishing: a doctor visit needs at least one product
  /// presented, and every product presented needs a 1 to 5 star rating.
  FinishProblem? get blocking {
    if (visit.products.isEmpty && !(account?.isPharmacy ?? false)) {
      return FinishProblem.noProduct;
    }
    if (visit.unratedProducts.isNotEmpty) return FinishProblem.unrated;
    if (visit.sampleUnits > 0 && visit.signature == null) {
      return FinishProblem.unsigned;
    }
    return null;
  }

  VisitState copyWith({
    VisitRecord? visit,
    List<Product>? products,
    List<Deck>? decks,
    SampleBag? bag,
    bool? locating,
    LocationResult? Function()? problem,
    FarCheckIn? Function()? far,
    bool? recording,
    int? recordSeconds,
    bool? micDenied,
    FinishProblem? Function()? finishProblem,
  }) => VisitState(
    visit: visit ?? this.visit,
    account: account,
    radiusM: radiusM,
    products: products ?? this.products,
    decks: decks ?? this.decks,
    bag: bag ?? this.bag,
    locating: locating ?? this.locating,
    problem: problem == null ? this.problem : problem(),
    far: far == null ? this.far : far(),
    recording: recording ?? this.recording,
    recordSeconds: recordSeconds ?? this.recordSeconds,
    micDenied: micDenied ?? this.micDenied,
    finishProblem: finishProblem == null ? this.finishProblem : finishProblem(),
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
    _decks = _repo.watchDecks().listen((d) => emit(state.copyWith(decks: d)));
    _bag = _repo.samples.watchBag().listen((b) => emit(state.copyWith(bag: b)));
  }

  /// Longest voice note; the recording stops by itself.
  static const maxVoiceSeconds = 120;

  final VisitRepository _repo;
  final LocationService _location;
  final VoiceRecorder _recorder;
  final DateTime Function() _clock;
  late final StreamSubscription<List<Product>> _products;
  late final StreamSubscription<List<Deck>> _decks;
  late final StreamSubscription<SampleBag> _bag;
  Timer? _ticker;

  Future<void> checkIn() async {
    if (state.locating || state.checkedIn) return;
    emit(state.copyWith(locating: true, problem: () => null, far: () => null));
    final attempt = await attemptCheckIn(
      _location,
      lat: state.account?.lat,
      lng: state.account?.lng,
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
    final ratings = {...state.visit.ratings};
    final slides = {...state.visit.slideSeconds};
    if (products.remove(id)) {
      ratings.remove(id);
      slides.remove(id);
    } else {
      products.add(id);
    }
    return _update(
      state.visit.copyWith(
        products: products,
        ratings: ratings,
        slideSeconds: slides,
      ),
    );
  }

  /// Records a deck presented: the seconds on each slide are added to the
  /// visit and the product counts as presented (AXILR-112).
  Future<void> savePresentation(String productId, List<int> seconds) {
    if (state.visit.done || seconds.every((s) => s <= 0)) {
      return Future.value();
    }
    final before = state.visit.slideSeconds[productId] ?? const <int>[];
    return _update(
      state.visit.copyWith(
        products: {...state.visit.products, productId},
        slideSeconds: {
          ...state.visit.slideSeconds,
          productId: addSlideSeconds(before, seconds),
        },
      ),
    );
  }

  /// 1 to 5 stars for a product presented (G7).
  Future<void> rate(String productId, int stars) {
    if (stars < 1 || stars > 5 || !state.visit.products.contains(productId)) {
      return Future.value();
    }
    return _update(
      state.visit.copyWith(ratings: {...state.visit.ratings, productId: stars}),
    );
  }

  /// Shows [productId] in Samples given, with 0 units for now.
  Future<void> addSampleProduct(String productId) {
    if (state.visit.samples.containsKey(productId) ||
        state.bag.line(productId) == null) {
      return Future.value();
    }
    return _update(
      state.visit.copyWith(samples: {...state.visit.samples, productId: 0}),
    );
  }

  /// Sets the units of [productId] handed out, within what is left in the
  /// bag (never below zero). A change needs the doctor to sign again.
  Future<void> setSample(String productId, int qty) {
    if (state.visit.done || state.bag.line(productId) == null) {
      return Future.value();
    }
    final max = state.bag.left(productId);
    final q = qty.clamp(0, max);
    if (q == (state.visit.samples[productId] ?? 0) &&
        state.visit.samples.containsKey(productId)) {
      return Future.value();
    }
    return _update(
      state.visit.copyWith(
        samples: {...state.visit.samples, productId: q},
        signature: () => null,
      ),
    );
  }

  Future<void> stepSample(String productId, int delta) =>
      setSample(productId, (state.visit.samples[productId] ?? 0) + delta);

  /// Units of [productId] on the pharmacy's shelf (MR-13), 0 to 9999.
  Future<void> setAvailability(String productId, int qty) {
    if (state.visit.done) return Future.value();
    return _update(
      state.visit.copyWith(
        availability: {
          ...state.visit.availability,
          productId: qty.clamp(0, 9999),
        },
      ),
    );
  }

  Future<void> stepAvailability(String productId, int delta) => setAvailability(
    productId,
    (state.visit.availability[productId] ?? 0) + delta,
  );

  /// The doctor signed for the samples on the pad.
  Future<void> sign(List<List<Offset>> strokes) {
    final signature = Signature(at: _clock(), strokes: strokes);
    if (signature.isEmpty || state.visit.sampleUnits == 0) {
      return Future.value();
    }
    return _update(state.visit.copyWith(signature: () => signature));
  }

  Future<void> setJoint(bool joint) =>
      _update(state.visit.copyWith(joint: joint));

  Future<void> addRequest(RequestType type, String note) => _update(
    state.visit.copyWith(
      requests: [
        ...state.visit.requests,
        DoctorRequest(id: newClientId(), type: type, note: note.trim()),
      ],
    ),
  );

  Future<void> removeRequest(String id) => _update(
    state.visit.copyWith(
      requests: [
        for (final r in state.visit.requests)
          if (r.id != id) r,
      ],
    ),
  );

  /// A follow-up for this doctor, due [days] from today.
  Future<void> addReminder(int days, String note) => _update(
    state.visit.copyWith(
      reminders: [
        ...state.visit.reminders,
        Reminder(
          id: newClientId(),
          accountId: state.visit.accountId,
          due: dateOnly(_clock()).add(Duration(days: days)),
          note: note.trim(),
          visitId: state.visit.id,
        ),
      ],
    ),
  );

  Future<void> removeReminder(String id) => _update(
    state.visit.copyWith(
      reminders: [
        for (final r in state.visit.reminders)
          if (r.id != id) r,
      ],
    ),
  );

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

  /// Saves the report and queues it; false before check-in or while the
  /// report is incomplete ([VisitState.blocking]).
  Future<bool> finish() async {
    if (!state.checkedIn || state.visit.done) return false;
    final problem = state.blocking;
    if (problem != null) {
      emit(state.copyWith(finishProblem: () => problem));
      return false;
    }
    if (state.recording) await stopRecording();
    await _repo.finish(state.visit, _clock());
    return true;
  }

  Future<void> _update(VisitRecord visit) async {
    // A warning already shown follows what still blocks finishing, and
    // goes away once the report is complete.
    final next = state.copyWith(visit: visit);
    emit(
      next.copyWith(
        finishProblem: () => next.finishProblem == null ? null : next.blocking,
      ),
    );
    if (visit.checkIn != null) await _repo.save(visit);
  }

  @override
  Future<void> close() async {
    _ticker?.cancel();
    if (state.recording) await _recorder.cancel();
    // Each visit screen gets its own recorder; release it with the screen.
    await _recorder.dispose();
    await _products.cancel();
    await _decks.cancel();
    await _bag.cancel();
    return super.close();
  }
}
