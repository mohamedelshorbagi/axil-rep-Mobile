import 'dart:convert';

import 'package:drift/drift.dart';

import 'client_id.dart';
import 'sync_database.dart';

export 'sync_database.dart' show OperationStatus, SyncOperation;

/// Rep's choice for an operation in conflict.
const keepClientResolution = 'keepClient';

/// The outbox: every data change is written here first, then replayed to the
/// BE in [SyncOperation.seq] order by the sync engine.
class SyncQueue {
  SyncQueue(this._db, {DateTime Function()? clock, String Function()? newId})
    : _clock = clock ?? DateTime.now,
      _newId = newId ?? newClientId;

  final SyncDatabase _db;
  final DateTime Function() _clock;
  final String Function() _newId;

  /// Records a change made on the device; returns its client ID, which the
  /// feature keeps as the record's ID so later edits refer to it.
  Future<String> enqueue(String kind, Map<String, Object?> payload) async {
    final clientId = _newId();
    await _db
        .into(_db.syncOperations)
        .insert(
          SyncOperationsCompanion.insert(
            clientId: clientId,
            kind: kind,
            payload: jsonEncode(payload),
            createdAt: _clock().toUtc(),
          ),
        );
    return clientId;
  }

  /// Operations still to send, oldest first.
  Future<List<SyncOperation>> pending({int? limit}) {
    final query = _db.select(_db.syncOperations)
      ..where((o) => o.status.equalsValue(OperationStatus.pending))
      ..orderBy([(o) => OrderingTerm.asc(o.seq)]);
    if (limit != null) query.limit(limit);
    return query.get();
  }

  /// Everything not yet applied by the server, oldest first, for the sync
  /// centre.
  Stream<List<SyncOperation>> watchAll() => (_db.select(
    _db.syncOperations,
  )..orderBy([(o) => OrderingTerm.asc(o.seq)])).watch();

  /// The server applied it (or had already applied it): nothing left to do.
  Future<void> markApplied(String clientId) => (_db.delete(
    _db.syncOperations,
  )..where((o) => o.clientId.equals(clientId))).go();

  Future<void> markConflict(String clientId, Object? serverVersion) => _update(
    clientId,
    SyncOperationsCompanion(
      status: const Value(OperationStatus.conflict),
      serverVersion: Value(jsonEncode(serverVersion)),
    ),
  );

  Future<void> markRejected(String clientId, String? reason) => _update(
    clientId,
    SyncOperationsCompanion(
      status: const Value(OperationStatus.rejected),
      lastError: Value(reason),
    ),
  );

  /// Counts a failed attempt on operations that could not be delivered.
  Future<void> recordFailedAttempt(List<String> clientIds, String error) =>
      _db.transaction(() async {
        for (final id in clientIds) {
          await _db.customUpdate(
            'UPDATE sync_operations SET attempts = attempts + 1, '
            'last_error = ? WHERE client_id = ?',
            variables: [Variable.withString(error), Variable.withString(id)],
            updates: {_db.syncOperations},
          );
        }
      });

  /// Rep keeps their version of a conflict: send it again, telling the
  /// server to take it.
  Future<void> keepMine(String clientId) => _update(
    clientId,
    const SyncOperationsCompanion(
      status: Value(OperationStatus.pending),
      resolution: Value(keepClientResolution),
      serverVersion: Value(null),
    ),
  );

  /// Rep drops their change (conflict or rejection); the server copy stays.
  Future<void> discard(String clientId) => markApplied(clientId);

  Future<void> _update(String clientId, SyncOperationsCompanion values) =>
      (_db.update(
        _db.syncOperations,
      )..where((o) => o.clientId.equals(clientId))).write(values);
}
