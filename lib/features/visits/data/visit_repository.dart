import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/sync/sync_cubit.dart';
import '../../../core/sync/sync_database.dart' hide VisitRecord;
import '../../plan/data/plan_models.dart';
import 'visit_models.dart';

/// Offline-first storage of the medical rep's visits (AXILR-82).
///
/// - The day's schedule (`visit_day`), doctors (`account`) and products
///   (`product`) arrive through the sync pull.
/// - A visit in progress lives in [VisitRecords] so the rep can leave it
///   and come back.
/// - Check-in and the finished report go through the sync queue with the
///   client-generated visit ID, so they work offline and never duplicate.
class VisitRepository {
  VisitRepository({required this._db, required this._sync});

  static const checkInKind = 'visit.checkin';
  static const reportKind = 'visit.report';
  static const voiceKind = 'visit.voice';

  final SyncDatabase _db;
  final SyncCubit _sync;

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
            ]..sort((a, b) => a.minutes.compareTo(b.minutes));
          });

  Stream<Map<String, PlanAccount>> watchAccounts() => _records('account').map(
    (rows) => {
      for (final (id, json) in rows) id: PlanAccount.fromJson(id, json),
    },
  );

  Stream<List<Product>> watchProducts() => _records(
    'product',
  ).map((rows) => [for (final (id, json) in rows) Product.fromJson(id, json)]);

  Stream<List<VisitRecord>> watchRecords(String day) =>
      (_db.select(
        _db.visitRecords,
      )..where((v) => v.day.equals(day))).watch().map(
        (rows) => [
          for (final r in rows) ?VisitRecord.fromJson(jsonDecode(r.data)),
        ],
      );

  Stream<VisitRecord?> watchRecord(String id) =>
      (_db.select(
        _db.visitRecords,
      )..where((v) => v.id.equals(id))).watchSingleOrNull().map(
        (r) => r == null ? null : VisitRecord.fromJson(jsonDecode(r.data)),
      );

  Future<void> save(VisitRecord visit) => _db
      .into(_db.visitRecords)
      .insertOnConflictUpdate(
        VisitRecordsCompanion.insert(
          id: visit.id,
          day: visit.day,
          data: jsonEncode(visit.toJson()),
          updatedAt: DateTime.now().toUtc(),
        ),
      );

  /// Records the check-in on the phone and queues it for the BE.
  Future<void> checkIn(VisitRecord visit) async {
    final checkIn = visit.checkIn!;
    await save(visit);
    await _sync.enqueue(checkInKind, {
      'id': visit.id,
      'accountId': visit.accountId,
      'scheduledId': visit.scheduledId,
      ...checkIn.toJson(),
    });
  }

  /// Queues the report and its voice notes; the audio is then dropped from
  /// the phone's visit copy (the queue holds it until it is sent).
  Future<void> finish(VisitRecord visit, DateTime at) async {
    await _sync.enqueue(reportKind, {
      'id': visit.id,
      'finishedAt': at.toUtc().toIso8601String(),
      'products': visit.products.toList()..sort(),
      'feedback': visit.feedback?.name,
      'notes': visit.notes.trim(),
      'voiceNotes': [for (final n in visit.voiceNotes) n.id],
    });
    for (final note in visit.voiceNotes) {
      await _sync.enqueue(voiceKind, {'visitId': visit.id, ...note.toJson()});
    }
    await save(visit.copyWith(finishedAt: at, voiceNotes: const <VoiceNote>[]));
  }

  Stream<List<(String, Map<String, Object?>)>> _records(String entity) =>
      (_db.select(
        _db.syncedRecords,
      )..where((r) => r.entity.equals(entity))).watch().map(
        (rows) => [
          for (final r in rows)
            if (jsonDecode(r.data) case final Map<String, Object?> json)
              (r.id, json),
        ],
      );
}
