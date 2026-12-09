import 'dart:convert';

import '../../../core/sync/client_id.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../../core/sync/sync_database.dart' hide VisitRecord;
import '../../../core/util/combine_latest.dart';
import '../../visits/data/visit_models.dart';
import 'sample_models.dart';

/// The medical rep's samples (AXILR-169): the bag, the handouts and the
/// requests for more, read from the pulled records and the visits on the
/// phone, so the bag is right offline.
class SampleRepository {
  SampleRepository({required this._db, required this._sync});

  /// Queued when the rep asks the manager for more samples.
  static const requestKind = 'samples.request';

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

  Stream<List<BagItem>> _items() => _records(
    'sample_bag',
  ).map((rows) => [for (final (id, json) in rows) ?BagItem.fromJson(id, json)]);

  Stream<List<Handout>> _handouts() => _records(
    'sample_handout',
  ).map((rows) => [for (final (id, json) in rows) ?Handout.fromJson(id, json)]);

  /// Every visit kept on the phone, finished or not.
  Stream<List<VisitRecord>> _visits() => _db
      .select(_db.visitRecords)
      .watch()
      .map(
        (rows) => [
          for (final r in rows) ?VisitRecord.fromJson(jsonDecode(r.data)),
        ],
      );

  /// The bag: allocated less what the office counted and what visits
  /// finished on the phone handed out.
  Stream<SampleBag> watchBag() =>
      combineLatest([_items(), _handouts(), _visits()]).map(
        (v) => SampleBag.build(v[0]! as List<BagItem>, {
          for (final h in v[1]! as List<Handout>) h.id,
        }, v[2]! as List<VisitRecord>),
      );

  /// Handouts the office has and the ones still on the phone, newest first.
  Stream<List<Handout>> watchHandouts() =>
      combineLatest([_handouts(), _visits()]).map(
        (v) =>
            Handout.merge(v[0]! as List<Handout>, v[1]! as List<VisitRecord>),
      );

  /// Requests the office has and the ones still in the queue.
  Stream<List<SampleRequest>> watchRequests() =>
      combineLatest([
        _records('sample_request'),
        _sync.stream.startWith(_sync.state),
      ]).map((v) {
        final pulled = [
          for (final (id, json)
              in v[0]! as List<(String, Map<String, Object?>)>)
            ?SampleRequest.fromJson({...json, 'id': id}),
        ];
        final ids = {for (final r in pulled) r.id};
        return [
          for (final op in (v[1]! as SyncStatus).operations)
            if (op.kind == requestKind)
              if (SampleRequest.fromJson(
                    jsonDecode(op.payload),
                    status: SampleRequestStatus.sending,
                  )
                  case final r? when !ids.contains(r.id))
                r,
          ...pulled,
        ];
      });

  /// Asks the manager for [qty] more of [productId].
  Future<void> requestMore(String productId, int qty, String note) =>
      _sync.enqueue(
        requestKind,
        SampleRequest(
          id: newClientId(),
          productId: productId,
          qty: qty,
          note: note,
        ).toJson(),
      );
}

extension<T> on Stream<T> {
  /// This stream with [first] sent before its own events.
  Stream<T> startWith(T first) async* {
    yield first;
    yield* this;
  }
}
