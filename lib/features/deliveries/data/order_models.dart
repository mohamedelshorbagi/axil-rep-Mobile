import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../../core/sync/sync_cubit.dart';
import '../../visits/data/visit_models.dart' show Product;
import 'delivery_models.dart';

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

/// Order states as the BE names them (CLAUDE.md business rules).
enum OrderStatus {
  preorder('preorder'),
  requested('requested'),
  awaiting('awaiting'),
  accepted('accepted'),
  preparing('preparing'),
  onTheWay('ontheway'),
  delivered('delivered'),
  cancelled('cancelled'),
  rejected('rejected');

  const OrderStatus(this.code);

  final String code;

  static OrderStatus? parse(Object? code) =>
      values.where((s) => s.code == code).firstOrNull;
}

/// An order the sales rep placed for a pharmacy (G4), from the pulled
/// `order` record (id = the client ID the app generated) or still queued.
@immutable
class FieldOrder {
  const FieldOrder({
    required this.id,
    required this.pharmacyId,
    required this.createdAt,
    required this.lines,
    required this.pay,
    this.status = OrderStatus.requested,
    this.number,
    this.total,
    this.pending = false,
  });

  /// The client ID; the order number comes from the BE as [number].
  final String id;
  final String pharmacyId;
  final DateTime createdAt;
  final List<DeliveryLine> lines;
  final PayMethod pay;
  final OrderStatus status;
  final String? number;

  /// The BE's total in EGP; null until the BE has priced the order.
  final num? total;

  /// Still in the queue.
  final bool pending;

  static FieldOrder? fromJson(Object? json, {bool pending = false}) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'], pharmacy = json['pharmacyId'];
    final created = _date(json['createdAt']);
    final rawLines = json['lines'];
    final lines = [
      if (rawLines is List<Object?>)
        for (final l in rawLines) ?DeliveryLine.fromJson(l),
    ];
    if (id is! String || pharmacy is! String || created == null) return null;
    if (lines.isEmpty) return null;
    final number = json['number'];
    final total = json['total'];
    return FieldOrder(
      id: id,
      pharmacyId: pharmacy,
      createdAt: created,
      lines: lines,
      pay: json['pay'] == 'credit' ? PayMethod.credit : PayMethod.cash,
      status: OrderStatus.parse(json['status']) ?? OrderStatus.requested,
      number: number is String || number is int ? '$number' : null,
      total: total is num ? total : null,
      pending: pending,
    );
  }
}

enum ReturnStatus { pending, approved, rejected }

/// An expired-stock return the rep raised for a pharmacy (G10), from the
/// pulled `return` record (id = client ID) or still queued.
@immutable
class ReturnRequest {
  const ReturnRequest({
    required this.id,
    required this.pharmacyId,
    required this.productId,
    required this.qty,
    required this.expiry,
    required this.batch,
    required this.createdAt,
    this.hasPhoto = false,
    this.status = ReturnStatus.pending,
    this.number,
    this.reason = LocalText.empty,
    this.pending = false,
  });

  final String id;
  final String pharmacyId;
  final String productId;
  final int qty;

  /// Expiry month, `YYYY-MM`.
  final String expiry;
  final String batch;
  final DateTime createdAt;
  final bool hasPhoto;
  final ReturnStatus status;

  /// Return number from the BE, e.g. `R-204`.
  final String? number;

  /// Why the manager rejected it.
  final LocalText reason;
  final bool pending;

  static final _month = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

  static ReturnRequest? fromJson(Object? json, {bool pending = false}) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'], pharmacy = json['pharmacyId'];
    final product = json['productId'], qty = json['qty'];
    final expiry = json['expiry'], batch = json['batch'];
    final created = _date(json['createdAt']);
    if (id is! String ||
        pharmacy is! String ||
        product is! String ||
        qty is! int ||
        qty < 1 ||
        expiry is! String ||
        !_month.hasMatch(expiry) ||
        batch is! String ||
        created == null) {
      return null;
    }
    final number = json['number'];
    return ReturnRequest(
      id: id,
      pharmacyId: pharmacy,
      productId: product,
      qty: qty,
      expiry: expiry,
      batch: batch,
      createdAt: created,
      hasPhoto: json['hasPhoto'] == true || json['photo'] is String,
      status:
          ReturnStatus.values
              .where((s) => s.name == json['status'])
              .firstOrNull ??
          ReturnStatus.pending,
      number: number is String ? number : null,
      reason: LocalText.fromJson(json['reason']),
      pending: pending,
    );
  }
}

/// Operation kinds for orders and returns (AXILR-133).
abstract final class OrderOps {
  static const orderCreate = 'order.create';
  static const returnCreate = 'return.create';
}

/// The estimate shown before sending: list price less the product
/// discount, before the 2% cash discount, special discount and points.
/// The BE recalculates every price; this is never sent as the total.
double estimateTotal(Map<String, int> cart, Map<String, Product> products) {
  var sum = 0.0;
  for (final MapEntry(key: id, value: qty) in cart.entries) {
    final p = products[id];
    if (p?.price == null || qty <= 0) continue;
    sum += p!.price! * qty * (1 - p.discountPct / 100);
  }
  return (sum * 100).roundToDouble() / 100;
}

List<Map<String, Object?>> _queued(SyncStatus status, String kind) => [
  for (final op in status.operations)
    if (op.kind == kind)
      if (jsonDecode(op.payload) case final Map<String, Object?> p) p,
];

/// Server orders plus the ones still queued, newest first.
List<FieldOrder> withPendingOrders(List<FieldOrder> orders, SyncStatus status) {
  final byId = {for (final o in orders) o.id: o};
  for (final p in _queued(status, OrderOps.orderCreate)) {
    final o = FieldOrder.fromJson(p, pending: true);
    if (o != null) byId.putIfAbsent(o.id, () => o);
  }
  return byId.values.toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}

/// Server returns plus the ones still queued, newest first.
List<ReturnRequest> withPendingReturns(
  List<ReturnRequest> returns,
  SyncStatus status,
) {
  final byId = {for (final r in returns) r.id: r};
  for (final p in _queued(status, OrderOps.returnCreate)) {
    final r = ReturnRequest.fromJson(p, pending: true);
    if (r != null) byId.putIfAbsent(r.id, () => r);
  }
  return byId.values.toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}
