import 'package:material_ui/material_ui.dart';

import '../../visits/data/visit_models.dart';

int _count(Object? v) => switch (v) {
  final num n when n > 0 => n.round(),
  _ => 0,
};

/// One product in the rep's sample bag, a pulled `sample_bag` record
/// (keyed by product): what the office allocated and what it has counted
/// as given so far.
@immutable
class BagItem {
  const BagItem({
    required this.productId,
    required this.allocated,
    this.given = 0,
    this.batch,
    this.expiry,
  });

  final String productId;
  final int allocated;

  /// Given out as the office counts it (visits it has received).
  final int given;
  final String? batch;

  /// `YYYY-MM` or `YYYY-MM-DD`, shown as sent.
  final String? expiry;

  static BagItem? fromJson(String id, Map<String, Object?> json) {
    final allocated = _count(json['allocated']);
    if (allocated <= 0) return null;
    return BagItem(
      productId: id,
      allocated: allocated,
      given: _count(json['given']),
      batch: json['batch'] is String ? json['batch']! as String : null,
      expiry: json['expiry'] is String ? json['expiry']! as String : null,
    );
  }
}

/// A product line of the bag with what is still on the phone.
@immutable
class BagLine {
  const BagLine({required this.item, this.onPhone = 0});

  final BagItem item;

  /// Given in visits finished on the phone that the office has not counted.
  final int onPhone;

  String get productId => item.productId;
  int get allocated => item.allocated;
  int get given => item.given + onPhone;

  /// Never below zero.
  int get left => (allocated - given).clamp(0, allocated);

  /// Under 15 % of the allocation left.
  bool get low => left < allocated * 0.15;
}

/// The rep's sample bag (MR-16): allocated, given and left per product.
@immutable
class SampleBag {
  const SampleBag(this.lines);

  static const empty = SampleBag([]);

  final List<BagLine> lines;

  BagLine? line(String productId) =>
      lines.where((l) => l.productId == productId).firstOrNull;

  /// What is left of [productId]; 0 when it is not in the bag.
  int left(String productId) => line(productId)?.left ?? 0;

  int get allocated => lines.fold(0, (a, l) => a + l.allocated);
  int get given => lines.fold(0, (a, l) => a + l.given);
  int get leftTotal => lines.fold(0, (a, l) => a + l.left);
  List<BagLine> get lowLines => [
    for (final l in lines)
      if (l.low) l,
  ];

  /// The bag from the pulled records, less the samples of visits finished
  /// on the phone that no pulled `sample_handout` covers yet.
  factory SampleBag.build(
    List<BagItem> items,
    Set<String> handoutIds,
    List<VisitRecord> visits,
  ) {
    final onPhone = <String, int>{};
    for (final v in visits) {
      if (!v.done || handoutIds.contains(v.id)) continue;
      for (final e in v.samples.entries) {
        if (e.value > 0) onPhone[e.key] = (onPhone[e.key] ?? 0) + e.value;
      }
    }
    final sorted = [...items]
      ..sort((a, b) => a.productId.compareTo(b.productId));
    return SampleBag([
      for (final i in sorted)
        BagLine(item: i, onPhone: onPhone[i.productId] ?? 0),
    ]);
  }
}

/// Samples handed to a doctor in one visit, signed by the doctor.
@immutable
class Handout {
  const Handout({
    required this.id,
    required this.accountId,
    required this.at,
    required this.items,
    this.signed = true,
    this.onPhone = false,
  });

  /// The visit's ID.
  final String id;
  final String accountId;
  final DateTime at;

  /// Units per product, in the order given.
  final Map<String, int> items;
  final bool signed;

  /// Finished on the phone; the office has not counted it yet.
  final bool onPhone;

  int get units => items.values.fold(0, (a, b) => a + b);

  /// A pulled `sample_handout` record (keyed by the visit ID).
  static Handout? fromJson(String id, Map<String, Object?> json) {
    final account = json['accountId'];
    final at = DateTime.tryParse('${json['at']}');
    final items = <String, int>{
      if (json['items'] case final List<Object?> l)
        for (final i in l)
          if (i case {'productId': final String p, 'qty': final num q}
              when q > 0)
            p: q.round(),
    };
    if (account is! String || at == null || items.isEmpty) return null;
    return Handout(
      id: id,
      accountId: account,
      at: at,
      items: items,
      signed: json['signed'] != false,
    );
  }

  /// Pulled handouts and the ones still on the phone, newest first.
  static List<Handout> merge(List<Handout> pulled, List<VisitRecord> visits) {
    final ids = {for (final h in pulled) h.id};
    return [
      ...pulled,
      for (final v in visits)
        if (v.done && !ids.contains(v.id) && v.sampleUnits > 0)
          Handout(
            id: v.id,
            accountId: v.accountId,
            at: v.finishedAt!,
            items: {
              for (final e in v.samples.entries)
                if (e.value > 0) e.key: e.value,
            },
            signed: v.signature != null,
            onPhone: true,
          ),
    ]..sort((a, b) => b.at.compareTo(a.at));
  }
}

/// Where a request for more samples stands.
enum SampleRequestStatus { sending, pending, approved, rejected }

/// A request to the manager for more samples of a product.
@immutable
class SampleRequest {
  const SampleRequest({
    required this.id,
    required this.productId,
    required this.qty,
    this.note = '',
    this.status = SampleRequestStatus.pending,
  });

  final String id;
  final String productId;
  final int qty;
  final String note;
  final SampleRequestStatus status;

  bool get waiting =>
      status == SampleRequestStatus.sending ||
      status == SampleRequestStatus.pending;

  Map<String, Object?> toJson() => {
    'id': id,
    'productId': productId,
    'qty': qty,
    'note': note.trim(),
  };

  /// A pulled `sample_request` record or a queued payload.
  static SampleRequest? fromJson(Object? json, {SampleRequestStatus? status}) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'], product = json['productId'];
    final qty = _count(json['qty']);
    if (id is! String || product is! String || qty <= 0) return null;
    return SampleRequest(
      id: id,
      productId: product,
      qty: qty,
      note: json['note'] is String ? json['note']! as String : '',
      status:
          status ??
          SampleRequestStatus.values
              .where((s) => s.name == json['status'])
              .firstOrNull ??
          SampleRequestStatus.pending,
    );
  }
}
