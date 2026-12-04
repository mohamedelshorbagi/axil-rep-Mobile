import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/sync/sync_cubit.dart';
import '../../plan/data/plan_models.dart';
import '../data/visit_models.dart';
import '../data/visit_repository.dart';

class FollowUpsState {
  const FollowUpsState({
    required this.today,
    this.reminders = const [],
    this.requests = const [],
    this.accounts = const {},
  });

  final DateTime today;

  /// Open reminders, soonest first.
  final List<Reminder> reminders;

  /// Doctor requests, the ones still being handled first.
  final List<RequestStatus> requests;
  final Map<String, PlanAccount> accounts;

  /// Reminders due today or overdue.
  int get dueCount => reminders.where((r) => !r.due.isAfter(today)).length;
}

/// Reminders and doctor requests (G5): what the server has, plus what the
/// rep recorded offline and is still in the sync queue.
class FollowUpsCubit extends Cubit<FollowUpsState> {
  FollowUpsCubit({
    required this._repo,
    required this._sync,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(FollowUpsState(today: dateOnly((clock ?? DateTime.now)()))) {
    _subs = [
      _repo.watchReminders().listen((r) {
        _reminders = r;
        _refresh();
      }),
      _repo.watchRequests().listen((r) {
        _requests = r;
        _refresh();
      }),
      _repo.watchAccounts().listen((a) {
        _accounts = a;
        _refresh();
      }),
      _sync.stream.listen((_) => _refresh()),
    ];
  }

  final VisitRepository _repo;
  final SyncCubit _sync;
  final DateTime Function() _clock;
  late final List<StreamSubscription<Object?>> _subs;

  List<Reminder> _reminders = const [];
  List<RequestStatus> _requests = const [];
  Map<String, PlanAccount> _accounts = const {};

  void _refresh() {
    if (isClosed) return;
    final pending = VisitRepository.pending(_sync.state);
    final byId = {
      for (final r in pending.created) r.id: r,
      for (final r in _reminders) r.id: r,
    };
    final reminders = [
      for (final r in byId.values)
        if (!r.done && !pending.done.contains(r.id)) r,
    ]..sort((a, b) => a.due.compareTo(b.due));
    final known = {for (final r in _requests) r.request.id};
    final requests = [
      for (final r in pending.requests)
        if (!known.contains(r.request.id)) r,
      ..._requests,
    ]..sort((a, b) => a.status.index.compareTo(b.status.index));
    emit(
      FollowUpsState(
        today: dateOnly(_clock()),
        reminders: reminders,
        requests: requests,
        accounts: _accounts,
      ),
    );
  }

  /// Marks a reminder done; works offline.
  Future<void> complete(Reminder reminder) =>
      _repo.completeReminder(reminder, _clock());

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
