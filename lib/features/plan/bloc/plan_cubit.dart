import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/sync/sync_cubit.dart';
import '../data/plan_models.dart';
import '../data/plan_repository.dart';

@immutable
class PlanState {
  const PlanState({
    required this.weekStart,
    this.accounts = const {},
    this.plan,
    this.status = PlanStatus.none,
    this.reason,
    this.waitingToSend = false,
    this.sentBefore = false,
    this.loaded = false,
    this.thisWeek,
    this.lastWeek,
    this.edit,
    this.today,
    this.coreRate,
  });

  /// The week being planned: the next working week.
  final DateTime weekStart;
  final Map<String, PlanAccount> accounts;

  /// The plan to show: the draft, else the one waiting to send, else the
  /// server's copy.
  final WeekPlan? plan;
  final PlanStatus status;

  /// The manager's reason when the plan was sent back.
  final String? reason;

  /// Submitted on this phone but not yet received by the server.
  final bool waitingToSend;

  /// A draft of a plan that was already submitted once (resubmit).
  final bool sentBefore;
  final bool loaded;

  /// The current and the previous week as the server has them, for the
  /// three-week view and copy week (G6).
  final ServerPlan? thisWeek;
  final ServerPlan? lastWeek;

  /// A change the manager made to next week's plan that the rep has not
  /// dismissed yet.
  final ManagerEdit? edit;

  /// Today's date, to mark today and the days already past.
  final DateTime? today;

  /// The rep's own figures for today; null until the server sends today's.
  final CoreRateDay? coreRate;

  /// Start of the current week.
  DateTime get thisWeekStart => weekStart.subtract(const Duration(days: 7));

  /// Start of the previous week.
  DateTime get lastWeekStart => weekStart.subtract(const Duration(days: 14));

  /// An approved plan is locked.
  bool get editable => status != PlanStatus.approved;

  PlanState copyWith({
    Map<String, PlanAccount>? accounts,
    WeekPlan? plan,
    PlanStatus? status,
    bool? sentBefore,
  }) => PlanState(
    weekStart: weekStart,
    accounts: accounts ?? this.accounts,
    plan: plan ?? this.plan,
    status: status ?? this.status,
    reason: reason,
    waitingToSend: waitingToSend,
    sentBefore: sentBefore ?? this.sentBefore,
    loaded: loaded,
    thisWeek: thisWeek,
    lastWeek: lastWeek,
    edit: edit,
    today: today,
    coreRate: coreRate,
  );
}

/// Next week's plan (MR-01 to MR-04): build offline, submit, follow the
/// manager's decision.
class PlanCubit extends Cubit<PlanState> {
  PlanCubit({
    required this._repo,
    required this._sync,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(
         PlanState(
           weekStart: nextWeekStart((clock ?? DateTime.now)()),
           today: dateOnly((clock ?? DateTime.now)()),
         ),
       ) {
    final week = isoDate(state.weekStart);
    _subs.addAll([
      _repo.watchAccounts().listen((a) {
        _accounts = a;
        _refresh();
      }),
      _repo.watchDraft(week).listen((d) {
        _draft = d;
        _draftLoaded = true;
        _refresh();
      }),
      _repo.watchServer(week).listen((s) {
        _server = s;
        _refresh();
      }),
      _repo.watchServer(isoDate(state.thisWeekStart)).listen((s) {
        _thisWeek = s;
        _refresh();
      }),
      _repo.watchServer(isoDate(state.lastWeekStart)).listen((s) {
        _lastWeek = s;
        _refresh();
      }),
      _repo.watchCoreRate().listen((r) {
        _coreRate = r;
        _refresh();
      }),
      _repo.watchSeenEdit(week).listen((at) {
        _seenEdit = at;
        _refresh();
      }),
      _sync.stream.listen((_) => _refresh()),
    ]);
  }

  final PlanRepository _repo;
  final SyncCubit _sync;
  final DateTime Function() _clock;
  final List<StreamSubscription<Object?>> _subs = [];

  Map<String, PlanAccount> _accounts = const {};
  WeekPlan? _draft;
  bool _draftLoaded = false;
  ServerPlan? _server;
  ServerPlan? _thisWeek;
  ServerPlan? _lastWeek;
  String? _seenEdit;
  CoreRateDay? _coreRate;

  void _refresh() {
    if (isClosed) return;
    final week = isoDate(state.weekStart);
    final pending = PlanRepository.pendingSubmit(_sync.state, week);
    final server = _server;
    final draft = _draft;
    final sentBefore = pending != null || server != null;
    final edit = server?.edit;
    PlanState make({
      WeekPlan? plan,
      PlanStatus status = PlanStatus.none,
      String? reason,
      bool waitingToSend = false,
      bool sentBefore = false,
    }) => PlanState(
      weekStart: state.weekStart,
      accounts: _accounts,
      plan: plan,
      status: status,
      reason: reason,
      waitingToSend: waitingToSend,
      sentBefore: sentBefore,
      loaded: _draftLoaded,
      thisWeek: _thisWeek,
      lastWeek: _lastWeek,
      edit: edit != null && edit.at != _seenEdit ? edit : null,
      today: dateOnly(_clock()),
      coreRate: _coreRate?.date == dateOnly(_clock()) ? _coreRate : null,
    );
    if (draft != null) {
      emit(
        make(
          plan: draft,
          status: PlanStatus.draft,
          reason: server?.status == PlanStatus.rejected ? server!.reason : null,
          sentBefore: sentBefore,
        ),
      );
    } else if (pending != null) {
      emit(
        make(
          plan: pending,
          status: PlanStatus.submitted,
          waitingToSend: true,
          sentBefore: true,
        ),
      );
    } else if (server != null) {
      emit(
        make(
          plan: server.plan,
          status: server.status,
          reason: server.reason,
          sentBefore: true,
        ),
      );
    } else {
      emit(make());
    }
  }

  Future<void> _save(WeekPlan plan) async {
    if (!state.editable) return;
    _draft = plan;
    _refresh();
    await _repo.saveDraft(plan);
  }

  Future<void> _change(WeekPlan Function(WeekPlan plan) f) =>
      _save(f(state.plan ?? WeekPlan.empty(state.weekStart)));

  /// An empty week to fill day by day.
  Future<void> startBlank() => _save(WeekPlan.empty(state.weekStart));

  /// A route option becomes the draft; the rep can still change it.
  Future<void> useOption(RouteOption option) =>
      _save(WeekPlan.fromJson(option.plan.toJson()) ?? option.plan);

  /// This week's plan, moved to next week, becomes the draft (copy week).
  /// Works offline: the copy is made on the phone.
  Future<void> copyThisWeek() async {
    final source = state.thisWeek?.plan;
    if (source == null) return;
    await _save(source.copyTo(state.weekStart));
  }

  /// The rep has read the manager's change; the notice goes away.
  Future<void> dismissEdit() async {
    final edit = state.edit;
    if (edit == null) return;
    _seenEdit = edit.at;
    _refresh();
    await _repo.markEditSeen(isoDate(state.weekStart), edit.at);
  }

  /// Opens the current plan for editing (a submitted plan can be changed
  /// until the manager decides; it must then be submitted again).
  Future<void> beginEdit() async {
    if (_draft == null && state.plan != null) await _save(state.plan!);
  }

  Future<void> setDayType(int day, DayType type) =>
      _change((p) => p.replaceDay(day, p.days[day].copyWith(type: type)));

  /// Adds [accountId] 50 minutes after the day's last visit, or at the start
  /// of the account's allowed hours.
  Future<void> addVisit(int day, String accountId) => _change((p) {
    final visits = p.days[day].visits;
    final account = state.accounts[accountId];
    final minutes = visits.isEmpty
        ? account?.windowStart ?? 10 * 60
        : (visits.last.minutes + 50).clamp(0, 23 * 60 + 59);
    return p.replaceDay(
      day,
      p.days[day].copyWith(
        visits: _sorted([
          ...visits,
          PlanVisit(accountId: accountId, minutes: minutes),
        ]),
      ),
    );
  });

  /// Removes a visit and returns it, for undo.
  Future<PlanVisit?> removeVisit(int day, int index) async {
    final visits = state.plan?.days[day].visits;
    if (visits == null || index >= visits.length) return null;
    final removed = visits[index];
    await _change(
      (p) => p.replaceDay(
        day,
        p.days[day].copyWith(visits: [...visits]..removeAt(index)),
      ),
    );
    return removed;
  }

  Future<void> restoreVisit(int day, PlanVisit visit) => _change(
    (p) => p.replaceDay(
      day,
      p.days[day].copyWith(visits: _sorted([...p.days[day].visits, visit])),
    ),
  );

  Future<void> setTime(int day, int index, int minutes) => _change((p) {
    final visits = [...p.days[day].visits];
    visits[index] = visits[index].copyWith(minutes: minutes);
    return p.replaceDay(day, p.days[day].copyWith(visits: _sorted(visits)));
  });

  Future<void> setReason(int day, int index, String reason) => _change((p) {
    final visits = [...p.days[day].visits];
    visits[index] = visits[index].copyWith(offHoursReason: reason);
    return p.replaceDay(day, p.days[day].copyWith(visits: visits));
  });

  /// Sends the plan to the manager. Refused while an off-hours visit has no
  /// reason or the week has no visits.
  Future<bool> submit() async {
    final plan = state.plan;
    if (plan == null ||
        plan.visits.isEmpty ||
        plan.missingReasons(state.accounts).isNotEmpty) {
      return false;
    }
    _draft = null;
    await _repo.submit(plan);
    _refresh();
    return true;
  }

  Future<List<RouteOption>> fetchOptions() =>
      _repo.fetchOptions(state.weekStart);

  Future<void> demoDecide({required bool approve, String? reason}) => _repo
      .demoDecide(isoDate(state.weekStart), approve: approve, reason: reason);

  Future<void> demoEdit() => _repo.demoEdit(isoDate(state.weekStart));

  static List<PlanVisit> _sorted(List<PlanVisit> v) =>
      v..sort((a, b) => a.minutes.compareTo(b.minutes));

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
