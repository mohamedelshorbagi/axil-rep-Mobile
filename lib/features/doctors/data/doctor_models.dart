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

  /// A doctor's request made outside a visit (MR-10, Normal): it becomes
  /// an open `doctor_request` shown at the next visit.
  static const request = 'doctor.request';

  /// The rep asks the manager for a joint visit (MR-10, My manager).
  static const jointVisit = 'doctor.jointVisit';

  /// A marketing activity for a doctor, approved by the manager (MR-10,
  /// Marketing).
  static const marketing = 'marketing.request';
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

/// A product presented in a past visit: the doctor's interest (1 to 5
/// stars) and the seconds spent on each slide of its deck.
@immutable
class PresentedProduct {
  const PresentedProduct({
    required this.productId,
    this.stars,
    this.slideSeconds = const [],
  });

  final String productId;
  final int? stars;
  final List<int> slideSeconds;

  static PresentedProduct? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['product'];
    if (id is! String) return null;
    return PresentedProduct(
      productId: id,
      stars: switch (json['stars']) {
        final int n when n >= 1 && n <= 5 => n,
        _ => null,
      },
      slideSeconds: [
        if (json['slideSeconds'] case final List<Object?> l)
          for (final v in l)
            if (v case final int n when n >= 0) n,
      ],
    );
  }
}

/// Samples handed out in a past visit, signed for by the doctor.
@immutable
class GivenSample {
  const GivenSample({
    required this.productId,
    required this.qty,
    this.signed = false,
  });

  final String productId;
  final int qty;
  final bool signed;

  static GivenSample? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['product'], qty = json['qty'];
    if (id is! String || qty is! int || qty < 1) return null;
    return GivenSample(productId: id, qty: qty, signed: json['signed'] == true);
  }
}

/// One visit in a doctor's history: from the office (pulled
/// `visit_history`) or finished on this phone and maybe not sent yet.
/// The details (MR-17) are optional: an older record shows the list row
/// only.
@immutable
class PastVisit {
  const PastVisit({
    required this.id,
    required this.accountId,
    required this.date,
    this.productIds = const [],
    this._samples = 0,
    this.feedback,
    this.waiting = false,
    this.time,
    this.distanceM,
    this.minutes,
    this.presented = const [],
    this.samplesGiven = const [],
    this.note = '',
    this.request,
    this.voiceSeconds,
  });

  final String id;
  final String accountId;
  final DateTime date;
  final List<String> productIds;
  final int _samples;
  final DoctorFeedback? feedback;

  /// Finished here and still in the sync queue.
  final bool waiting;

  /// Check-in time (`HH:mm`), distance to the clinic in metres and the
  /// minutes spent in the clinic.
  final String? time;
  final int? distanceM;
  final int? minutes;
  final List<PresentedProduct> presented;
  final List<GivenSample> samplesGiven;

  /// The rep's note on the visit.
  final String note;

  /// What the doctor asked for in this visit.
  final String? request;

  /// Length of the voice note, when there is one.
  final int? voiceSeconds;

  /// Units of samples given: the itemised list when there is one.
  int get samples => samplesGiven.isEmpty
      ? _samples
      : samplesGiven.fold(0, (sum, s) => sum + s.qty);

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
      time: switch (json['time']) {
        final String t when parseMinutes(t) != null => t,
        _ => null,
      },
      distanceM: _count(json['distanceM']),
      minutes: _count(json['minutes']),
      presented: [
        if (json['presented'] case final List<Object?> l)
          for (final p in l) ?PresentedProduct.fromJson(p),
      ],
      samplesGiven: [
        if (json['samplesGiven'] case final List<Object?> l)
          for (final s in l) ?GivenSample.fromJson(s),
      ],
      note: json['note'] is String ? (json['note']! as String).trim() : '',
      request: switch (json['request']) {
        final String r when r.trim().isNotEmpty => r.trim(),
        _ => null,
      },
      voiceSeconds: _count(json['voiceSeconds']),
    );
  }

  /// A visit finished on the phone, with the time per slide of each deck
  /// presented and the samples handed out.
  factory PastVisit.fromRecord(VisitRecord r, {required bool waiting}) {
    final checkIn = r.checkIn, finished = r.finishedAt!;
    final at = checkIn?.at.toLocal();
    final voice = r.voiceNotes.fold(0, (sum, v) => sum + v.seconds);
    final products = r.products.toList()..sort();
    return PastVisit(
      id: r.id,
      accountId: r.accountId,
      date: finished.toLocal(),
      productIds: products,
      feedback: r.feedback,
      waiting: waiting,
      time: at == null
          ? null
          : '${at.hour.toString().padLeft(2, '0')}:'
                '${at.minute.toString().padLeft(2, '0')}',
      distanceM: checkIn?.distanceM?.round(),
      minutes: checkIn == null
          ? null
          : finished.difference(checkIn.at).inMinutes.clamp(0, 24 * 60),
      presented: [
        for (final p in products)
          PresentedProduct(
            productId: p,
            stars: r.ratings[p],
            slideSeconds: r.slideSeconds[p] ?? const [],
          ),
      ],
      note: r.notes.trim(),
      request: switch ([
        for (final q in r.requests)
          if (q.note.trim().isNotEmpty) q.note.trim(),
      ]) {
        final List<String> notes when notes.isNotEmpty => notes.join(' · '),
        _ => null,
      },
      voiceSeconds: voice > 0 ? voice : null,
      samplesGiven: [
        for (final e in r.samples.entries)
          if (e.value > 0)
            GivenSample(
              productId: e.key,
              qty: e.value,
              signed: r.signature != null,
            ),
      ],
    );
  }
}

int? _count(Object? v) => switch (v) {
  final num n when n >= 0 => n.round(),
  _ => null,
};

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

/// Marketing activity types (MR-10, Marketing).
enum MarketingType { conf, lecture, gift, clinic, other }

/// Something asked of the manager for a doctor that waits for a decision:
/// a joint visit or a marketing activity. Pulled as `pending`, or still
/// in the queue.
@immutable
class DoctorAsk {
  const DoctorAsk({
    required this.id,
    required this.accountId,
    required this.joint,
    this.date,
    this.time,
    this.marketingType,
    this.waitingToSend = false,
  });

  final String id;
  final String accountId;

  /// A joint visit; otherwise a marketing activity.
  final bool joint;
  final DateTime? date;

  /// Joint visit time, `HH:mm`.
  final String? time;
  final MarketingType? marketingType;
  final bool waitingToSend;

  static DoctorAsk? fromJson(
    Object? json, {
    required bool joint,
    bool waitingToSend = false,
  }) {
    if (json is! Map<String, Object?>) return null;
    if (json['status'] case final String s when s != 'pending') return null;
    final id = json['id'], account = json['accountId'];
    if (id is! String || account is! String) return null;
    return DoctorAsk(
      id: id,
      accountId: account,
      joint: joint,
      date: DateTime.tryParse('${json['date']}'),
      time: json['time'] is String ? json['time']! as String : null,
      marketingType: MarketingType.values
          .where((t) => t.name == json['type'])
          .firstOrNull,
      waitingToSend: waitingToSend,
    );
  }
}

/// Pulled pending asks plus the ones still queued, oldest first.
List<DoctorAsk> withQueuedAsks(List<DoctorAsk> pulled, SyncStatus status) {
  final byId = {for (final a in pulled) a.id: a};
  for (final op in status.operations) {
    final joint = op.kind == DoctorOps.jointVisit;
    if (!joint && op.kind != DoctorOps.marketing) continue;
    final a = DoctorAsk.fromJson(
      jsonDecode(op.payload),
      joint: joint,
      waitingToSend: true,
    );
    if (a != null) byId.putIfAbsent(a.id, () => a);
  }
  return byId.values.toList();
}

/// Doctor requests made outside a visit that are still in the queue, shown
/// as open until the office has them.
List<RequestStatus> queuedRequests(SyncStatus status) => [
  for (final op in status.operations)
    if (op.kind == DoctorOps.request)
      if (jsonDecode(op.payload) case final Map<String, Object?> json)
        if (DoctorRequest.fromJson(json) case final request?)
          if (json['accountId'] case final String account)
            RequestStatus(
              request: request,
              accountId: account,
              status: RequestState.sending,
            ),
];
