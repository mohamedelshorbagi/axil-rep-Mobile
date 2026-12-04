import 'dart:convert';

import 'package:axil_rep_mobile/core/sync/sync_cubit.dart';
import 'package:axil_rep_mobile/core/sync/sync_database.dart';
import 'package:axil_rep_mobile/features/deliveries/bloc/return_cubit.dart';
import 'package:axil_rep_mobile/features/deliveries/data/delivery_models.dart';
import 'package:axil_rep_mobile/features/deliveries/data/order_models.dart';
import 'package:axil_rep_mobile/features/visits/data/visit_models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Orders on behalf and returns (AXILR-133): parsing, the estimate, the
/// queue overlay and the return checks.
void main() {
  SyncOperation op(String kind, Map<String, Object?> payload) => SyncOperation(
    seq: 0,
    clientId: 'op-${payload['id']}',
    kind: kind,
    payload: jsonEncode(payload),
    createdAt: DateTime.utc(2026, 12, 6),
    status: OperationStatus.pending,
    attempts: 0,
  );

  const order = {
    'id': 'o1',
    'pharmacyId': 'ph-1',
    'createdAt': '2026-12-06T09:00:00Z',
    'lines': [
      {'productId': 'cardiora', 'qty': 4},
      {'productId': 'bad'},
    ],
    'pay': 'credit',
  };

  const ret = {
    'id': 'r1',
    'pharmacyId': 'ph-1',
    'productId': 'gastrimed',
    'qty': 8,
    'expiry': '2026-09',
    'batch': 'GM-2510',
    'createdAt': '2026-12-05T09:00:00Z',
  };

  test('a product reads its price and discount; nonsense is ignored', () {
    final p = Product.fromJson('cardiora', {
      'name': {'en': 'Cardiora'},
      'price': 240,
      'discountPct': 5,
    });
    expect(p.price, 240);
    expect(p.discountPct, 5);
    final odd = Product.fromJson('x', {'price': -3, 'discountPct': 120});
    expect(odd.price, isNull, reason: 'not orderable');
    expect(odd.discountPct, 0);
  });

  test('the estimate applies the product discount only, to the cent', () {
    const products = {
      'a': Product(id: 'a', names: {}, price: 240, discountPct: 5),
      'b': Product(id: 'b', names: {}, price: 99.99),
      'c': Product(id: 'c', names: {}),
    };
    expect(estimateTotal({'a': 2, 'b': 3, 'c': 7}, products), 755.97);
    expect(estimateTotal({}, products), 0);
  });

  test('an order and a return parse; incomplete ones are skipped', () {
    final o = FieldOrder.fromJson({
      ...order,
      'number': 10490,
      'status': 'awaiting',
      'total': 912,
    })!;
    expect(o.lines.single.qty, 4);
    expect(o.pay, PayMethod.credit);
    expect(o.number, '10490');
    expect(o.status, OrderStatus.awaiting);
    expect(o.total, 912);
    expect(FieldOrder.fromJson({...order, 'lines': <Object?>[]}), isNull);

    final r = ReturnRequest.fromJson({
      ...ret,
      'status': 'rejected',
      'reason': {'en': 'Not expired'},
    })!;
    expect(r.status, ReturnStatus.rejected);
    expect(r.reason.values['en'], 'Not expired');
    expect(ReturnRequest.fromJson({...ret, 'expiry': '2026-13'}), isNull);
    expect(ReturnRequest.fromJson({...ret, 'qty': 0}), isNull);
  });

  test('queued orders and returns show at once, newest first, and the '
      'server copy wins once it arrives', () {
    final status = SyncStatus(
      operations: [
        op(OrderOps.orderCreate, order),
        op(OrderOps.orderCreate, {
          ...order,
          'id': 'o2',
          'createdAt': '2026-12-06T10:00:00Z',
        }),
        op(OrderOps.returnCreate, {...ret, 'photo': 'AAAA'}),
      ],
    );
    final server = FieldOrder.fromJson({...order, 'number': '10490'})!;
    final orders = withPendingOrders([server], status);
    expect(orders.map((o) => o.id), ['o2', 'o1']);
    expect(orders.first.pending, isTrue);
    expect(orders.last.pending, isFalse);
    expect(orders.last.number, '10490');

    final returns = withPendingReturns(const [], status);
    expect(returns.single.pending, isTrue);
    expect(returns.single.hasPhoto, isTrue);
  });

  test('a return needs product, 1 to 9999 packs, expiry and batch', () {
    expect(const ReturnState().problems, ReturnProblem.values.toSet());
    const ok = ReturnState(
      productId: 'gastrimed',
      qty: ' 8 ',
      expiry: '2026-09',
      batch: 'GM-1',
    );
    expect(ok.problems, isEmpty);
    expect(ok.quantity, 8);
    expect(ok.copyWith(qty: '10000').problems, {ReturnProblem.qty});
    expect(ok.copyWith(batch: '  ').problems, {ReturnProblem.batch});
  });
}
