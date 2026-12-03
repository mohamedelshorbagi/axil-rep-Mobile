import 'dart:convert';

import 'package:drift/drift.dart';

import '../auth/session.dart' show SessionExpiredException;
import '../networking/api_client.dart';
import 'sync_api.dart';
import 'sync_database.dart';
import 'sync_queue.dart';

/// How a sync run ended.
enum SyncOutcome {
  /// Everything pending was delivered (or parked for review) and server
  /// changes were pulled.
  done,

  /// The BE could not be reached; nothing was lost, retry later.
  offline,

  /// The BE answered with an error; retry later.
  serverError,

  /// The rep must sign in again before anything can be sent.
  sessionExpired,
}

class SyncRunResult {
  const SyncRunResult(
    this.outcome, {
    this.applied = 0,
    this.parked = 0,
    this.pulled = 0,
  });

  final SyncOutcome outcome;

  /// Operations the server stored (or had already stored).
  final int applied;

  /// Operations moved to conflict or rejected for the rep to review.
  final int parked;

  /// Server records received.
  final int pulled;
}

/// Replays the outbox to the BE in order, then pulls server changes.
///
/// Rules:
/// - Operations go in [SyncOperation.seq] order, in batches; the BE applies
///   each batch in order.
/// - A transport or server failure stops the run and leaves every operation
///   pending; nothing is skipped, so order is kept on the next run.
/// - A conflict or rejection is parked for the rep and the run goes on with
///   the next operations (assumed rule, to confirm: keep the rep's work and
///   show both versions).
/// - Client IDs make a repeated upload harmless: the BE answers `duplicate`.
class SyncEngine {
  SyncEngine({
    required this._db,
    required this._queue,
    required this._api,
    this.batchSize = 20,
  });

  static const pullCursorKey = 'pullCursor';
  static const _maxPullPages = 50;

  final SyncDatabase _db;
  final SyncQueue _queue;
  final SyncApi _api;
  final int batchSize;

  Future<SyncRunResult>? _running;

  /// Runs once; a call while a run is in progress joins that run.
  Future<SyncRunResult> run() =>
      _running ??= _run().whenComplete(() => _running = null);

  Future<SyncRunResult> _run() async {
    var applied = 0;
    var parked = 0;
    var pulled = 0;
    var batch = <SyncOperation>[];
    try {
      while (true) {
        batch = await _queue.pending(limit: batchSize);
        if (batch.isEmpty) break;
        final results = {for (final r in await _api.push(batch)) r.clientId: r};
        for (final op in batch) {
          final r = results[op.clientId];
          if (r == null) {
            // The BE skipped it: stop so later operations do not overtake it.
            throw const FormatException('No result for a pushed operation');
          }
          switch (r.status) {
            case PushStatus.applied:
            case PushStatus.duplicate:
              await _queue.markApplied(op.clientId);
              applied++;
            case PushStatus.conflict:
              await _queue.markConflict(op.clientId, r.serverVersion);
              parked++;
            case PushStatus.rejected:
              await _queue.markRejected(op.clientId, r.reason);
              parked++;
          }
        }
      }
      batch = const [];
      pulled = await _pull();
      return SyncRunResult(
        SyncOutcome.done,
        applied: applied,
        parked: parked,
        pulled: pulled,
      );
    } on SessionExpiredException {
      return SyncRunResult(
        SyncOutcome.sessionExpired,
        applied: applied,
        parked: parked,
      );
    } on NetworkException {
      await _failed(batch, 'network');
      return SyncRunResult(
        SyncOutcome.offline,
        applied: applied,
        parked: parked,
      );
    } on ApiException catch (e) {
      await _failed(batch, 'http ${e.statusCode}');
      return SyncRunResult(
        SyncOutcome.serverError,
        applied: applied,
        parked: parked,
      );
    } on FormatException {
      await _failed(batch, 'unexpected response');
      return SyncRunResult(
        SyncOutcome.serverError,
        applied: applied,
        parked: parked,
      );
    }
  }

  Future<void> _failed(List<SyncOperation> batch, String error) =>
      _queue.recordFailedAttempt([for (final o in batch) o.clientId], error);

  Future<int> _pull() async {
    var count = 0;
    var cursor = await _readMeta(pullCursorKey);
    for (var page = 0; page < _maxPullPages; page++) {
      final result = await _api.pull(cursor);
      await _db.transaction(() async {
        final now = DateTime.now().toUtc();
        for (final c in result.changes) {
          if (c.deleted) {
            await (_db.delete(_db.syncedRecords)
                  ..where((r) => r.entity.equals(c.entity) & r.id.equals(c.id)))
                .go();
          } else {
            await _db
                .into(_db.syncedRecords)
                .insertOnConflictUpdate(
                  SyncedRecordsCompanion.insert(
                    entity: c.entity,
                    id: c.id,
                    data: jsonEncode(c.data),
                    receivedAt: now,
                  ),
                );
          }
        }
        // Saved with the records, so a crash never skips changes.
        await _db
            .into(_db.syncMeta)
            .insertOnConflictUpdate(
              SyncMetaCompanion.insert(
                key: pullCursorKey,
                value: result.cursor,
              ),
            );
      });
      count += result.changes.length;
      cursor = result.cursor;
      if (!result.hasMore) break;
    }
    return count;
  }

  Future<String?> _readMeta(String key) async {
    final row = await (_db.select(
      _db.syncMeta,
    )..where((m) => m.key.equals(key))).getSingleOrNull();
    return row?.value;
  }
}
