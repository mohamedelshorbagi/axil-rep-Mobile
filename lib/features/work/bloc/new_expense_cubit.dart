import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/camera/photo_capture.dart';
import '../../../core/sync/client_id.dart';
import '../../plan/data/plan_models.dart' show isoDate;
import '../data/work_models.dart';
import '../data/work_repository.dart';

/// What still stops the expense from being sent.
enum ExpenseProblem { type, amount, receipt }

class NewExpenseState {
  const NewExpenseState({
    required this.date,
    this.type,
    this.amount = '',
    this.note = '',
    this.receipt,
    this.cameraDenied = false,
    this.showProblems = false,
    this.sending = false,
    this.sent = false,
  });

  final ExpenseType? type;

  /// As typed.
  final String amount;

  /// The day the money was spent.
  final DateTime date;
  final String note;
  final Photo? receipt;
  final bool cameraDenied;

  /// Problems are shown only after the rep tries to send.
  final bool showProblems;
  final bool sending;
  final bool sent;

  /// EGP above 0 and up to 100,000, with at most two decimals.
  num? get value {
    final text = amount.trim().replaceAll(',', '.');
    if (!RegExp(r'^\d{1,6}(\.\d{1,2})?$').hasMatch(text)) return null;
    final v = num.parse(text);
    return v > 0 && v <= 100000 ? v : null;
  }

  Set<ExpenseProblem> get problems => {
    if (type == null) ExpenseProblem.type,
    if (value == null) ExpenseProblem.amount,
    if (receipt == null) ExpenseProblem.receipt,
  };

  NewExpenseState copyWith({
    ExpenseType? type,
    String? amount,
    DateTime? date,
    String? note,
    Photo? receipt,
    bool? cameraDenied,
    bool? showProblems,
    bool? sending,
    bool? sent,
  }) => NewExpenseState(
    type: type ?? this.type,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    note: note ?? this.note,
    receipt: receipt ?? this.receipt,
    cameraDenied: cameraDenied ?? this.cameraDenied,
    showProblems: showProblems ?? this.showProblems,
    sending: sending ?? this.sending,
    sent: sent ?? this.sent,
  );
}

/// A new expense with its receipt photo (F-07). It is queued on the phone
/// and goes to the manager for approval when there is signal.
class NewExpenseCubit extends Cubit<NewExpenseState> {
  NewExpenseCubit({
    required this._repo,
    required this._camera,
    DateTime Function()? clock,
    String Function()? newId,
  }) : _clock = clock ?? DateTime.now,
       _newId = newId ?? newClientId,
       super(NewExpenseState(date: _day((clock ?? DateTime.now)())));

  final WorkRepository _repo;
  final PhotoCapture _camera;
  final DateTime Function() _clock;
  final String Function() _newId;

  /// How far back an expense can be dated.
  static const maxDaysBack = 60;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime get today => _day(_clock());
  DateTime get earliest => today.subtract(const Duration(days: maxDaysBack));

  void setType(ExpenseType? v) => emit(state.copyWith(type: v));
  void setAmount(String v) => emit(state.copyWith(amount: v));
  void setNote(String v) => emit(state.copyWith(note: v));

  /// Keeps the day between [earliest] and [today].
  void setDate(DateTime d) {
    final day = _day(d);
    emit(
      state.copyWith(
        date: day.isAfter(today)
            ? today
            : day.isBefore(earliest)
            ? earliest
            : day,
      ),
    );
  }

  Future<void> takeReceipt() async {
    final result = await _camera.take();
    if (isClosed) return;
    switch (result) {
      case PhotoTaken(:final photo):
        emit(state.copyWith(receipt: photo, cameraDenied: false));
      case PhotoDenied():
        emit(state.copyWith(cameraDenied: true));
      case PhotoCancelled():
        break;
    }
  }

  /// Queues the expense; false (and the problems shown) when something is
  /// missing.
  Future<bool> send() async {
    if (state.sending || state.sent) return false;
    if (state.problems.isNotEmpty) {
      emit(state.copyWith(showProblems: true));
      return false;
    }
    emit(state.copyWith(sending: true));
    await _repo.submitExpense(
      id: _newId(),
      type: state.type!,
      amount: state.value!,
      date: isoDate(state.date),
      note: state.note,
      receipt: state.receipt!,
      at: _clock(),
    );
    if (isClosed) return true;
    emit(state.copyWith(sending: false, sent: true));
    return true;
  }
}
