import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/sync/client_id.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../plan/data/plan_models.dart';
import '../../visits/data/visit_models.dart';
import '../data/doctor_models.dart';
import '../data/doctor_repository.dart';

@immutable
class DoctorsState {
  const DoctorsState({
    required this.day,
    this.accounts = const {},
    this.pulledHistory = const [],
    this.records = const [],
    this.changes = const [],
    this.newDoctors = const [],
    this.requests = const [],
    this.asks = const [],
    this.products = const [],
    this.schedule = const [],
    this.sync = const SyncStatus(),
    this.query = '',
    this.visitClass,
    this.specialty,
    this.loaded = false,
  });

  /// Today, for Start visit.
  final DateTime day;
  final Map<String, Map<String, Object?>> accounts;
  final List<PastVisit> pulledHistory;

  /// Visits on the phone (any day).
  final List<VisitRecord> records;
  final List<PendingSuggestion> changes;
  final List<PendingSuggestion> newDoctors;
  final List<RequestStatus> requests;

  /// Pulled joint visit and marketing asks (pending only).
  final List<DoctorAsk> asks;
  final List<Product> products;
  final List<ScheduledVisit> schedule;
  final SyncStatus sync;

  /// Search text, class (A, B, C; null = all) and specialty (English name;
  /// null = all).
  final String query;
  final String? visitClass;
  final String? specialty;
  final bool loaded;

  /// Doctors only, by name.
  List<DoctorProfile> doctors(Locale locale) => [
    for (final e in accounts.entries)
      if (e.value['type'] != 'pharmacy') DoctorProfile.fromJson(e.key, e.value),
  ]..sort((a, b) => a.account.name(locale).compareTo(b.account.name(locale)));

  List<DoctorProfile> filtered(Locale locale) {
    final q = query.trim().toLowerCase();
    bool hit(Map<String, String> m) =>
        m.values.any((v) => v.toLowerCase().contains(q));
    return [
      for (final d in doctors(locale))
        if ((visitClass == null || d.account.accountClass == visitClass) &&
            (specialty == null || d.account.specialties['en'] == specialty) &&
            (q.isEmpty ||
                hit(d.account.names) ||
                hit(d.account.addresses) ||
                hit(d.areas)))
          d,
    ];
  }

  /// English specialty → localised name, for the filter chips.
  Map<String, String> specialties(Locale locale) => {
    for (final d in doctors(locale))
      if (d.account.specialties['en'] case final String en)
        en: d.account.specialty(locale),
  };

  DoctorProfile? doctor(String id) {
    final json = accounts[id];
    return json == null || json['type'] == 'pharmacy'
        ? null
        : DoctorProfile.fromJson(id, json);
  }

  PlanAccount? pharmacy(String id) => pharmacyFrom(id, accounts[id]);

  List<PastVisit> historyOf(String id) => [
    for (final v in mergeHistory(pulledHistory, records, sync))
      if (v.accountId == id) v,
  ];

  /// Open requests, including ones made here and not sent yet.
  List<RequestStatus> openRequestsOf(String id) {
    final pulled = {for (final r in requests) r.request.id};
    return [
      for (final r in requests)
        if (r.accountId == id && r.status == RequestState.open) r,
      for (final r in queuedRequests(sync))
        if (r.accountId == id && !pulled.contains(r.request.id)) r,
    ];
  }

  /// Joint visits and marketing activities waiting for the manager.
  List<DoctorAsk> asksOf(String id) => [
    for (final a in withQueuedAsks(asks, sync))
      if (a.accountId == id) a,
  ];

  /// Every doctor visit, pulled or on the phone, newest first (MR-14).
  List<PastVisit> get allHistory => [
    for (final v in mergeHistory(pulledHistory, records, sync))
      if (doctor(v.accountId) != null) v,
  ];

  /// The doctors a pharmacy is linked to (MR-13).
  List<DoctorProfile> linkedTo(String pharmacyId, Locale locale) => [
    for (final d in doctors(locale))
      if (d.pharmacyIds.contains(pharmacyId)) d,
  ];

  PastVisit? pastVisit(String doctorId, String visitId) =>
      historyOf(doctorId).where((v) => v.id == visitId).firstOrNull;

  bool changePending(String id) =>
      withQueuedSuggestions(changes, sync).any((s) => s.accountId == id);

  /// Suggested doctors still waiting for the manager.
  List<PendingSuggestion> get suggestedDoctors => [
    for (final s in withQueuedSuggestions(newDoctors, sync))
      if (s.accountId == null && s.name != null) s,
  ];

  String productName(String id, Locale locale) =>
      products.where((p) => p.id == id).firstOrNull?.name(locale) ?? id;

  DoctorsState copyWith({
    Map<String, Map<String, Object?>>? accounts,
    List<PastVisit>? pulledHistory,
    List<VisitRecord>? records,
    List<PendingSuggestion>? changes,
    List<PendingSuggestion>? newDoctors,
    List<RequestStatus>? requests,
    List<DoctorAsk>? asks,
    List<Product>? products,
    List<ScheduledVisit>? schedule,
    SyncStatus? sync,
    String? query,
    String? Function()? visitClass,
    String? Function()? specialty,
  }) => DoctorsState(
    day: day,
    accounts: accounts ?? this.accounts,
    pulledHistory: pulledHistory ?? this.pulledHistory,
    records: records ?? this.records,
    changes: changes ?? this.changes,
    newDoctors: newDoctors ?? this.newDoctors,
    requests: requests ?? this.requests,
    asks: asks ?? this.asks,
    products: products ?? this.products,
    schedule: schedule ?? this.schedule,
    sync: sync ?? this.sync,
    query: query ?? this.query,
    visitClass: visitClass == null ? this.visitClass : visitClass(),
    specialty: specialty == null ? this.specialty : specialty(),
    loaded: true,
  );
}

/// My doctors (MR-05) and the doctor profile (MR-06), from the pulled
/// records, so both work offline.
class DoctorsCubit extends Cubit<DoctorsState> {
  DoctorsCubit({
    required this._repo,
    required SyncCubit sync,
    DateTime Function()? clock,
  }) : super(DoctorsState(day: dateOnly((clock ?? DateTime.now)()))) {
    _subs = [
      _repo.watchAccounts().listen((a) => emit(state.copyWith(accounts: a))),
      _repo.watchHistory().listen(
        (h) => emit(state.copyWith(pulledHistory: h)),
      ),
      _repo.watchVisitRecords().listen((r) => emit(state.copyWith(records: r))),
      _repo.watchChanges().listen((c) => emit(state.copyWith(changes: c))),
      _repo.watchNewDoctors().listen(
        (c) => emit(state.copyWith(newDoctors: c)),
      ),
      _repo.watchRequests().listen((r) => emit(state.copyWith(requests: r))),
      _repo.watchJointVisits().listen((j) => _setAsks(j, joint: true)),
      _repo.watchMarketing().listen((m) => _setAsks(m, joint: false)),
      _repo.watchProducts().listen((p) => emit(state.copyWith(products: p))),
      _repo
          .watchSchedule(isoDate(state.day))
          .listen((s) => emit(state.copyWith(schedule: s))),
      sync.stream.listen((s) => emit(state.copyWith(sync: s))),
    ];
    emit(state.copyWith(sync: sync.state));
  }

  final DoctorRepository _repo;
  late final List<StreamSubscription<Object?>> _subs;

  void _setAsks(List<DoctorAsk> latest, {required bool joint}) => emit(
    state.copyWith(
      asks: [
        for (final a in state.asks)
          if (a.joint != joint) a,
        ...latest,
      ],
    ),
  );

  void search(String q) => emit(state.copyWith(query: q));
  void filterClass(String? c) => emit(state.copyWith(visitClass: () => c));
  void filterSpecialty(String? s) => emit(state.copyWith(specialty: () => s));

  /// The visit Start visit opens for [doctorId] today: one already begun,
  /// else the planned one, else an unplanned visit (MR-12).
  VisitRecord visitFor(String doctorId) {
    final day = isoDate(state.day);
    final today = [
      for (final r in state.records)
        if (r.day == day && r.accountId == doctorId) r,
    ];
    final open = today.where((r) => r.finishedAt == null).firstOrNull;
    if (open != null) return open;
    final done = {for (final r in today) r.scheduledId};
    final planned = state.schedule
        .where((s) => s.accountId == doctorId && !done.contains(s.id))
        .firstOrNull;
    return VisitRecord(
      id: newClientId(),
      day: day,
      accountId: doctorId,
      scheduledId: planned?.id,
    );
  }

  Future<bool> suggestChange(DoctorProfile before, DoctorProfile after) =>
      _repo.suggestChange(before, after);

  Future<void> suggestDoctor({
    required String name,
    required String specialty,
    required String place,
    String phone = '',
  }) => _repo.suggestDoctor(
    name: name,
    specialty: specialty,
    place: place,
    phone: phone,
  );

  Future<void> addRequest(String accountId, String note) =>
      _repo.addRequest(accountId: accountId, note: note);

  Future<void> askJointVisit({
    required String accountId,
    required String note,
    required DateTime date,
    required String time,
  }) => _repo.askJointVisit(
    accountId: accountId,
    note: note,
    date: date,
    time: time,
  );

  Future<void> askMarketing({
    required String accountId,
    required MarketingType type,
    required List<String> productIds,
    required int estimateEgp,
    required DateTime date,
    required String purpose,
  }) => _repo.askMarketing(
    accountId: accountId,
    type: type,
    productIds: productIds,
    estimateEgp: estimateEgp,
    date: date,
    purpose: purpose,
  );

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
