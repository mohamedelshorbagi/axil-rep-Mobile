import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/sync/sync_cubit.dart';
import '../../plan/data/plan_models.dart' show dateOnly, isoDate;
import '../../visits/data/visit_models.dart' show Product;
import '../data/delivery_models.dart';
import '../data/order_models.dart';
import '../data/sales_repository.dart';

/// Why a pharmacy is suggested for a visit today.
sealed class VisitSuggestion {
  const VisitSuggestion(this.pharmacy, this.days);

  final Pharmacy pharmacy;

  /// How many days ago (stock update or last visit).
  final int days;
}

class StaleStock extends VisitSuggestion {
  const StaleStock(super.pharmacy, super.days);
}

class LongSinceVisit extends VisitSuggestion {
  const LongSinceVisit(super.pharmacy, super.days);
}

class SalesDayState {
  const SalesDayState({
    required this.day,
    this.serverPharmacies = const {},
    this.products = const {},
    this.serverDeliveries = const [],
    this.serverVisits = const [],
    this.serverOrders = const [],
    this.serverReturns = const [],
    this.sync = const SyncStatus(),
    this.loaded = false,
  });

  /// Stock older than this many days makes the pharmacy a suggestion.
  static const staleStockDays = 2;

  /// No visit for this many days makes the pharmacy a suggestion.
  static const visitGapDays = 7;

  final DateTime day;
  final Map<String, Pharmacy> serverPharmacies;

  /// The pharmacies with the shelf counts of today's visits applied to
  /// their stock (AXILR-131).
  Map<String, Pharmacy> get pharmacies =>
      withVisitCounts(serverPharmacies, visits);
  final Map<String, Product> products;
  final List<Delivery> serverDeliveries;
  final List<PharmacyVisit> serverVisits;
  final List<FieldOrder> serverOrders;
  final List<ReturnRequest> serverReturns;
  final SyncStatus sync;
  final bool loaded;

  /// Today's deliveries with the rep's queued work applied: on the way
  /// first, then waiting to leave, then delivered.
  List<Delivery> get deliveries =>
      withPendingDeliveries(serverDeliveries, sync)..sort((a, b) {
        int rank(Delivery d) => switch (d.status) {
          DeliveryStatus.onTheWay => 0,
          DeliveryStatus.preparing => 1,
          DeliveryStatus.delivered => 2,
        };
        final r = rank(a).compareTo(rank(b));
        return r != 0 ? r : a.id.compareTo(b.id);
      });

  List<PharmacyVisit> get visits => [
    for (final v in withPendingVisits(serverVisits, sync))
      if (v.day == isoDate(day)) v,
  ];

  /// Today's visit to [pharmacyId]: the one in progress, else a done one.
  PharmacyVisit? visitFor(String pharmacyId) {
    final mine = visits.where((v) => v.pharmacyId == pharmacyId);
    return mine.where((v) => !v.done).firstOrNull ?? mine.firstOrNull;
  }

  /// Orders placed on behalf of pharmacies, queued ones included, newest
  /// first.
  List<FieldOrder> get orders => withPendingOrders(serverOrders, sync);

  /// Expired-stock returns, queued ones included, newest first.
  List<ReturnRequest> get returns => withPendingReturns(serverReturns, sync);

  int get deliveredCount =>
      deliveries.where((d) => d.status == DeliveryStatus.delivered).length;

  /// Pharmacies worth a visit today: stale stock or a long gap since the
  /// last visit, most overdue first, at most three. Visited today: left out.
  List<VisitSuggestion> get suggestions {
    final today = dateOnly(day);
    int daysSince(DateTime d) => today.difference(dateOnly(d)).inDays;
    final list = <VisitSuggestion>[];
    for (final p in pharmacies.values) {
      if (visitFor(p.id) != null) continue;
      final stock = p.stockUpdated;
      final visit = p.lastVisit;
      if (stock != null && daysSince(stock) >= staleStockDays) {
        list.add(StaleStock(p, daysSince(stock)));
      } else if (visit != null && daysSince(visit) >= visitGapDays) {
        list.add(LongSinceVisit(p, daysSince(visit)));
      }
    }
    list.sort((a, b) => b.days.compareTo(a.days));
    return list.take(3).toList();
  }

  SalesDayState copyWith({
    Map<String, Pharmacy>? serverPharmacies,
    Map<String, Product>? products,
    List<Delivery>? serverDeliveries,
    List<PharmacyVisit>? serverVisits,
    List<FieldOrder>? serverOrders,
    List<ReturnRequest>? serverReturns,
    SyncStatus? sync,
  }) => SalesDayState(
    day: day,
    serverPharmacies: serverPharmacies ?? this.serverPharmacies,
    products: products ?? this.products,
    serverDeliveries: serverDeliveries ?? this.serverDeliveries,
    serverVisits: serverVisits ?? this.serverVisits,
    serverOrders: serverOrders ?? this.serverOrders,
    serverReturns: serverReturns ?? this.serverReturns,
    sync: sync ?? this.sync,
    loaded: true,
  );
}

/// The sales rep's day (SR-01, SR-06): pharmacies, today's deliveries and
/// pharmacy visits, with the rep's queued work shown at once.
class SalesDayCubit extends Cubit<SalesDayState> {
  SalesDayCubit({
    required this._repo,
    required SyncCubit sync,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(
         SalesDayState(
           day: dateOnly((clock ?? DateTime.now)()),
           sync: sync.state,
         ),
       ) {
    final day = isoDate(state.day);
    _subs = [
      _repo.watchPharmacies().listen(
        (p) => emit(state.copyWith(serverPharmacies: p)),
      ),
      _repo.watchProducts().listen((p) => emit(state.copyWith(products: p))),
      _repo
          .watchDeliveries(day)
          .listen((d) => emit(state.copyWith(serverDeliveries: d))),
      _repo
          .watchVisits(day)
          .listen((v) => emit(state.copyWith(serverVisits: v))),
      _repo.watchOrders().listen((o) => emit(state.copyWith(serverOrders: o))),
      _repo.watchReturns().listen(
        (r) => emit(state.copyWith(serverReturns: r)),
      ),
      sync.stream.listen((s) => emit(state.copyWith(sync: s))),
    ];
  }

  final SalesRepository _repo;
  final DateTime Function() _clock;
  late final List<StreamSubscription<Object?>> _subs;

  /// The rep leaves with the order (SR-06); works offline.
  Future<void> start(Delivery d) async {
    if (d.status != DeliveryStatus.preparing) return;
    await _repo.start(d, _clock());
  }

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
