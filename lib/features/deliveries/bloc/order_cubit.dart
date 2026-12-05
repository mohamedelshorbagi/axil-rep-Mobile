import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/sync/client_id.dart';
import '../../visits/data/visit_models.dart' show Product;
import '../data/delivery_models.dart';
import '../data/order_models.dart';
import '../data/sales_repository.dart';

class OrderState {
  const OrderState({
    this.cart = const {},
    this.pay = PayMethod.cash,
    this.sending = false,
    this.sent = false,
  });

  /// Packs per product ID.
  final Map<String, int> cart;
  final PayMethod pay;
  final bool sending;
  final bool sent;

  int get packs => cart.values.fold(0, (a, b) => a + b);

  bool get canSend => packs > 0 && !sending && !sent;

  OrderState copyWith({
    Map<String, int>? cart,
    PayMethod? pay,
    bool? sending,
    bool? sent,
  }) => OrderState(
    cart: cart ?? this.cart,
    pay: pay ?? this.pay,
    sending: sending ?? this.sending,
    sent: sent ?? this.sent,
  );
}

/// An order placed by the sales rep on behalf of a pharmacy (G4). It is
/// queued with a client ID, so it works offline and is never sent twice.
class OrderCubit extends Cubit<OrderState> {
  OrderCubit({
    required this._repo,
    required this.pharmacyId,
    required this.products,
    DateTime Function()? clock,
    String Function()? newId,
  }) : _clock = clock ?? DateTime.now,
       _newId = newId ?? newClientId,
       super(const OrderState());

  final SalesRepository _repo;
  final String pharmacyId;

  /// Orderable products (with a price).
  final Map<String, Product> products;
  final DateTime Function() _clock;
  final String Function() _newId;

  /// The most packs of one product in one order; a typo guard.
  static const maxQty = 9999;

  double get estimate => estimateTotal(state.cart, products);

  void setQty(String productId, int qty) {
    if (state.sent || !products.containsKey(productId)) return;
    final cart = {...state.cart};
    final q = qty.clamp(0, maxQty);
    if (q == 0) {
      cart.remove(productId);
    } else {
      cart[productId] = q;
    }
    emit(state.copyWith(cart: cart));
  }

  void add(String productId, int by) =>
      setQty(productId, (state.cart[productId] ?? 0) + by);

  void setPay(PayMethod pay) {
    if (!state.sent) emit(state.copyWith(pay: pay));
  }

  /// Queues the order; true when it was queued.
  Future<bool> send() async {
    if (!state.canSend) return false;
    emit(state.copyWith(sending: true));
    await _repo.createOrder(
      id: _newId(),
      pharmacyId: pharmacyId,
      cart: state.cart,
      pay: state.pay,
      at: _clock(),
    );
    emit(state.copyWith(sending: false, sent: true));
    return true;
  }
}
