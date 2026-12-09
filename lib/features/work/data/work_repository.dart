import 'dart:convert';

import '../../../core/camera/photo_capture.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../../core/sync/sync_database.dart';
import '../../../core/util/combine_latest.dart';
import 'work_models.dart';

/// Targets and expenses of the signed-in rep (AXILR-115), read from the
/// pulled records and the sync queue, so both work offline.
class WorkRepository {
  WorkRepository({required this._db, required this._sync});

  /// Queued when the rep sends an expense.
  static const expenseKind = 'expense.create';

  final SyncDatabase _db;
  final SyncCubit _sync;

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

  /// This month's targets for [roleCode] (`medical_rep` or `sales_rep`),
  /// in the manager's order. Only the latest period is shown.
  Stream<List<Target>> watchTargets(String roleCode) => _records('target').map((
    rows,
  ) {
    final mine = [
      for (final (id, json) in rows)
        if (Target.fromJson(id, json) case final t? when t.role == roleCode) t,
    ];
    if (mine.isEmpty) return const <Target>[];
    final latest = mine
        .map((t) => t.period)
        .reduce((a, b) => a.compareTo(b) >= 0 ? a : b);
    return [
      for (final t in mine)
        if (t.period == latest) t,
    ]..sort((a, b) => a.order.compareTo(b.order));
  });

  /// Expenses the office has and the ones still in the queue.
  Stream<List<Expense>> watchExpenses() =>
      combineLatest([_records('expense'), _sync.stream.startWith(_sync.state)])
          .map((v) {
            final pulled = [
              for (final (id, json)
                  in v[0]! as List<(String, Map<String, Object?>)>)
                ?Expense.fromJson({...json, 'id': id}),
            ];
            final queued = [
              for (final op in (v[1]! as SyncStatus).operations)
                if (op.kind == expenseKind)
                  ?Expense.fromJson(
                    jsonDecode(op.payload) as Map<String, Object?>,
                    status: ExpenseStatus.sending,
                  ),
            ];
            return Expense.merge(pulled, queued);
          });

  /// Queues an expense with its receipt photo for the manager.
  Future<void> submitExpense({
    required String id,
    required ExpenseType type,
    required num amount,
    required String date,
    required String note,
    required Photo receipt,
    required DateTime at,
  }) => _sync.enqueue(expenseKind, {
    'id': id,
    'type': type.name,
    'amount': amount,
    'date': date,
    'note': note.trim(),
    'receipt': base64Encode(receipt.bytes),
    'mime': receipt.mime,
    'createdAt': at.toUtc().toIso8601String(),
  });
}

extension<T> on Stream<T> {
  /// This stream with [first] sent before its own events.
  Stream<T> startWith(T first) async* {
    yield first;
    yield* this;
  }
}
