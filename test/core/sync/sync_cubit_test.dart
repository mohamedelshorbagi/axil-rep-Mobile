import 'package:axil_rep_mobile/core/auth/session.dart';
import 'package:axil_rep_mobile/core/sync/sync_cubit.dart';
import 'package:axil_rep_mobile/core/sync/sync_engine.dart';
import 'package:axil_rep_mobile/core/sync/sync_queue.dart';
import 'package:axil_rep_mobile/features/auth/bloc/auth_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/mock_world.dart';

void main() {
  late MockWorld world;

  setUp(() async {
    world = MockWorld();
    await world.signIn();
  });
  tearDown(() async {
    await world.sync.close();
    await world.db.close();
  });

  String userId() => (world.auth.state as AuthSignedIn).session.profile.id;

  Future<void> settle() async {
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    while (world.sync.state.syncing) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
  }

  test('back-off grows from 15 s to at most 15 min', () {
    expect(SyncCubit.backoff(1), const Duration(seconds: 15));
    expect(SyncCubit.backoff(2), const Duration(seconds: 30));
    expect(SyncCubit.backoff(3), const Duration(minutes: 1));
    expect(SyncCubit.backoff(20), const Duration(minutes: 15));
  });

  test('a change made online is sent at once', () async {
    await world.sync.start(userId());
    await settle();

    await world.sync.enqueue('visit.create', {'n': 1});
    await settle();

    expect(world.sync.state.operations, isEmpty);
    expect(world.sync.state.lastOutcome, SyncOutcome.done);
    expect(world.sync.state.lastSyncedAt, isNotNull);
  });

  test('offline changes wait, back off, and go on the next sync', () async {
    await world.sync.start(userId());
    await settle();
    world.offline = true;

    await world.sync.enqueue('visit.create', {'n': 1});
    await settle();
    expect(world.sync.state.pendingCount, 1);
    expect(world.sync.state.lastOutcome, SyncOutcome.offline);
    expect(world.sync.state.nextRetryAt, isNotNull);

    // During the back-off a new change is stored but not sent.
    final pushesBefore = world.pushes;
    await world.sync.enqueue('visit.create', {'n': 2});
    await settle();
    expect(world.pushes, pushesBefore);
    expect(world.sync.state.pendingCount, 2);

    world.offline = false;
    await world.sync.syncNow();
    await settle();
    expect(world.sync.state.operations, isEmpty);
    expect(world.sync.state.nextRetryAt, isNull);
  });

  test('conflicts wait for the rep; keep mine resolves them', () async {
    await world.sync.start(userId());
    await world.sync.enqueue('visit.update', {'simulate': 'conflict'});
    await settle();
    final op = world.sync.state.operations.single;
    expect(op.status, OperationStatus.conflict);
    expect(world.sync.state.needsReviewCount, 1);

    await world.sync.keepMine(op.clientId);
    await settle();
    expect(world.sync.state.operations, isEmpty);
  });

  test('stop without wiping keeps unsynced work for the same rep', () async {
    world.offline = true;
    await world.sync.start(userId());
    await world.sync.enqueue('visit.create', {'n': 1});
    await settle();

    await world.sync.stop(clearData: false);
    expect(world.sync.state.operations, isEmpty, reason: 'state is reset');

    await world.sync.start(userId());
    await settle();
    expect(world.sync.state.pendingCount, 1);
  });

  test('another rep signing in on the phone starts empty', () async {
    world.offline = true;
    await world.sync.start(userId());
    await world.sync.enqueue('visit.create', {'n': 1});
    await settle();
    await world.sync.stop(clearData: false);

    await world.sync.start('another-user');
    await settle();
    expect(world.sync.state.operations, isEmpty);
    expect(await SyncQueue(world.db).pending(), isEmpty);
  });

  test('stop with wiping empties the store', () async {
    world.offline = true;
    await world.sync.start(userId());
    await world.sync.enqueue('visit.create', {'n': 1});
    await settle();

    await world.sync.stop(clearData: true);
    expect(await SyncQueue(world.db).pending(), isEmpty);
  });

  test('an ended session stops automatic retries', () async {
    await world.sync.start(userId());
    await settle();
    // The server forgets the session: refresh is refused from now on.
    await world.auth.signInAgain();
    await world.sync.enqueue('visit.create', {'n': 1});
    await world.sync.syncNow();
    await settle();
    expect(world.sync.state.pendingCount, 1);
  });

  test('nothing runs before start', () async {
    await world.sync.syncNow();
    expect(world.sync.state.lastOutcome, isNull);
    expect(const SessionExpiredException().toString(), contains('Session'));
  });
}
