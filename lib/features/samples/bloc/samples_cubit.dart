import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../plan/data/plan_models.dart';
import '../../visits/data/visit_models.dart';
import '../../visits/data/visit_repository.dart';
import '../data/sample_models.dart';
import '../data/sample_repository.dart';

class SamplesState {
  const SamplesState({
    this.bag = SampleBag.empty,
    this.handouts = const [],
    this.requests = const [],
    this.products = const {},
    this.accounts = const {},
    this.loaded = false,
  });

  final SampleBag bag;
  final List<Handout> handouts;
  final List<SampleRequest> requests;
  final Map<String, Product> products;
  final Map<String, PlanAccount> accounts;
  final bool loaded;

  List<SampleRequest> get waiting => [
    for (final r in requests)
      if (r.waiting) r,
  ];

  SamplesState copyWith({
    SampleBag? bag,
    List<Handout>? handouts,
    List<SampleRequest>? requests,
    Map<String, Product>? products,
    Map<String, PlanAccount>? accounts,
    bool? loaded,
  }) => SamplesState(
    bag: bag ?? this.bag,
    handouts: handouts ?? this.handouts,
    requests: requests ?? this.requests,
    products: products ?? this.products,
    accounts: accounts ?? this.accounts,
    loaded: loaded ?? this.loaded,
  );
}

/// My samples (MR-16): the bag, the recent handouts and the requests for
/// more, all from the phone so they work offline.
class SamplesCubit extends Cubit<SamplesState> {
  SamplesCubit({required VisitRepository visits})
    : _samples = visits.samples,
      super(const SamplesState()) {
    _subs = [
      _samples.watchBag().listen(
        (b) => emit(state.copyWith(bag: b, loaded: true)),
      ),
      _samples.watchHandouts().listen((h) => emit(state.copyWith(handouts: h))),
      _samples.watchRequests().listen((r) => emit(state.copyWith(requests: r))),
      visits.watchProducts().listen(
        (p) => emit(state.copyWith(products: {for (final x in p) x.id: x})),
      ),
      visits.watchAccounts().listen((a) => emit(state.copyWith(accounts: a))),
    ];
  }

  final SampleRepository _samples;
  late final List<StreamSubscription<Object?>> _subs;

  /// Asks the manager for [qty] more units of [productId]; false when the
  /// request is not valid.
  Future<bool> requestMore(String productId, int qty, String note) async {
    if (qty <= 0 || qty > 9999 || state.bag.line(productId) == null) {
      return false;
    }
    await _samples.requestMore(productId, qty, note);
    return true;
  }

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
