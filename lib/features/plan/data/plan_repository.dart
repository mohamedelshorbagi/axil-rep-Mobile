import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/networking/api_client.dart';
import '../../../core/sync/sync_api.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../../core/sync/sync_database.dart';
import 'plan_models.dart';

/// The plan as the server last sent it (pulled `plan` record).
class ServerPlan {
  const ServerPlan({
    required this.plan,
    required this.status,
    this.reason,
    this.edit,
  });

  final WeekPlan plan;
  final PlanStatus status;

  /// Why the manager sent it back.
  final String? reason;

  /// The manager's latest change to the plan, if any (G6).
  final ManagerEdit? edit;
}

/// Offline-first storage of the weekly plan (AXILR-109).
///
/// - Drafts live only on the phone ([PlanDrafts]) until submitted.
/// - Submitting queues a `plan.submit` operation (client ID, replayed by the
///   sync engine), so it works offline.
/// - Doctors and the manager's decision arrive through the sync pull as
///   `account` and `plan` records.
/// - Route options need a connection: the BE computes them.
class PlanRepository {
  PlanRepository({
    required this._db,
    required this._sync,
    required this._api,
    required this._token,
  });

  static const submitKind = 'plan.submit';

  final SyncDatabase _db;
  final SyncCubit _sync;
  final ApiClient _api;
  final AccessTokenProvider _token;

  Stream<Map<String, PlanAccount>> watchAccounts() =>
      (_db.select(
        _db.syncedRecords,
      )..where((r) => r.entity.equals('account'))).watch().map(
        (rows) => {
          for (final r in rows)
            if (jsonDecode(r.data) case final Map<String, Object?> json)
              r.id: PlanAccount.fromJson(r.id, json),
        },
      );

  /// The rep's own Core Rate (pulled `core_rate` record `today`).
  Stream<CoreRateDay?> watchCoreRate() =>
      (_db.select(_db.syncedRecords)
            ..where((r) => r.entity.equals('core_rate') & r.id.equals('today')))
          .watchSingleOrNull()
          .map(
            (row) =>
                row == null ? null : CoreRateDay.fromJson(jsonDecode(row.data)),
          );

  Stream<WeekPlan?> watchDraft(String weekId) =>
      (_db.select(
        _db.planDrafts,
      )..where((d) => d.weekStart.equals(weekId))).watchSingleOrNull().map(
        (row) => row == null ? null : WeekPlan.fromJson(jsonDecode(row.data)),
      );

  Stream<ServerPlan?> watchServer(String weekId) =>
      (_db.select(_db.syncedRecords)
            ..where((r) => r.entity.equals('plan') & r.id.equals(weekId)))
          .watchSingleOrNull()
          .map((row) {
            if (row == null) return null;
            final json = jsonDecode(row.data);
            final plan = WeekPlan.fromJson(json);
            if (plan == null || json is! Map<String, Object?>) return null;
            final status = PlanStatus.values
                .where((s) => s.name == json['status'])
                .firstOrNull;
            final reason = json['reason'];
            return ServerPlan(
              plan: plan,
              status: status ?? PlanStatus.submitted,
              reason: reason is String ? reason : null,
              edit: ManagerEdit.fromJson(json['managerEdit']),
            );
          });

  /// The `at` of the manager edit the rep last dismissed for [weekId].
  Stream<String?> watchSeenEdit(String weekId) =>
      (_db.select(_db.syncMeta)..where((m) => m.key.equals(_seenKey(weekId))))
          .watchSingleOrNull()
          .map((row) => row?.value);

  /// Remembers that the rep has read the manager's change. Kept in
  /// [SyncMeta], so it is cleared on sign-out.
  Future<void> markEditSeen(String weekId, String at) => _db
      .into(_db.syncMeta)
      .insertOnConflictUpdate(
        SyncMetaCompanion.insert(key: _seenKey(weekId), value: at),
      );

  static String _seenKey(String weekId) => 'plan.seenEdit.$weekId';

  /// The latest submitted plan for [weekId] still waiting to be sent.
  static WeekPlan? pendingSubmit(SyncStatus status, String weekId) {
    for (final op in status.operations.reversed) {
      if (op.kind != submitKind) continue;
      final plan = WeekPlan.fromJson(jsonDecode(op.payload));
      if (plan?.id == weekId) return plan;
    }
    return null;
  }

  Future<void> saveDraft(WeekPlan plan) => _db
      .into(_db.planDrafts)
      .insertOnConflictUpdate(
        PlanDraftsCompanion.insert(
          weekStart: plan.id,
          data: jsonEncode(plan.toJson()),
          updatedAt: DateTime.now().toUtc(),
        ),
      );

  Future<void> discardDraft(String weekId) => (_db.delete(
    _db.planDrafts,
  )..where((d) => d.weekStart.equals(weekId))).go();

  /// Queues the plan for the manager and removes the draft.
  Future<void> submit(WeekPlan plan) async {
    await _sync.enqueue(submitKind, plan.toJson());
    await discardDraft(plan.id);
  }

  /// Route options for the week; throws [NetworkException] offline.
  Future<List<RouteOption>> fetchOptions(DateTime weekStart) async {
    final body = await _api.get(
      'plans/options?week=${isoDate(weekStart)}',
      accessToken: await _token(),
    );
    final raw = body is Map<String, Object?> ? body['options'] : null;
    return [
      if (raw is List<Object?>)
        for (final o in raw) ?RouteOption.fromJson(o),
    ];
  }

  /// Mock backend only: the manager's decision, for demos.
  Future<void> demoDecide(
    String weekId, {
    required bool approve,
    String? reason,
  }) async {
    await _api.post(
      'demo/plans/decide',
      body: {
        'weekStart': weekId,
        'decision': approve ? 'approve' : 'reject',
        'reason': ?reason,
      },
      accessToken: await _token(),
    );
    await _sync.syncNow();
  }

  /// Mock backend only: the manager changes the plan, for demos.
  Future<void> demoEdit(String weekId) async {
    await _api.post(
      'demo/plans/edit',
      body: {'weekStart': weekId},
      accessToken: await _token(),
    );
    await _sync.syncNow();
  }
}
