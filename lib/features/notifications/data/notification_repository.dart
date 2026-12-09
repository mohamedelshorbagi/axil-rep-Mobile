import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/push/push_service.dart';
import '../../../core/sync/client_id.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../../core/sync/sync_database.dart';
import '../../../core/util/combine_latest.dart';
import 'notification_models.dart';

/// The rep's notification inbox and this phone's push address (AXILR-121).
/// The inbox comes from sync, so it works offline; marking read and the
/// device registration go through the sync queue.
class NotificationRepository {
  NotificationRepository({
    required this._db,
    required this._sync,
    this.push = const NoPushService(),
  });

  /// Queued when the rep reads notifications.
  static const readKind = 'notification.read';

  /// Queued when this phone gets or changes its push id.
  static const registerKind = 'device.register';

  final SyncDatabase _db;
  final SyncCubit _sync;
  final PushService push;
  StreamSubscription<String>? _refresh;

  Stream<List<AppNotification>> _pulled() =>
      (_db.select(
        _db.syncedRecords,
      )..where((r) => r.entity.equals('notification'))).watch().map(
        (rows) => [
          for (final r in rows)
            if (jsonDecode(r.data) case final Map<String, Object?> json)
              ?AppNotification.fromJson(r.id, json),
        ],
      );

  /// Ids read on this phone whose read mark is still in the queue.
  static Set<String> readHere(SyncStatus status) => {
    for (final op in status.operations)
      if (op.kind == readKind)
        if (jsonDecode(op.payload) case {'ids': final List<Object?> ids})
          for (final id in ids) ?(id as String?),
  };

  /// The inbox for [roleCode], newest first.
  Stream<List<AppNotification>> watchInbox(String roleCode) =>
      combineLatest([_pulled(), _sync.stream.startWith(_sync.state)]).map(
        (v) => AppNotification.inbox(
          v[0]! as List<AppNotification>,
          readHere(v[1]! as SyncStatus),
          roleCode,
        ),
      );

  /// Unread notifications for [roleCode], for the badges.
  Stream<int> watchUnread(String roleCode) =>
      watchInbox(roleCode)
          .map((list) => list.where((n) => !n.read).length)
          .distinct();

  /// Marks [ids] read; already read ones are left out.
  Future<void> markRead(Iterable<AppNotification> items, DateTime at) {
    final ids = [
      for (final n in items)
        if (!n.read) n.id,
    ];
    if (ids.isEmpty) return Future.value();
    return _sync.enqueue(readKind, {
      'id': newClientId(),
      'ids': ids,
      'at': at.toUtc().toIso8601String(),
    });
  }

  /// Registers this phone for push after sign-in, and again whenever its
  /// push id changes. The BE keeps one row per push id, so sending the same
  /// one again is harmless.
  Future<void> registerDevice(DateTime Function() clock) async {
    await _refresh?.cancel();
    _refresh = push.registrations.listen((t) => _enqueueToken(t, clock()));
    await push.register();
  }

  /// Stops listening for new push ids (sign-out).
  Future<void> stop() async {
    await _refresh?.cancel();
    _refresh = null;
  }

  Future<void> _enqueueToken(String token, DateTime at) =>
      _sync.enqueue(registerKind, {
        'id': newClientId(),
        'pushId': token,
        'platform': switch (defaultTargetPlatform) {
          TargetPlatform.iOS => 'ios',
          _ => 'android',
        },
        'at': at.toUtc().toIso8601String(),
      });
}

extension<T> on Stream<T> {
  /// This stream with [first] sent before its own events.
  Stream<T> startWith(T first) async* {
    yield first;
    yield* this;
  }
}
