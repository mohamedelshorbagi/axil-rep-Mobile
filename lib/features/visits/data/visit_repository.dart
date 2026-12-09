import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/sync/sync_cubit.dart';
import '../../../core/sync/sync_database.dart' hide VisitRecord;
import '../../decks/data/deck_models.dart';
import '../../plan/data/plan_models.dart';
import '../../samples/data/sample_repository.dart';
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
  static const reminderKind = 'reminder.create';
  static const reminderDoneKind = 'reminder.done';

  final SyncDatabase _db;
  final SyncCubit _sync;

  /// The sample bag and handouts (AXILR-169).
  late final samples = SampleRepository(db: _db, sync: _sync);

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

  /// The product decks pulled at sync, so they present offline (AXILR-112).
  Stream<List<Deck>> watchDecks() => _records('deck').map(
    (rows) =>
        [for (final (id, json) in rows) ?Deck.fromJson(id, json)]
          ..sort((a, b) => a.id.compareTo(b.id)),
  );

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

  /// Queues the report, its voice notes and the reminders set in it; the
  /// audio is then dropped from the phone's visit copy (the queue holds it
  /// until it is sent).
  Future<void> finish(VisitRecord visit, DateTime at) async {
    final products = visit.products.toList()..sort();
    await _sync.enqueue(reportKind, {
      'id': visit.id,
      'accountId': visit.accountId,
      'finishedAt': at.toUtc().toIso8601String(),
      'products': products,
      'ratings': {for (final p in products) p: visit.ratings[p]},
      'slideSeconds': {
        for (final p in products)
          if (visit.slideSeconds[p] case final List<int> s) p: s,
      },
      'feedback': visit.feedback?.name,
      'notes': visit.notes.trim(),
      'jointVisit': visit.joint,
      'requests': [for (final r in visit.requests) r.toJson()],
      'voiceNotes': [for (final n in visit.voiceNotes) n.id],
      'samples': [
        for (final e in visit.samples.entries)
          if (e.value > 0) {'productId': e.key, 'qty': e.value},
      ],
      'signature': visit.sampleUnits > 0 ? visit.signature?.toJson() : null,
      'availability': [
        for (final e in visit.availability.entries)
          {'productId': e.key, 'qty': e.value},
      ],
    });
    for (final note in visit.voiceNotes) {
      await _sync.enqueue(voiceKind, {'visitId': visit.id, ...note.toJson()});
    }
    for (final reminder in visit.reminders) {
      await _sync.enqueue(reminderKind, reminder.toJson());
    }
    await save(visit.copyWith(finishedAt: at, voiceNotes: const <VoiceNote>[]));
  }

  /// Reminders as the server has them (pulled `reminder` records).
  Stream<List<Reminder>> watchReminders() => _records('reminder')
      .map((rows) => [for (final (_, json) in rows) ?Reminder.fromJson(json)]);

  /// Doctor requests as the server has them (pulled `doctor_request`
  /// records), with their status.
  Stream<List<RequestStatus>> watchRequests() => _records('doctor_request').map(
    (rows) => [for (final (_, json) in rows) ?RequestStatus.fromJson(json)],
  );

  /// Marks a reminder done; queued, so it works offline.
  Future<void> completeReminder(Reminder reminder, DateTime at) =>
      _sync.enqueue(reminderDoneKind, {
        'id': reminder.id,
        'at': at.toUtc().toIso8601String(),
      });

  /// Reminders and requests still waiting in the queue, so the rep sees
  /// what they recorded offline at once.
  static ({
    List<Reminder> created,
    Set<String> done,
    List<RequestStatus> requests,
  })
  pending(SyncStatus status) {
    final created = <Reminder>[];
    final done = <String>{};
    final requests = <RequestStatus>[];
    for (final op in status.operations) {
      final payload = jsonDecode(op.payload);
      if (payload is! Map<String, Object?>) continue;
      switch (op.kind) {
        case reminderKind:
          if (Reminder.fromJson(payload) case final r?) created.add(r);
        case reminderDoneKind:
          if (payload['id'] case final String id) done.add(id);
        case reportKind:
          final account = payload['accountId'];
          if (account is! String) continue;
          if (payload['requests'] case final List<Object?> list) {
            for (final raw in list) {
              if (DoctorRequest.fromJson(raw) case final r?) {
                requests.add(
                  RequestStatus(
                    request: r,
                    accountId: account,
                    status: RequestState.sending,
                  ),
                );
              }
            }
          }
      }
    }
    return (created: created, done: done, requests: requests);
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
