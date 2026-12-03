import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'sync_database.dart';
import 'sync_engine.dart';
import 'sync_queue.dart';

/// What the sync status indicator and the sync centre show.
class SyncStatus {
  const SyncStatus({
    this.operations = const [],
    this.syncing = false,
    this.lastOutcome,
    this.lastSyncedAt,
    this.nextRetryAt,
  });

  /// Everything not yet applied by the server, oldest first.
  final List<SyncOperation> operations;
  final bool syncing;

  /// Result of the last finished run; null before the first run.
  final SyncOutcome? lastOutcome;

  /// End of the last run that reached the server completely.
  final DateTime? lastSyncedAt;

  /// When the next automatic retry is allowed after a failure.
  final DateTime? nextRetryAt;

  int get pendingCount =>
      operations.where((o) => o.status == OperationStatus.pending).length;

  /// Operations waiting for the rep (conflicts and rejections).
  int get needsReviewCount => operations.length - pendingCount;

  SyncStatus copyWith({
    List<SyncOperation>? operations,
    bool? syncing,
    SyncOutcome? lastOutcome,
    DateTime? lastSyncedAt,
    DateTime? Function()? nextRetryAt,
  }) => SyncStatus(
    operations: operations ?? this.operations,
    syncing: syncing ?? this.syncing,
    lastOutcome: lastOutcome ?? this.lastOutcome,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    nextRetryAt: nextRetryAt == null ? this.nextRetryAt : nextRetryAt(),
  );
}

/// Drives sync for the signed-in rep: runs after each change, on app resume,
/// periodically, and on demand; backs off after failures.
class SyncCubit extends Cubit<SyncStatus> {
  SyncCubit({
    required this._db,
    required this._queue,
    required this._engine,
    DateTime Function()? clock,
    this.tick = const Duration(seconds: 30),
    this.refreshEvery = const Duration(minutes: 15),
  }) : _clock = clock ?? DateTime.now,
       super(const SyncStatus());

  static const ownerKey = 'ownerUserId';

  final SyncDatabase _db;
  final SyncQueue _queue;
  final SyncEngine _engine;
  final DateTime Function() _clock;

  /// How often to check whether a run is due; null turns automatic runs
  /// off (tests).
  final Duration? tick;

  /// Pull server changes at least this often while online.
  final Duration refreshEvery;

  StreamSubscription<List<SyncOperation>>? _watch;
  Timer? _timer;
  int _failures = 0;
  bool _started = false;
  bool _runAgain = false;

  /// Starts sync for [userId]. Local data of another user is removed first,
  /// so a shared phone never mixes two reps' work.
  Future<void> start(String userId) async {
    final owner = await (_db.select(
      _db.syncMeta,
    )..where((m) => m.key.equals(ownerKey))).getSingleOrNull();
    if (owner != null && owner.value != userId) await _db.clearAll();
    await _db
        .into(_db.syncMeta)
        .insertOnConflictUpdate(
          SyncMetaCompanion.insert(key: ownerKey, value: userId),
        );
    await _watch?.cancel();
    _watch = _queue.watchAll().listen((ops) {
      if (!isClosed) emit(state.copyWith(operations: ops));
    });
    _timer?.cancel();
    final every = tick;
    _timer = every == null ? null : Timer.periodic(every, (_) => _onTick());
    _started = true;
    unawaited(syncNow());
  }

  /// Stops automatic sync (signed out). With [clearData] the device store is
  /// emptied as well.
  Future<void> stop({required bool clearData}) async {
    _timer?.cancel();
    _timer = null;
    _started = false;
    _failures = 0;
    final watch = _watch;
    _watch = null;
    if (!isClosed) emit(const SyncStatus());
    // Wipe first: personal data must go even if anything after fails.
    if (clearData) await _db.clearAll();
    await watch?.cancel();
  }

  /// Records a change and tries to send it straight away.
  Future<String> enqueue(String kind, Map<String, Object?> payload) async {
    final id = await _queue.enqueue(kind, payload);
    if (_retryAllowed) unawaited(syncNow());
    return id;
  }

  /// App came back to the foreground: a good moment to retry.
  void onResumed() {
    if (_started) unawaited(syncNow());
  }

  Future<void> keepMine(String clientId) async {
    await _queue.keepMine(clientId);
    unawaited(syncNow());
  }

  Future<void> discard(String clientId) => _queue.discard(clientId);

  /// Runs now, ignoring the back-off (the rep asked, or something changed).
  Future<void> syncNow() async {
    if (isClosed || !_started) return;
    if (state.syncing) {
      // A change arrived during a run that may have missed it: go again.
      _runAgain = true;
      return;
    }
    _runAgain = false;
    emit(state.copyWith(syncing: true));
    final result = await _engine.run();
    // Signed out while the run was in flight: its result no longer matters.
    if (isClosed || !_started) return;
    _afterRun(result);
    // Only worth repeating when the server was reachable.
    if (_runAgain && result.outcome == SyncOutcome.done) await syncNow();
  }

  void _afterRun(SyncRunResult result) {
    final now = _clock();
    if (result.outcome == SyncOutcome.done) {
      _failures = 0;
      emit(
        state.copyWith(
          syncing: false,
          lastOutcome: result.outcome,
          lastSyncedAt: now,
          nextRetryAt: () => null,
        ),
      );
    } else {
      _failures++;
      emit(
        state.copyWith(
          syncing: false,
          lastOutcome: result.outcome,
          // An expired session waits for the rep to sign in again.
          nextRetryAt: () => result.outcome == SyncOutcome.sessionExpired
              ? null
              : now.add(backoff(_failures)),
        ),
      );
    }
  }

  /// 15 s, 30 s, 1 min, … up to 15 min between automatic retries.
  static Duration backoff(int failures) =>
      Duration(seconds: min(15 * pow(2, max(0, failures - 1)).toInt(), 900));

  bool get _retryAllowed {
    if (state.lastOutcome == SyncOutcome.sessionExpired) return false;
    final next = state.nextRetryAt;
    return next == null || !_clock().isBefore(next);
  }

  void _onTick() {
    if (!_retryAllowed) return;
    final last = state.lastSyncedAt;
    final stale = last == null || _clock().difference(last) >= refreshEvery;
    if (state.pendingCount > 0 || stale) unawaited(syncNow());
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _watch?.cancel();
    return super.close();
  }
}
