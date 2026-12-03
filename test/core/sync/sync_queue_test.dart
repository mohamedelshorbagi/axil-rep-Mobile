import 'dart:convert';

import 'package:axil_rep_mobile/core/sync/client_id.dart';
import 'package:axil_rep_mobile/core/sync/sync_database.dart';
import 'package:axil_rep_mobile/core/sync/sync_queue.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SyncDatabase db;
  late SyncQueue queue;
  var n = 0;

  setUp(() {
    db = SyncDatabase(NativeDatabase.memory());
    n = 0;
    queue = SyncQueue(
      db,
      clock: () => DateTime.utc(2026, 12, 3),
      newId: () => 'id-${++n}',
    );
  });
  tearDown(() => db.close());

  test('client IDs are random UUID v4', () {
    final ids = {for (var i = 0; i < 100; i++) newClientId()};
    expect(ids, hasLength(100));
    for (final id in ids) {
      expect(
        id,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
    }
  });

  test('operations come back in the order they were made', () async {
    expect(await queue.enqueue('visit.create', {'n': 1}), 'id-1');
    await queue.enqueue('visit.update', {'n': 2});
    await queue.enqueue('sample.give', {'n': 3});

    final ops = await queue.pending();
    expect(ops.map((o) => o.clientId), ['id-1', 'id-2', 'id-3']);
    expect(ops.first.kind, 'visit.create');
    expect(jsonDecode(ops.first.payload), {'n': 1});
    expect(ops.first.status, OperationStatus.pending);
    expect(await queue.pending(limit: 2), hasLength(2));
  });

  test('applied operations leave the queue', () async {
    await queue.enqueue('a', {});
    await queue.enqueue('b', {});
    await queue.markApplied('id-1');
    expect((await queue.pending()).map((o) => o.clientId), ['id-2']);
  });

  test('conflicts and rejections are parked, not resent', () async {
    await queue.enqueue('a', {});
    await queue.enqueue('b', {});
    await queue.enqueue('c', {});
    await queue.markConflict('id-1', {'server': true});
    await queue.markRejected('id-2', 'Doctor not found');

    expect((await queue.pending()).map((o) => o.clientId), ['id-3']);
    final all = await queue.watchAll().first;
    expect(all[0].status, OperationStatus.conflict);
    expect(jsonDecode(all[0].serverVersion!), {'server': true});
    expect(all[1].status, OperationStatus.rejected);
    expect(all[1].lastError, 'Doctor not found');
  });

  test('keep mine resends with the resolution; discard drops it', () async {
    await queue.enqueue('a', {});
    await queue.enqueue('b', {});
    await queue.markConflict('id-1', {'v': 2});
    await queue.markConflict('id-2', {'v': 3});

    await queue.keepMine('id-1');
    await queue.discard('id-2');

    final all = await queue.watchAll().first;
    expect(all, hasLength(1));
    expect(all.single.status, OperationStatus.pending);
    expect(all.single.resolution, keepClientResolution);
    expect(all.single.serverVersion, isNull);
  });

  test('failed attempts are counted with the error', () async {
    await queue.enqueue('a', {});
    await queue.recordFailedAttempt(['id-1'], 'network');
    await queue.recordFailedAttempt(['id-1'], 'network');
    final op = (await queue.pending()).single;
    expect(op.attempts, 2);
    expect(op.lastError, 'network');
  });

  test('clearAll empties the store', () async {
    await queue.enqueue('a', {});
    await db.clearAll();
    expect(await queue.pending(), isEmpty);
  });
}
