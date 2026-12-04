import 'dart:convert';

import 'package:axil_rep_mobile/core/auth/session.dart';
import 'package:axil_rep_mobile/core/networking/api_client.dart';
import 'package:axil_rep_mobile/core/networking/mock/mock_backend.dart';
import 'package:axil_rep_mobile/core/sync/sync_api.dart';
import 'package:axil_rep_mobile/core/sync/sync_database.dart';
import 'package:axil_rep_mobile/core/sync/sync_engine.dart';
import 'package:axil_rep_mobile/core/sync/sync_queue.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The mock BE behind a switchable network, recording what was sent.
class Network {
  // No demo doctors: these tests count exactly what the pull returns.
  Network() : backend = MockBackend(latency: Duration.zero, demoData: false);

  final MockBackend backend;
  bool offline = false;
  int? failNextWith;
  final List<String> paths = [];
  final List<List<String>> pushedIds = [];

  late final http.Client client = MockClient((request) async {
    if (offline) throw http.ClientException('offline');
    paths.add(
      request.url.toString().replaceFirst('https://mock-api.invalid', ''),
    );
    if (failNextWith case final status?) {
      failNextWith = null;
      return http.Response('', status);
    }
    if (request.url.path == '/sync/push') {
      final ops =
          (jsonDecode(request.body) as Map<String, Object?>)['operations']!
              as List<Object?>;
      pushedIds.add([
        for (final o in ops)
          (o! as Map<String, Object?>)['clientId']! as String,
      ]);
    }
    final forwarded = http.Request(request.method, request.url)
      ..headers.addAll(request.headers)
      ..body = request.body;
    return http.Response.fromStream(await backend.client.send(forwarded));
  });
}

void main() {
  late SyncDatabase db;
  late SyncQueue queue;
  late Network net;
  late List<bool> tokenRequests;
  late String Function({bool forceRefresh}) tokenFor;
  var n = 0;

  SyncEngine engine({int batchSize = 20}) => SyncEngine(
    db: db,
    queue: queue,
    batchSize: batchSize,
    api: SyncApi(
      ApiClient(baseUrl: MockBackend.mockBaseUrl, httpClient: net.client),
      ({bool forceRefresh = false}) async {
        tokenRequests.add(forceRefresh);
        return tokenFor(forceRefresh: forceRefresh);
      },
    ),
  );

  setUp(() {
    db = SyncDatabase(NativeDatabase.memory());
    n = 0;
    queue = SyncQueue(db, newId: () => 'op-${++n}');
    net = Network();
    tokenRequests = [];
    tokenFor = ({bool forceRefresh = false}) => 'mock-access.medical.1';
  });
  tearDown(() => db.close());

  test('replays operations in order, in batches, then pulls', () async {
    for (var i = 1; i <= 5; i++) {
      await queue.enqueue('visit.create', {'n': i});
    }

    final result = await engine(batchSize: 2).run();

    expect(result.outcome, SyncOutcome.done);
    expect(result.applied, 5);
    expect(result.pulled, 5);
    expect(net.pushedIds, [
      ['op-1', 'op-2'],
      ['op-3', 'op-4'],
      ['op-5'],
    ]);
    expect(await queue.pending(), isEmpty);
    final records = await db.select(db.syncedRecords).get();
    expect(records.map((r) => r.id), containsAll(['op-1', 'op-5']));
    expect(records.first.entity, 'visit');
  });

  test(
    'offline keeps everything pending and in order for the next run',
    () async {
      await queue.enqueue('a.x', {});
      await queue.enqueue('b.x', {});
      net.offline = true;

      final offline = await engine().run();
      expect(offline.outcome, SyncOutcome.offline);
      final waiting = await queue.pending();
      expect(waiting.map((o) => o.clientId), ['op-1', 'op-2']);
      expect(waiting.first.attempts, 1);
      expect(waiting.first.lastError, 'network');

      net.offline = false;
      final online = await engine().run();
      expect(online.outcome, SyncOutcome.done);
      expect(net.pushedIds.single, ['op-1', 'op-2']);
      expect(await queue.pending(), isEmpty);
    },
  );

  test('a repeated upload is not stored twice', () async {
    // The BE stored the batch but the answer was lost: the same client IDs
    // are sent again and come back as duplicates.
    final first = await queue.enqueue('visit.create', {'n': 1});
    final op = (await queue.pending()).single;
    final api = SyncApi(
      ApiClient(baseUrl: MockBackend.mockBaseUrl, httpClient: net.client),
      ({bool forceRefresh = false}) async => 'mock-access.medical.1',
    );
    expect((await api.push([op])).single.status, PushStatus.applied);
    expect((await api.push([op])).single.status, PushStatus.duplicate);

    expect((await engine().run()).applied, 1);
    expect(await queue.pending(), isEmpty);
    final records = await db.select(db.syncedRecords).get();
    expect(records.where((r) => r.id == first), hasLength(1));
  });

  test(
    'conflicts and rejections are parked; later operations still go',
    () async {
      await queue.enqueue('visit.update', {'simulate': 'conflict', 'n': 1});
      await queue.enqueue('visit.update', {'simulate': 'reject'});
      await queue.enqueue('visit.create', {'n': 3});

      final result = await engine().run();

      expect(result.outcome, SyncOutcome.done);
      expect(result.applied, 1);
      expect(result.parked, 2);
      final all = await queue.watchAll().first;
      expect(all.map((o) => o.status), [
        OperationStatus.conflict,
        OperationStatus.rejected,
      ]);
      expect(jsonDecode(all.first.serverVersion!), containsPair('n', 1));
      expect(all[1].lastError, contains('closed'));
    },
  );

  test('keeping my version of a conflict sends it again and it wins', () async {
    await queue.enqueue('visit.update', {'simulate': 'conflict'});
    await engine().run();
    await queue.keepMine('op-1');

    final result = await engine().run();

    expect(result.applied, 1);
    expect(await queue.watchAll().first, isEmpty);
  });

  test('a server error stops the run and keeps the order', () async {
    await queue.enqueue('a.x', {});
    net.failNextWith = 503;

    final result = await engine().run();

    expect(result.outcome, SyncOutcome.serverError);
    final op = (await queue.pending()).single;
    expect(op.attempts, 1);
    expect(op.lastError, 'http 503');
  });

  test(
    'a refused access token is refreshed once and the call retried',
    () async {
      await queue.enqueue('a.x', {});
      tokenFor = ({bool forceRefresh = false}) =>
          forceRefresh ? 'mock-access.medical.2' : 'expired-token';

      final result = await engine().run();

      expect(result.outcome, SyncOutcome.done);
      expect(tokenRequests, containsAllInOrder([false, true]));
    },
  );

  test('an expired session stops the run without losing work', () async {
    await queue.enqueue('a.x', {});
    tokenFor = ({bool forceRefresh = false}) =>
        throw const SessionExpiredException();

    final result = await engine().run();

    expect(result.outcome, SyncOutcome.sessionExpired);
    expect(await queue.pending(), hasLength(1));
  });

  test('the pull cursor is kept between runs', () async {
    await queue.enqueue('a.x', {});
    await engine().run();
    net.paths.clear();

    final result = await engine().run();

    expect(result.pulled, 0);
    expect(net.paths, ['/sync/pull?since=1']);
  });

  test('runs started together share one run', () async {
    await queue.enqueue('a.x', {});
    final e = engine();
    final results = await Future.wait([e.run(), e.run()]);
    expect(identical(results[0], results[1]), isTrue);
    expect(net.pushedIds, hasLength(1));
  });
}
