import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/camera/photo_capture.dart';
import '../../../core/sync/client_id.dart';
import '../data/sales_repository.dart';

/// What still stops the return from being sent.
enum ReturnProblem { product, qty, expiry, batch }

class ReturnState {
  const ReturnState({
    this.productId,
    this.qty = '',
    this.expiry,
    this.batch = '',
    this.photo,
    this.cameraDenied = false,
    this.showProblems = false,
    this.sending = false,
    this.sent = false,
  });

  final String? productId;

  /// As typed.
  final String qty;

  /// `YYYY-MM`.
  final String? expiry;
  final String batch;
  final Photo? photo;
  final bool cameraDenied;

  /// Problems are shown only after the rep tries to send.
  final bool showProblems;
  final bool sending;
  final bool sent;

  int? get quantity {
    final q = int.tryParse(qty.trim());
    return q != null && q >= 1 && q <= 9999 ? q : null;
  }

  Set<ReturnProblem> get problems => {
    if (productId == null) ReturnProblem.product,
    if (quantity == null) ReturnProblem.qty,
    if (expiry == null) ReturnProblem.expiry,
    if (batch.trim().isEmpty) ReturnProblem.batch,
  };

  ReturnState copyWith({
    String? productId,
    String? qty,
    String? expiry,
    String? batch,
    Photo? photo,
    bool? cameraDenied,
    bool? showProblems,
    bool? sending,
    bool? sent,
  }) => ReturnState(
    productId: productId ?? this.productId,
    qty: qty ?? this.qty,
    expiry: expiry ?? this.expiry,
    batch: batch ?? this.batch,
    photo: photo ?? this.photo,
    cameraDenied: cameraDenied ?? this.cameraDenied,
    showProblems: showProblems ?? this.showProblems,
    sending: sending ?? this.sending,
    sent: sent ?? this.sent,
  );
}

/// An expired-stock return raised by the sales rep for a pharmacy (G10).
/// The photo of the packs is optional; the manager approves or rejects.
class ReturnCubit extends Cubit<ReturnState> {
  ReturnCubit({
    required this._repo,
    required this._camera,
    required this.pharmacyId,
    DateTime Function()? clock,
    String Function()? newId,
  }) : _clock = clock ?? DateTime.now,
       _newId = newId ?? newClientId,
       super(const ReturnState());

  final SalesRepository _repo;
  final PhotoCapture _camera;
  final String pharmacyId;
  final DateTime Function() _clock;
  final String Function() _newId;

  /// Expiry months the rep can pick (`YYYY-MM`), newest first: six months
  /// ahead (about to expire) back to two years ago.
  List<String> get expiryOptions {
    final now = _clock();
    return [
      for (var i = 6; i >= -24; i--) _month(DateTime(now.year, now.month + i)),
    ];
  }

  static String _month(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}';

  void setProduct(String? id) => emit(state.copyWith(productId: id));
  void setQty(String v) => emit(state.copyWith(qty: v));
  void setExpiry(String? v) => emit(state.copyWith(expiry: v));
  void setBatch(String v) => emit(state.copyWith(batch: v));

  Future<void> takePhoto() async {
    final result = await _camera.take();
    if (isClosed) return;
    switch (result) {
      case PhotoTaken(:final photo):
        emit(state.copyWith(photo: photo, cameraDenied: false));
      case PhotoDenied():
        emit(state.copyWith(cameraDenied: true));
      case PhotoCancelled():
        break;
    }
  }

  /// Queues the return; false (and the problems shown) when something is
  /// missing.
  Future<bool> send() async {
    if (state.sending || state.sent) return false;
    if (state.problems.isNotEmpty) {
      emit(state.copyWith(showProblems: true));
      return false;
    }
    emit(state.copyWith(sending: true));
    await _repo.createReturn(
      id: _newId(),
      pharmacyId: pharmacyId,
      productId: state.productId!,
      qty: state.quantity!,
      expiry: state.expiry!,
      batch: state.batch,
      photo: state.photo,
      at: _clock(),
    );
    emit(state.copyWith(sending: false, sent: true));
    return true;
  }
}
