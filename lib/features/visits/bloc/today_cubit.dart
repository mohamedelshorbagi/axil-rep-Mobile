import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/sync/client_id.dart';
import '../../plan/data/plan_models.dart';
import '../data/visit_models.dart';
import '../data/visit_repository.dart';

enum StopStatus { planned, inProgress, done }

/// One stop of the day: a scheduled visit, or an unplanned one the rep
/// added (then [scheduled] is null).
class TodayStop {
  const TodayStop({required this.accountId, this.scheduled, this.record});

  final String accountId;
  final ScheduledVisit? scheduled;
  final VisitRecord? record;

  StopStatus get status => record == null
      ? StopStatus.planned
      : record!.done
      ? StopStatus.done
      : StopStatus.inProgress;

  /// Planned time, or the check-in time of an unplanned visit.
  int? get minutes =>
      scheduled?.minutes ??
      switch (record?.checkIn?.at.toLocal()) {
        final DateTime t => t.hour * 60 + t.minute,
        null => null,
      };
}

class TodayState {
  const TodayState({
    required this.day,
    this.schedule = const [],
    this.accounts = const {},
    this.records = const [],
    this.loaded = false,
  });

  final DateTime day;
  final List<ScheduledVisit> schedule;
  final Map<String, PlanAccount> accounts;
  final List<VisitRecord> records;
  final bool loaded;

  List<TodayStop> get stops {
    final byScheduled = {
      for (final r in records)
        if (r.scheduledId != null) r.scheduledId!: r,
    };
    final list = [
      for (final s in schedule)
        TodayStop(
          accountId: s.accountId,
          scheduled: s,
          record: byScheduled[s.id],
        ),
      for (final r in records)
        if (r.unplanned) TodayStop(accountId: r.accountId, record: r),
    ];
    list.sort((a, b) => (a.minutes ?? 0).compareTo(b.minutes ?? 0));
    return list;
  }

  int get doneCount => stops.where((s) => s.status == StopStatus.done).length;

  /// The visit in progress, else the first one not done yet.
  TodayStop? get next =>
      stops.where((s) => s.status == StopStatus.inProgress).firstOrNull ??
      stops.where((s) => s.status == StopStatus.planned).firstOrNull;

  TodayState copyWith({
    List<ScheduledVisit>? schedule,
    Map<String, PlanAccount>? accounts,
    List<VisitRecord>? records,
  }) => TodayState(
    day: day,
    schedule: schedule ?? this.schedule,
    accounts: accounts ?? this.accounts,
    records: records ?? this.records,
    loaded: true,
  );
}

/// The medical rep's day (F-02): scheduled visits from the approved plan
/// plus unplanned ones, with what is done.
class TodayCubit extends Cubit<TodayState> {
  TodayCubit({required this._repo, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(TodayState(day: dateOnly((clock ?? DateTime.now)()))) {
    final day = isoDate(state.day);
    _subs = [
      _repo.watchSchedule(day).listen((s) => emit(state.copyWith(schedule: s))),
      _repo.watchAccounts().listen((a) => emit(state.copyWith(accounts: a))),
      _repo.watchRecords(day).listen((r) => emit(state.copyWith(records: r))),
    ];
  }

  final VisitRepository _repo;
  final DateTime Function() _clock;
  late final List<StreamSubscription<Object?>> _subs;

  /// The record to open for [stop]: its own, or a new one (saved at
  /// check-in).
  VisitRecord open(TodayStop stop) =>
      stop.record ??
      VisitRecord(
        id: newClientId(),
        day: isoDate(state.day),
        accountId: stop.accountId,
        scheduledId: stop.scheduled?.id,
      );

  /// MR-12: a visit that is not in the plan.
  VisitRecord unplanned(String accountId) => VisitRecord(
    id: newClientId(),
    day: isoDate(dateOnly(_clock())),
    accountId: accountId,
  );

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
