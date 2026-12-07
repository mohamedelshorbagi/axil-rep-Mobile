import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/sync/client_id.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../../core/sync/sync_database.dart' hide VisitRecord;
import '../../plan/data/plan_models.dart';
import '../../visits/data/visit_models.dart';
import 'doctor_models.dart';

/// Offline-first storage behind My doctors (AXILR-168).
///
/// - Doctors and linked pharmacies are the pulled `account` records; past
///   visits are pulled `visit_history` records plus the visits finished on
///   the phone.
/// - Suggestions to the manager go through the sync queue with a
///   client-generated ID, so they work offline and are never sent twice.
class DoctorRepository {
  DoctorRepository({required this._db, required this._sync});

  final SyncDatabase _db;
  final SyncCubit _sync;

  Stream<Map<String, Map<String, Object?>>> watchAccounts() =>
      _records('account');

  Stream<List<PastVisit>> watchHistory() => _records(
    'visit_history',
  ).map((rows) => [for (final json in rows.values) ?PastVisit.fromJson(json)]);

  /// Every visit on the phone, any day.
  Stream<List<VisitRecord>> watchVisitRecords() => _db
      .select(_db.visitRecords)
      .watch()
      .map(
        (rows) => [
          for (final r in rows) ?VisitRecord.fromJson(jsonDecode(r.data)),
        ],
      );

  /// Pending suggested changes to doctors (pulled `doctor_change`).
  Stream<List<PendingSuggestion>> watchChanges() =>
      _suggestions('doctor_change');

  /// Pending suggested new doctors (pulled `doctor_suggestion`).
  Stream<List<PendingSuggestion>> watchNewDoctors() =>
      _suggestions('doctor_suggestion');

  /// Joint visits asked of the manager (pulled `joint_visit_request`).
  Stream<List<DoctorAsk>> watchJointVisits() => _asks('joint_visit_request');

  /// Marketing activities waiting for approval (pulled
  /// `marketing_request`).
  Stream<List<DoctorAsk>> watchMarketing() => _asks('marketing_request');

  Stream<List<DoctorAsk>> _asks(String entity) => _records(entity).map(
    (rows) => [
      for (final json in rows.values)
        ?DoctorAsk.fromJson(json, joint: entity == 'joint_visit_request'),
    ],
  );

  Stream<List<PendingSuggestion>> _suggestions(String entity) =>
      _records(entity).map(
        (rows) => [
          for (final json in rows.values) ?PendingSuggestion.fromJson(json),
        ],
      );

  /// Open doctor requests (pulled `doctor_request` records).
  Stream<List<RequestStatus>> watchRequests() => _records('doctor_request').map(
    (rows) => [for (final json in rows.values) ?RequestStatus.fromJson(json)],
  );

  Stream<List<Product>> watchProducts() => _records('product').map(
    (rows) => [for (final e in rows.entries) Product.fromJson(e.key, e.value)],
  );

  Stream<List<ScheduledVisit>> watchSchedule(String day) =>
      (_db.select(_db.syncedRecords)
            ..where((r) => r.entity.equals('visit_day') & r.id.equals(day)))
          .watchSingleOrNull()
          .map((row) {
            final json = row == null ? null : jsonDecode(row.data);
            final visits = json is Map<String, Object?> ? json['visits'] : null;
            return [
              if (visits is List<Object?>)
                for (final v in visits) ?ScheduledVisit.fromJson(v),
            ];
          });

  /// Asks the manager to change [before] into [after]; nothing is queued
  /// when nothing changed. Returns whether a suggestion was queued.
  Future<bool> suggestChange(DoctorProfile before, DoctorProfile after) async {
    final changes = before.changesTo(after);
    if (changes.isEmpty) return false;
    await _sync.enqueue(DoctorOps.change, {
      'id': newClientId(),
      'accountId': before.id,
      'changes': changes,
    });
    return true;
  }

  /// Asks the manager to add a doctor.
  Future<void> suggestDoctor({
    required String name,
    required String specialty,
    required String place,
    String phone = '',
  }) => _sync.enqueue(DoctorOps.suggest, {
    'id': newClientId(),
    'name': name.trim(),
    'specialty': specialty.trim(),
    'place': place.trim(),
    if (phone.trim().isNotEmpty) 'phone': phone.trim(),
  });

  /// What the doctor asked for, outside a visit (MR-10, Normal): it is
  /// shown at the next visit.
  Future<void> addRequest({required String accountId, required String note}) =>
      _sync.enqueue(DoctorOps.request, {
        ...DoctorRequest(
          id: newClientId(),
          type: RequestType.other,
          note: note.trim(),
        ).toJson(),
        'accountId': accountId,
      });

  /// Asks the manager for a joint visit on [date] at [time] (`HH:mm`).
  Future<void> askJointVisit({
    required String accountId,
    required String note,
    required DateTime date,
    required String time,
  }) => _sync.enqueue(DoctorOps.jointVisit, {
    'id': newClientId(),
    'accountId': accountId,
    'note': note.trim(),
    'date': isoDate(date),
    'time': time,
  });

  /// Asks the manager to approve a marketing activity. The actual cost is
  /// recorded after the activity (MR-19, not in this app yet).
  Future<void> askMarketing({
    required String accountId,
    required MarketingType type,
    required List<String> productIds,
    required int estimateEgp,
    required DateTime date,
    required String purpose,
  }) => _sync.enqueue(DoctorOps.marketing, {
    'id': newClientId(),
    'accountId': accountId,
    'type': type.name,
    'products': productIds,
    'estimate': estimateEgp,
    'date': isoDate(date),
    'purpose': purpose.trim(),
  });

  Stream<Map<String, Map<String, Object?>>> _records(String entity) =>
      (_db.select(
        _db.syncedRecords,
      )..where((r) => r.entity.equals(entity))).watch().map(
        (rows) => {
          for (final r in rows)
            if (jsonDecode(r.data) case final Map<String, Object?> json)
              r.id: json,
        },
      );
}

/// Pharmacies are accounts too; [PlanAccount] is enough for them.
PlanAccount? pharmacyFrom(String id, Map<String, Object?>? json) =>
    json == null ? null : PlanAccount.fromJson(id, json);
