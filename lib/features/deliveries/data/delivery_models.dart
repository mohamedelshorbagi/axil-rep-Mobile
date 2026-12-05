import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../../core/location/check_in.dart';
import '../../../core/sync/sync_cubit.dart';

/// Text in English and Arabic as the BE sends it (`{ "en", "ar" }`).
@immutable
class LocalText {
  const LocalText(this.values);

  final Map<String, String> values;

  static const empty = LocalText({});

  String of(Locale locale) =>
      values[locale.languageCode] ??
      values['en'] ??
      (values.isEmpty ? '' : values.values.first);

  static LocalText fromJson(Object? json) => LocalText({
    if (json is Map<String, Object?>)
      for (final e in json.entries)
        if (e.value is String) e.key: e.value! as String,
  });
}

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

double? _num(Object? v) => v is num ? v.toDouble() : null;

String? _str(Object? v) => v is String && v.trim().isNotEmpty ? v : null;

/// How many packs of a product the pharmacy had when last updated.
@immutable
class StockLine {
  const StockLine({
    required this.productId,
    required this.qty,
    required this.updated,
  });

  final String productId;
  final int qty;
  final DateTime updated;

  /// Under this many packs the line is shown as low.
  static const low = 5;

  static StockLine? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['productId'], qty = json['qty'];
    final updated = _date(json['updated']);
    if (id is! String || qty is! int || updated == null) return null;
    return StockLine(productId: id, qty: qty, updated: updated);
  }
}

/// A customer pharmacy of the sales rep (pulled `pharmacy` record).
@immutable
class Pharmacy {
  const Pharmacy({
    required this.id,
    required this.name,
    this.area = LocalText.empty,
    this.address = LocalText.empty,
    this.lat,
    this.lng,
    this.contact,
    this.phone,
    this.bestTime = LocalText.empty,
    this.stock = const [],
    this.lastVisit,
  });

  final String id;
  final LocalText name;
  final LocalText area;
  final LocalText address;
  final double? lat;
  final double? lng;
  final String? contact;
  final String? phone;
  final LocalText bestTime;
  final List<StockLine> stock;

  /// The last sales rep visit the BE knows of.
  final DateTime? lastVisit;

  Pharmacy withStock(List<StockLine> stock) => Pharmacy(
    id: id,
    name: name,
    area: area,
    address: address,
    lat: lat,
    lng: lng,
    contact: contact,
    phone: phone,
    bestTime: bestTime,
    stock: stock,
    lastVisit: lastVisit,
  );

  /// When the stock was last updated; null without stock lines.
  DateTime? get stockUpdated => stock.isEmpty
      ? null
      : stock.map((s) => s.updated).reduce((a, b) => a.isAfter(b) ? a : b);

  static Pharmacy? fromJson(String id, Object? json) {
    if (json is! Map<String, Object?>) return null;
    final name = LocalText.fromJson(json['name']);
    if (name.values.isEmpty) return null;
    final stock = json['stock'];
    return Pharmacy(
      id: id,
      name: name,
      area: LocalText.fromJson(json['area']),
      address: LocalText.fromJson(json['address']),
      lat: _num(json['lat']),
      lng: _num(json['lng']),
      contact: _str(json['contact']),
      phone: _str(json['phone']),
      bestTime: LocalText.fromJson(json['bestTime']),
      stock: [
        if (stock is List<Object?>)
          for (final s in stock) ?StockLine.fromJson(s),
      ],
      lastVisit: _date(json['lastVisit']),
    );
  }
}

enum DeliveryStatus {
  preparing('preparing'),
  onTheWay('ontheway'),
  delivered('delivered');

  const DeliveryStatus(this.code);

  /// The order state name the BE uses.
  final String code;

  static DeliveryStatus? parse(Object? code) =>
      values.where((s) => s.code == code).firstOrNull;
}

enum PayMethod { cash, credit }

@immutable
class DeliveryLine {
  const DeliveryLine({required this.productId, required this.qty});

  final String productId;
  final int qty;

  static DeliveryLine? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['productId'], qty = json['qty'];
    if (id is! String || qty is! int) return null;
    return DeliveryLine(productId: id, qty: qty);
  }
}

/// An order assigned to the sales rep for delivery today (pulled
/// `delivery` record, id = order number). [total] is the server's figure;
/// the app never computes prices.
@immutable
class Delivery {
  const Delivery({
    required this.id,
    required this.pharmacyId,
    required this.day,
    required this.status,
    this.lines = const [],
    this.total = 0,
    this.pay = PayMethod.cash,
    this.checkIn,
    this.deliveredAt,
    this.pending = false,
  });

  final String id;
  final String pharmacyId;

  /// `YYYY-MM-DD`.
  final String day;
  final DeliveryStatus status;
  final List<DeliveryLine> lines;

  /// Order total in EGP as the BE computed it.
  final num total;
  final PayMethod pay;
  final CheckIn? checkIn;
  final DateTime? deliveredAt;

  /// Something the rep did is still waiting in the queue.
  final bool pending;

  Delivery copyWith({
    DeliveryStatus? status,
    CheckIn? checkIn,
    DateTime? deliveredAt,
    bool? pending,
  }) => Delivery(
    id: id,
    pharmacyId: pharmacyId,
    day: day,
    status: status ?? this.status,
    lines: lines,
    total: total,
    pay: pay,
    checkIn: checkIn ?? this.checkIn,
    deliveredAt: deliveredAt ?? this.deliveredAt,
    pending: pending ?? this.pending,
  );

  static Delivery? fromJson(String id, Object? json) {
    if (json is! Map<String, Object?>) return null;
    final pharmacy = json['pharmacyId'], day = json['day'];
    final status = DeliveryStatus.parse(json['status']);
    if (pharmacy is! String || day is! String || status == null) return null;
    final lines = json['lines'];
    return Delivery(
      id: id,
      pharmacyId: pharmacy,
      day: day,
      status: status,
      lines: [
        if (lines is List<Object?>)
          for (final l in lines) ?DeliveryLine.fromJson(l),
      ],
      total: json['total'] is num ? json['total']! as num : 0,
      pay: json['pay'] == 'credit' ? PayMethod.credit : PayMethod.cash,
      checkIn: CheckIn.fromJson(json['checkIn']),
      deliveredAt: _date(json['deliveredAt']),
    );
  }
}

/// The three checks of a sales rep pharmacy visit (SR-03).
enum VisitCheck { displayed, stockChecked, offerExplained }

/// A sales rep visit to a pharmacy: check-in, then a short form.
@immutable
class PharmacyVisit {
  const PharmacyVisit({
    required this.id,
    required this.pharmacyId,
    required this.day,
    required this.checkIn,
    this.checks = const {},
    this.note = '',
    this.finishedAt,
    this.availability = const {},
    this.hasPhoto = false,
  });

  /// Client-generated ID.
  final String id;
  final String pharmacyId;
  final String day;
  final CheckIn checkIn;
  final Set<VisitCheck> checks;
  final String note;
  final DateTime? finishedAt;

  /// Packs counted on the shelf per product (AXILR-131); a product left
  /// out was not counted, 0 means it is not on the shelf.
  final Map<String, int> availability;

  /// A shelf photo was taken.
  final bool hasPhoto;

  bool get done => finishedAt != null;

  PharmacyVisit copyWith({
    Set<VisitCheck>? checks,
    String? note,
    DateTime? finishedAt,
    Map<String, int>? availability,
    bool? hasPhoto,
  }) => PharmacyVisit(
    id: id,
    pharmacyId: pharmacyId,
    day: day,
    checkIn: checkIn,
    checks: checks ?? this.checks,
    note: note ?? this.note,
    finishedAt: finishedAt ?? this.finishedAt,
    availability: availability ?? this.availability,
    hasPhoto: hasPhoto ?? this.hasPhoto,
  );

  static PharmacyVisit? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'], pharmacy = json['pharmacyId'], day = json['day'];
    final checkIn = CheckIn.fromJson(json['checkIn']);
    if (id is! String ||
        pharmacy is! String ||
        day is! String ||
        checkIn == null) {
      return null;
    }
    final checks = json['checks'];
    final counts = json['availability'];
    return PharmacyVisit(
      id: id,
      pharmacyId: pharmacy,
      day: day,
      checkIn: checkIn,
      checks: {
        if (checks is Map<String, Object?>)
          for (final c in VisitCheck.values)
            if (checks[c.name] == true) c,
      },
      note: json['note'] is String ? json['note']! as String : '',
      finishedAt: _date(json['finishedAt']),
      availability: {
        if (counts is List<Object?>)
          for (final c in counts)
            if (c case {'productId': final String p, 'qty': final int q}
                when q >= 0)
              p: q,
      },
      hasPhoto: json['hasPhoto'] == true || json['photo'] is String,
    );
  }
}

/// Operation kinds the sales rep side queues (proposed contract in
/// docs/INTEGRATION.md).
abstract final class SalesOps {
  static const deliveryStart = 'delivery.start';
  static const deliveryCheckIn = 'delivery.checkin';
  static const deliveryProof = 'delivery.proof';
  static const visitCheckIn = 'pharmacy_visit.checkin';
  static const visitReport = 'pharmacy_visit.report';
}

/// Applies what is still in the queue to the deliveries the server sent,
/// so the rep sees offline work at once.
List<Delivery> withPendingDeliveries(
  List<Delivery> deliveries,
  SyncStatus status,
) {
  final byId = {for (final d in deliveries) d.id: d};
  for (final op in status.operations) {
    final payload = jsonDecode(op.payload);
    if (payload is! Map<String, Object?>) continue;
    final d = byId[payload['id']];
    if (d == null) continue;
    byId[d.id] = switch (op.kind) {
      SalesOps.deliveryStart when d.status == DeliveryStatus.preparing =>
        d.copyWith(status: DeliveryStatus.onTheWay, pending: true),
      SalesOps.deliveryCheckIn => d.copyWith(
        checkIn: CheckIn.fromJson(payload),
        pending: true,
      ),
      SalesOps.deliveryProof => d.copyWith(
        status: DeliveryStatus.delivered,
        deliveredAt: _date(payload['deliveredAt']),
        pending: true,
      ),
      _ => d,
    };
  }
  return [for (final d in deliveries) byId[d.id]!];
}

/// Pharmacy visits from the server merged with the ones still queued.
List<PharmacyVisit> withPendingVisits(
  List<PharmacyVisit> visits,
  SyncStatus status,
) {
  final byId = {for (final v in visits) v.id: v};
  for (final op in status.operations) {
    final payload = jsonDecode(op.payload);
    if (payload is! Map<String, Object?>) continue;
    switch (op.kind) {
      case SalesOps.visitCheckIn:
        // `{ id, pharmacyId, day, checkIn }`.
        final v = PharmacyVisit.fromJson(payload);
        if (v != null) byId.putIfAbsent(v.id, () => v);
      case SalesOps.visitReport:
        final v = byId[payload['id']];
        final report = PharmacyVisit.fromJson({
          if (v != null) ...{
            'id': v.id,
            'pharmacyId': v.pharmacyId,
            'day': v.day,
            'checkIn': v.checkIn.toJson(),
          },
          ...payload,
        });
        if (report != null) byId[report.id] = report;
    }
  }
  return byId.values.toList();
}

/// Pharmacies with the shelf counts of saved visits applied to their stock
/// (AXILR-131), so the stock shows what the rep just counted, offline too.
/// A count replaces a stock line only when it is newer.
Map<String, Pharmacy> withVisitCounts(
  Map<String, Pharmacy> pharmacies,
  List<PharmacyVisit> visits,
) {
  final result = {...pharmacies};
  for (final v in visits) {
    final p = result[v.pharmacyId];
    final at = v.finishedAt?.toLocal();
    if (p == null || at == null || v.availability.isEmpty) continue;
    final day = DateTime(at.year, at.month, at.day);
    final lines = {for (final s in p.stock) s.productId: s};
    for (final MapEntry(key: id, value: qty) in v.availability.entries) {
      final old = lines[id];
      if (old != null && old.updated.isAfter(day)) continue;
      lines[id] = StockLine(productId: id, qty: qty, updated: day);
    }
    result[p.id] = p.withStock(lines.values.toList());
  }
  return result;
}
