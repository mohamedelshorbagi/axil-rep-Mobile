import 'dart:convert';

import 'package:axil_rep_mobile/core/config/company_config.dart';
import 'package:axil_rep_mobile/core/location/check_in.dart';
import 'package:axil_rep_mobile/core/sync/sync_cubit.dart';
import 'package:axil_rep_mobile/core/sync/sync_database.dart';
import 'package:axil_rep_mobile/features/deliveries/bloc/sales_day_cubit.dart';
import 'package:axil_rep_mobile/features/deliveries/data/delivery_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Sales rep data (AXILR-107): parsing, the queue overlay, visit
/// suggestions and the 50 m zone.
void main() {
  const delivery = {
    'pharmacyId': 'ph-1',
    'day': '2026-12-06',
    'status': 'ontheway',
    'lines': [
      {'productId': 'cardiora', 'qty': 20},
      {'productId': 'bad'},
    ],
    'total': 6240.5,
    'pay': 'credit',
  };

  SyncOperation op(String kind, Map<String, Object?> payload) => SyncOperation(
    seq: 0,
    clientId: '$kind-${payload['id']}',
    kind: kind,
    payload: jsonEncode(payload),
    createdAt: DateTime.utc(2026, 12, 6),
    status: OperationStatus.pending,
    attempts: 0,
  );

  test('a delivery reads lines, total and payment; bad ones are skipped', () {
    final d = Delivery.fromJson('10479', delivery)!;
    expect(d.status, DeliveryStatus.onTheWay);
    expect(d.lines.single.qty, 20);
    expect(d.total, 6240.5);
    expect(d.pay, PayMethod.credit);
    expect(Delivery.fromJson('1', {...delivery, 'status': 'lost'}), isNull);
    expect(Delivery.fromJson('1', {'pharmacyId': 'ph-1'}), isNull);
  });

  test('a pharmacy reads names in both languages and its latest stock', () {
    final p = Pharmacy.fromJson('ph-1', {
      'name': {'en': 'El-Shifa Pharmacy', 'ar': 'صيدلية الشفاء'},
      'lat': 30.05,
      'stock': [
        {'productId': 'a', 'qty': 3, 'updated': '2026-12-01'},
        {'productId': 'b', 'qty': 9, 'updated': '2026-12-04'},
        {'productId': 'c'},
      ],
    })!;
    expect(p.name.of(const Locale('ar')), 'صيدلية الشفاء');
    expect(p.name.of(const Locale('fr')), 'El-Shifa Pharmacy');
    expect(p.stock, hasLength(2));
    expect(p.stockUpdated, DateTime(2026, 12, 4));
    expect(Pharmacy.fromJson('x', {'name': <String, Object?>{}}), isNull);
  });

  test('queued work shows on the deliveries before it is sent', () {
    final preparing = Delivery.fromJson('1', {
      ...delivery,
      'status': 'preparing',
    })!;
    final onTheWay = Delivery.fromJson('2', delivery)!;
    final result = withPendingDeliveries(
      [preparing, onTheWay],
      SyncStatus(
        operations: [
          op(SalesOps.deliveryStart, {'id': '1'}),
          op(SalesOps.deliveryCheckIn, {
            'id': '2',
            'at': '2026-12-06T10:00:00Z',
            'distanceM': 20,
          }),
          op(SalesOps.deliveryProof, {
            'id': '2',
            'deliveredAt': '2026-12-06T10:05:00Z',
          }),
        ],
      ),
    );
    expect(result[0].status, DeliveryStatus.onTheWay);
    expect(result[0].pending, isTrue);
    expect(result[1].status, DeliveryStatus.delivered);
    expect(result[1].checkIn?.distanceM, 20);
    expect(result[1].deliveredAt, DateTime.utc(2026, 12, 6, 10, 5));
  });

  test('a queued pharmacy visit and its report merge into one visit', () {
    final visits = withPendingVisits(
      const [],
      SyncStatus(
        operations: [
          op(SalesOps.visitCheckIn, {
            'id': 'v1',
            'pharmacyId': 'ph-1',
            'day': '2026-12-06',
            'checkIn': {'at': '2026-12-06T09:00:00Z'},
          }),
          op(SalesOps.visitReport, {
            'id': 'v1',
            'finishedAt': '2026-12-06T09:20:00Z',
            'checks': {'displayed': true, 'stockChecked': false},
            'note': 'ok',
          }),
        ],
      ),
    );
    final v = visits.single;
    expect(v.done, isTrue);
    expect(v.checks, {VisitCheck.displayed});
    expect(v.pharmacyId, 'ph-1');
    expect(v.note, 'ok');
  });

  test('a visit report reads the shelf counts and the photo flag', () {
    final v = PharmacyVisit.fromJson({
      'id': 'v1',
      'pharmacyId': 'ph-1',
      'day': '2026-12-06',
      'checkIn': {'at': '2026-12-06T09:00:00Z'},
      'finishedAt': '2026-12-06T09:20:00Z',
      'availability': [
        {'productId': 'a', 'qty': 4},
        {'productId': 'b', 'qty': 0},
        {'productId': 'c', 'qty': -2},
        {'productId': 'd', 'qty': '5'},
      ],
      'hasPhoto': true,
    })!;
    expect(v.availability, {'a': 4, 'b': 0});
    expect(v.hasPhoto, isTrue);
    final queued = PharmacyVisit.fromJson({
      'id': 'v2',
      'pharmacyId': 'ph-1',
      'day': '2026-12-06',
      'checkIn': {'at': '2026-12-06T09:00:00Z'},
      'photo': 'AAEC',
    })!;
    expect(queued.availability, isEmpty);
    expect(queued.hasPhoto, isTrue);
  });

  test('shelf counts of a finished visit update the pharmacy stock', () {
    final pharmacy = Pharmacy(
      id: 'ph-1',
      name: const LocalText({'en': 'El-Shifa'}),
      stock: [
        StockLine(productId: 'a', qty: 9, updated: DateTime(2026, 12, 1)),
        StockLine(productId: 'b', qty: 7, updated: DateTime(2026, 12, 9)),
        StockLine(productId: 'c', qty: 5, updated: DateTime(2026, 12, 1)),
      ],
    );
    PharmacyVisit visit(String id, {DateTime? finishedAt}) => PharmacyVisit(
      id: id,
      pharmacyId: 'ph-1',
      day: '2026-12-06',
      checkIn: CheckIn(at: DateTime(2026, 12, 6, 9)),
      finishedAt: finishedAt,
      availability: const {'a': 2, 'b': 1, 'd': 0},
    );
    final result = withVisitCounts(
      {'ph-1': pharmacy},
      [visit('open'), visit('done', finishedAt: DateTime(2026, 12, 6, 9, 20))],
    );
    final stock = {for (final s in result['ph-1']!.stock) s.productId: s};
    expect(stock['a']!.qty, 2);
    expect(stock['a']!.updated, DateTime(2026, 12, 6));
    expect(stock['b']!.qty, 7, reason: 'a newer count is kept');
    expect(stock['c']!.qty, 5, reason: 'not counted, unchanged');
    expect(stock['d']!.qty, 0, reason: 'a new product is added');
    expect(
      withVisitCounts({'ph-1': pharmacy}, [visit('open')])['ph-1'],
      same(pharmacy),
    );
  });

  test('suggestions: stale stock or a long gap, most overdue first, '
      'not when visited today', () {
    Pharmacy pharmacy(String id, {String? stock, String? visit}) =>
        Pharmacy.fromJson(id, {
          'name': {'en': id},
          if (stock != null)
            'stock': [
              {'productId': 'a', 'qty': 1, 'updated': stock},
            ],
          'lastVisit': ?visit,
        })!;
    final state = SalesDayState(
      day: DateTime.utc(2026, 12, 10),
      serverPharmacies: {
        'fresh': pharmacy('fresh', stock: '2026-12-09', visit: '2026-12-08'),
        'stale': pharmacy('stale', stock: '2026-12-07'),
        'gap': pharmacy('gap', stock: '2026-12-10', visit: '2026-11-25'),
        'visited': pharmacy('visited', stock: '2026-12-01'),
      },
      serverVisits: [
        PharmacyVisit.fromJson({
          'id': 'v',
          'pharmacyId': 'visited',
          'day': '2026-12-10',
          'checkIn': {'at': '2026-12-10T08:00:00Z'},
        })!,
      ],
    );
    final s = state.suggestions;
    expect(s.map((x) => x.pharmacy.id), ['gap', 'stale']);
    expect(s.first, isA<LongSinceVisit>());
    expect(s.first.days, 15);
    expect(s.last, isA<StaleStock>());
    expect(s.last.days, 3);
  });

  test('the sales check-in zone is 50 m unless the company sets it', () {
    expect(CompanyConfig.neutral.deliveryRadiusM, 50);
    expect(
      CompanyConfig.fromJson({
        'rules': {'deliveryCheckInRadiusM': 80},
      }).deliveryRadiusM,
      80,
    );
    expect(
      CompanyConfig.fromJson({
        'rules': {'deliveryCheckInRadiusM': -1},
      }).deliveryRadiusM,
      50,
    );
  });
}
