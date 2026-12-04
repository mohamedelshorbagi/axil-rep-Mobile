import 'dart:convert';

import '../../../core/camera/photo_capture.dart';
import '../../../core/location/check_in.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../../core/sync/sync_database.dart' hide VisitRecord;
import '../../visits/data/visit_models.dart' show Product;
import 'delivery_models.dart';

/// Offline-first storage of the sales rep's day (AXILR-107).
///
/// - Pharmacies (`pharmacy`), today's deliveries (`delivery`), products
///   (`product`) and earlier pharmacy visits (`pharmacy_visit`) arrive
///   through the sync pull.
/// - Everything the rep does is queued with the order number or the
///   visit's client ID, so it works offline and never duplicates; until it
///   is sent, the screens overlay the queue on the pulled records.
class SalesRepository {
  SalesRepository({required this._db, required this._sync});

  final SyncDatabase _db;
  final SyncCubit _sync;

  Stream<Map<String, Pharmacy>> watchPharmacies() => _records('pharmacy').map(
    (rows) => {for (final (id, json) in rows) id: ?Pharmacy.fromJson(id, json)},
  );

  Stream<List<Delivery>> watchDeliveries(String day) =>
      _records('delivery').map(
        (rows) => [
          for (final (id, json) in rows)
            if (Delivery.fromJson(id, json) case final d? when d.day == day) d,
        ]..sort((a, b) => a.id.compareTo(b.id)),
      );

  Stream<List<PharmacyVisit>> watchVisits(String day) =>
      _records('pharmacy_visit').map(
        (rows) => [
          for (final (_, json) in rows)
            if (PharmacyVisit.fromJson(json) case final v? when v.day == day) v,
        ],
      );

  Stream<Map<String, Product>> watchProducts() => _records('product').map(
    (rows) => {for (final (id, json) in rows) id: Product.fromJson(id, json)},
  );

  /// The rep leaves with the order; the pharmacy is told it is on the way.
  Future<void> start(Delivery d, DateTime at) => _sync.enqueue(
    SalesOps.deliveryStart,
    {'id': d.id, 'at': at.toUtc().toIso8601String()},
  );

  Future<void> checkInDelivery(Delivery d, CheckIn checkIn) => _sync.enqueue(
    SalesOps.deliveryCheckIn,
    {'id': d.id, 'pharmacyId': d.pharmacyId, ...checkIn.toJson()},
  );

  /// Marks the order delivered with its proof photo. The photo travels in
  /// the queue until it is sent.
  Future<void> deliver(Delivery d, Photo photo, DateTime at) =>
      _sync.enqueue(SalesOps.deliveryProof, {
        'id': d.id,
        'deliveredAt': at.toUtc().toIso8601String(),
        'photo': base64Encode(photo.bytes),
        'mime': photo.mime,
      });

  Future<void> checkInPharmacy(PharmacyVisit visit) =>
      _sync.enqueue(SalesOps.visitCheckIn, {
        'id': visit.id,
        'pharmacyId': visit.pharmacyId,
        'day': visit.day,
        'checkIn': visit.checkIn.toJson(),
      });

  Future<void> savePharmacyVisit(PharmacyVisit visit, DateTime at) =>
      _sync.enqueue(SalesOps.visitReport, {
        'id': visit.id,
        'pharmacyId': visit.pharmacyId,
        'day': visit.day,
        'finishedAt': at.toUtc().toIso8601String(),
        'checks': {
          for (final c in VisitCheck.values) c.name: visit.checks.contains(c),
        },
        'note': visit.note.trim(),
      });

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
}
