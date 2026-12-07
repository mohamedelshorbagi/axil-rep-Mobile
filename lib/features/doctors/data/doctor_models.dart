import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../../core/sync/sync_cubit.dart';
import '../../plan/data/plan_models.dart';
import '../../visits/data/visit_models.dart';

/// Operation kinds the My doctors screens queue (proposed contract in
/// docs/INTEGRATION.md).
abstract final class DoctorOps {
  /// The rep asks the manager to change a doctor's profile.
  static const change = 'doctor.change';

  /// The rep asks the manager to add a doctor.
  static const suggest = 'doctor.suggest';
}

/// Doctor title as the BE codes it (`title` in the `account` record).
enum DoctorTitle { prof, aprof, lect, cons, spec, res, gp }

/// Patients a day, coded a (under 10) to d (over 40).
enum PatientLoad { a, b, c, d }

/// A doctor from the pulled `account` record with the profile facts the
/// My doctors screens show (MR-05/06). Every fact is optional: an older BE
/// record without them still lists the doctor.
@immutable
class DoctorProfile {
  const DoctorProfile({
    required this.account,
    this.title,
    this.universityStaff,
    this.patients,
    this.patientClasses = const [],
    this.prescriber,
    this.areas = const {},
    this.governorates = const {},
    this.phone,
    this.pharmacyIds = const [],
  });

  final PlanAccount account;
  final DoctorTitle? title;
  final bool? universityStaff;
  final PatientLoad? patients;

  /// Patient classes the doctor sees (A, B, C).
  final List<String> patientClasses;
  final bool? prescriber;
  final Map<String, String> areas;
  final Map<String, String> governorates;
  final String? phone;

  /// Linked pharmacies (`account` ids of type pharmacy).
  final List<String> pharmacyIds;

  String get id => account.id;
  String area(Locale l) => _pick(areas, l);
  String governorate(Locale l) => _pick(governorates, l);

  factory DoctorProfile.fromJson(String id, Map<String, Object?> json) {
    T? named<T extends Enum>(List<T> values, Object? v) =>
        values.where((e) => e.name == v).firstOrNull;
    return DoctorProfile(
      account: PlanAccount.fromJson(id, json),
      title: named(DoctorTitle.values, json['title']),
      universityStaff: json['universityStaff'] is bool
          ? json['universityStaff']! as bool
          : null,
      patients: named(PatientLoad.values, json['patientsPerDay']),
      patientClasses: _stringList(json['patientClasses']),
      prescriber: json['prescriber'] is bool
          ? json['prescriber']! as bool
          : null,
      areas: _strings(json['area']),
      governorates: _strings(json['governorate']),
      phone: switch (json['phone']) {
        final String p when p.trim().isNotEmpty => p.trim(),
        _ => null,
      },
      pharmacyIds: _stringList(json['pharmacies']),
    );
  }

  /// What a suggested change carries (`doctor.change` → `changes`).
  Map<String, Object?> changesTo(DoctorProfile other) => {
    if (other.title != title) 'title': other.title?.name,
    if (other.universityStaff != universityStaff)
      'universityStaff': other.universityStaff,
    if (other.patients != patients) 'patientsPerDay': other.patients?.name,
    if (!_sameList(other.patientClasses, patientClasses))
      'patientClasses': other.patientClasses,
    if (other.prescriber != prescriber) 'prescriber': other.prescriber,
    if (other.phone != phone) 'phone': other.phone ?? '',
    if (!_sameList(other.pharmacyIds, pharmacyIds))
      'pharmacies': other.pharmacyIds,
  };

  DoctorProfile copyWith({
    DoctorTitle? title,
    bool? universityStaff,
    PatientLoad? patients,
    List<String>? patientClasses,
    bool? prescriber,
    String? phone,
    List<String>? pharmacyIds,
  }) => DoctorProfile(
    account: account,
    title: title ?? this.title,
    universityStaff: universityStaff ?? this.universityStaff,
    patients: patients ?? this.patients,
    patientClasses: patientClasses ?? this.patientClasses,
    prescriber: prescriber ?? this.prescriber,
    areas: areas,
    governorates: governorates,
    phone: phone == null ? this.phone : (phone.trim().isEmpty ? null : phone),
    pharmacyIds: pharmacyIds ?? this.pharmacyIds,
  );
}

bool _sameList(List<String> a, List<String> b) =>
    a.length == b.length && a.toSet().containsAll(b);

String _pick(Map<String, String> m, Locale locale) =>
    m[locale.languageCode] ?? m['en'] ?? (m.isEmpty ? '' : m.values.first);

Map<String, String> _strings(Object? value) => {
  if (value is Map<String, Object?>)
    for (final e in value.entries)
      if (e.value is String) e.key: e.value! as String,
};

List<String> _stringList(Object? value) => [
  if (value is List<Object?>)
    for (final v in value)
      if (v is String) v,
];

/// One visit in a doctor's history: from the office (pulled
/// `visit_history`) or finished on this phone and maybe not sent yet.
@immutable
class PastVisit {
  const PastVisit({
    required this.id,
    required this.accountId,
    required this.date,
    this.productIds = const [],
    this.samples = 0,
    this.feedback,
    this.waiting = false,
  });

  final String id;
  final String accountId;
  final DateTime date;
  final List<String> productIds;
  final int samples;
  final DoctorFeedback? feedback;

  /// Finished here and still in the sync queue.
  final bool waiting;

  static PastVisit? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'], account = json['accountId'];
    final date = DateTime.tryParse('${json['date']}');
    if (id is! String || account is! String || date == null) return null;
    return PastVisit(
      id: id,
      accountId: account,
      date: date,
      productIds: _stringList(json['products']),
      samples: switch (json['samples']) {
        final int n when n >= 0 => n,
        _ => 0,
      },
      feedback: DoctorFeedback.values
          .where((f) => f.name == json['feedback'])
          .firstOrNull,
    );
  }

  /// A visit finished on the phone. Samples come with AXILR-169.
  factory PastVisit.fromRecord(VisitRecord r, {required bool waiting}) =>
      PastVisit(
        id: r.id,
        accountId: r.accountId,
        date: r.finishedAt!.toLocal(),
        productIds: r.products.toList()..sort(),
        feedback: r.feedback,
        waiting: waiting,
      );
}

/// History of all doctors: the office's records plus visits finished on
/// the phone (the phone's copy wins), newest first.
List<PastVisit> mergeHistory(
  List<PastVisit> pulled,
  List<VisitRecord> local,
  SyncStatus status,
) {
  final queued = {
    for (final op in status.operations)
      if (op.kind == 'visit.report')
        if (jsonDecode(op.payload) case {'id': final String id}) id,
  };
  final byId = {for (final v in pulled) v.id: v};
  for (final r in local) {
    if (r.finishedAt == null) continue;
    byId[r.id] = PastVisit.fromRecord(r, waiting: queued.contains(r.id));
  }
  return byId.values.toList()..sort((a, b) => b.date.compareTo(a.date));
}

/// A suggestion waiting for the manager: a change to a doctor or a new
/// doctor. Pulled as `pending`, or still in the queue.
@immutable
class PendingSuggestion {
  const PendingSuggestion({
    required this.id,
    this.accountId,
    this.name,
    this.waitingToSend = false,
  });

  final String id;

  /// The doctor a change is for; null for a new doctor.
  final String? accountId;

  /// The suggested doctor's name; null for a change.
  final String? name;
  final bool waitingToSend;

  static PendingSuggestion? fromJson(
    Object? json, {
    bool waitingToSend = false,
  }) {
    if (json is! Map<String, Object?>) return null;
    if (json['status'] case final String s when s != 'pending') return null;
    final id = json['id'];
    if (id is! String) return null;
    return PendingSuggestion(
      id: id,
      accountId: json['accountId'] is String
          ? json['accountId']! as String
          : null,
      name: json['name'] is String ? json['name']! as String : null,
      waitingToSend: waitingToSend,
    );
  }
}

/// Pulled pending suggestions plus the ones still queued.
List<PendingSuggestion> withQueuedSuggestions(
  List<PendingSuggestion> pulled,
  SyncStatus status,
) {
  final byId = {for (final s in pulled) s.id: s};
  for (final op in status.operations) {
    if (op.kind != DoctorOps.change && op.kind != DoctorOps.suggest) continue;
    final s = PendingSuggestion.fromJson(
      jsonDecode(op.payload),
      waitingToSend: true,
    );
    if (s != null) byId.putIfAbsent(s.id, () => s);
  }
  return byId.values.toList();
}
