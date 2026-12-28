import 'package:material_ui/material_ui.dart';

import '../../../core/location/location_service.dart' show distanceMeters;

/// A doctor or linked pharmacy the rep may visit, as the BE sends it in the
/// pulled `account` records (proposed contract, docs/INTEGRATION.md).
@immutable
class PlanAccount {
  const PlanAccount({
    required this.id,
    required this.names,
    this.specialties = const {},
    this.accountClass = '',
    this.isPharmacy = false,
    this.windowStart,
    this.windowEnd,
    this.lat,
    this.lng,
    this.addresses = const {},
  });

  final String id;

  /// Display name per language code.
  final Map<String, String> names;
  final Map<String, String> specialties;

  /// Doctor class (A, B, C); empty for pharmacies.
  final String accountClass;
  final bool isPharmacy;

  /// Hours in which visits are allowed, in minutes after midnight.
  final int? windowStart;
  final int? windowEnd;

  /// Where the doctor or pharmacy is; null when the BE has no pin yet.
  final double? lat;
  final double? lng;
  final Map<String, String> addresses;

  String address(Locale locale) => _pick(addresses, locale);

  String name(Locale locale) => _pick(names, locale);
  String specialty(Locale locale) => _pick(specialties, locale);

  /// True when a visit at [minutes] falls outside the allowed hours.
  bool isOffHours(int minutes) {
    final start = windowStart, end = windowEnd;
    if (start == null || end == null) return false;
    return minutes < start || minutes > end;
  }

  String? get windowLabel => windowStart == null || windowEnd == null
      ? null
      : '${formatMinutes(windowStart!)}–${formatMinutes(windowEnd!)}';

  factory PlanAccount.fromJson(String id, Map<String, Object?> json) {
    final window = json['window'];
    int? start, end;
    if (window is Map<String, Object?>) {
      start = parseMinutes(window['from']);
      end = parseMinutes(window['to']);
    }
    return PlanAccount(
      id: id,
      names: _strings(json['name']),
      specialties: _strings(json['specialty']),
      accountClass: json['class'] is String ? json['class']! as String : '',
      isPharmacy: json['type'] == 'pharmacy',
      windowStart: start,
      windowEnd: end,
      lat: switch (json['lat']) {
        final num n => n.toDouble(),
        _ => null,
      },
      lng: switch (json['lng']) {
        final num n => n.toDouble(),
        _ => null,
      },
      addresses: _strings(json['address']),
    );
  }

  static String _pick(Map<String, String> m, Locale locale) =>
      m[locale.languageCode] ?? m['en'] ?? (m.isEmpty ? '' : m.values.first);

  static Map<String, String> _strings(Object? value) => {
    if (value is Map<String, Object?>)
      for (final e in value.entries)
        if (e.value is String) e.key: e.value! as String,
  };
}

/// What a working day is used for. Only field days hold visits.
enum DayType { field, training, leave, meeting }

/// What happened to a planned visit, as the BE reports it for the current
/// and past weeks (AXILR-179). Next week's visits are all planned.
enum VisitOutcome { planned, done, missed }

@immutable
class PlanVisit {
  const PlanVisit({
    required this.accountId,
    required this.minutes,
    this.offHoursReason,
    this.outcome = VisitOutcome.planned,
    this.missedReason,
    this.participants = const [],
  });

  final String accountId;

  /// Planned time, in minutes after midnight.
  final int minutes;

  /// Why the visit is outside the doctor's hours; required to submit.
  final String? offHoursReason;

  /// Done or missed; only in pulled plans of the current and past weeks.
  final VisitOutcome outcome;

  /// The rep's reason for a missed visit.
  final String? missedReason;

  /// Names of the managers who joined; only in plans pulled from the server.
  final List<String> participants;

  /// How many people go: 1 single, 2 double, 3 triple.
  int get visitType => 1 + participants.length;

  /// Keeps the account, time and reason; a copy is planned again, with
  /// nobody joined yet.
  PlanVisit copyWith({int? minutes, String? offHoursReason}) => PlanVisit(
    accountId: accountId,
    minutes: minutes ?? this.minutes,
    offHoursReason: offHoursReason ?? this.offHoursReason,
  );

  Map<String, Object?> toJson() => {
    'accountId': accountId,
    'time': formatMinutes(minutes),
    if (offHoursReason case final reason? when reason.trim().isNotEmpty)
      'offHoursReason': reason.trim(),
  };

  static PlanVisit? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['accountId'], time = parseMinutes(json['time']);
    if (id is! String || time == null) return null;
    final reason = json['offHoursReason'];
    final missed = json['missedReason'];
    return PlanVisit(
      accountId: id,
      minutes: time,
      offHoursReason: reason is String ? reason : null,
      outcome:
          VisitOutcome.values
              .where((o) => o.name == json['state'])
              .firstOrNull ??
          VisitOutcome.planned,
      missedReason: missed is String && missed.trim().isNotEmpty
          ? missed
          : null,
      participants: [
        if (json['participants'] case final List<Object?> people)
          for (final p in people)
            if (p is String && p.trim().isNotEmpty) p,
      ],
    );
  }
}

/// The rep's own Core Rate for one day, as the server last sent it.
@immutable
class CoreRateDay {
  const CoreRateDay({
    required this.date,
    required this.actual,
    required this.target,
  });

  final DateTime date;

  /// Completed doctor visits.
  final int actual;
  final int target;

  /// Null when the target is zero.
  int? get achievement => target > 0 ? (actual * 100 / target).round() : null;

  static CoreRateDay? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final date = DateTime.tryParse(json['date'] as String? ?? '');
    final actual = json['actual'], target = json['target'];
    if (date == null || actual is! int || target is! int) return null;
    return CoreRateDay(date: dateOnly(date), actual: actual, target: target);
  }
}

@immutable
class PlanDay {
  const PlanDay({
    required this.date,
    this.type = DayType.field,
    this.visits = const [],
  });

  final DateTime date;
  final DayType type;

  /// Visits in time order; empty unless [type] is field.
  final List<PlanVisit> visits;

  PlanDay copyWith({DayType? type, List<PlanVisit>? visits}) => PlanDay(
    date: date,
    type: type ?? this.type,
    visits: visits ?? this.visits,
  );

  /// Visits that count: none on training, leave or meeting days.
  List<PlanVisit> get countedVisits =>
      type == DayType.field ? visits : const [];

  /// Straight-line kilometres from stop to stop, in visit order; stops
  /// without a location are skipped. The BE has the road distance.
  double km(Map<String, PlanAccount> accounts) {
    var metres = 0.0;
    PlanAccount? prev;
    for (final v in countedVisits) {
      final a = accounts[v.accountId];
      if (a?.lat == null || a?.lng == null) continue;
      if (prev != null) {
        metres += distanceMeters(prev.lat!, prev.lng!, a!.lat!, a.lng!);
      }
      prev = a;
    }
    return metres / 1000;
  }

  Map<String, Object?> toJson() => {
    'date': isoDate(date),
    'type': type.name,
    'visits': [for (final v in countedVisits) v.toJson()],
  };

  static PlanDay? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final date = DateTime.tryParse(json['date'] as String? ?? '');
    if (date == null) return null;
    final type =
        DayType.values.where((t) => t.name == json['type']).firstOrNull ??
        DayType.field;
    final raw = json['visits'];
    final visits = [
      if (raw is List<Object?>)
        for (final v in raw) ?PlanVisit.fromJson(v),
    ]..sort((a, b) => a.minutes.compareTo(b.minutes));
    return PlanDay(date: dateOnly(date), type: type, visits: visits);
  }
}

/// A rep's plan for one working week (Sunday to Thursday).
@immutable
class WeekPlan {
  const WeekPlan({required this.weekStart, required this.days});

  /// An empty field week starting on [weekStart].
  factory WeekPlan.empty(DateTime weekStart) => WeekPlan(
    weekStart: dateOnly(weekStart),
    days: [
      for (var i = 0; i < workDays; i++)
        PlanDay(date: dateOnly(weekStart).add(Duration(days: i))),
    ],
  );

  static const workDays = 5;

  final DateTime weekStart;
  final List<PlanDay> days;

  String get id => isoDate(weekStart);

  List<PlanVisit> get visits => [for (final d in days) ...d.countedVisits];

  /// Straight-line kilometres of the whole week.
  double km(Map<String, PlanAccount> accounts) =>
      days.fold(0, (sum, d) => sum + d.km(accounts));

  /// The same week moved to start on [newStart] (copy week): day types,
  /// visits, times and reasons carry over day by day.
  WeekPlan copyTo(DateTime newStart) {
    final start = dateOnly(newStart);
    return WeekPlan(
      weekStart: start,
      days: [
        for (var i = 0; i < days.length; i++)
          PlanDay(
            date: start.add(Duration(days: i)),
            type: days[i].type,
            visits: [for (final v in days[i].visits) v.copyWith()],
          ),
      ],
    );
  }

  WeekPlan replaceDay(int index, PlanDay day) => WeekPlan(
    weekStart: weekStart,
    days: [for (var i = 0; i < days.length; i++) i == index ? day : days[i]],
  );

  /// Visits outside their account's allowed hours.
  List<PlanVisit> offHours(Map<String, PlanAccount> accounts) => [
    for (final v in visits)
      if (accounts[v.accountId]?.isOffHours(v.minutes) ?? false) v,
  ];

  /// Off-hours visits still without a reason; they block submitting.
  List<PlanVisit> missingReasons(Map<String, PlanAccount> accounts) => [
    for (final v in offHours(accounts))
      if ((v.offHoursReason ?? '').trim().isEmpty) v,
  ];

  Map<String, Object?> toJson() => {
    'weekStart': id,
    'days': [for (final d in days) d.toJson()],
  };

  static WeekPlan? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final start = DateTime.tryParse(json['weekStart'] as String? ?? '');
    final raw = json['days'];
    if (start == null || raw is! List<Object?>) return null;
    final empty = WeekPlan.empty(start);
    final parsed = [for (final d in raw) ?PlanDay.fromJson(d)];
    final byDate = {for (final day in parsed) isoDate(day.date): day};
    return WeekPlan(
      weekStart: empty.weekStart,
      days: [for (final d in empty.days) byDate[isoDate(d.date)] ?? d],
    );
  }
}

/// Where the plan stands with the manager.
enum PlanStatus { none, draft, submitted, approved, rejected }

/// A route the BE proposes for the week (MR-03).
@immutable
class RouteOption {
  const RouteOption({
    required this.id,
    required this.plan,
    required this.km,
    required this.hours,
    required this.notes,
  });

  final String id;
  final WeekPlan plan;
  final num km;
  final num hours;
  final Map<String, String> notes;

  String note(Locale locale) => notes[locale.languageCode] ?? notes['en'] ?? '';

  static RouteOption? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final plan = WeekPlan.fromJson(json['plan']);
    final id = json['id'];
    if (plan == null || id is! String) return null;
    return RouteOption(
      id: id,
      plan: plan,
      km: json['km'] is num ? json['km']! as num : 0,
      hours: json['hours'] is num ? json['hours']! as num : 0,
      notes: PlanAccount._strings(json['note']),
    );
  }
}

/// What the manager did to one visit when editing the plan.
enum PlanChangeKind { added, removed, moved }

@immutable
class PlanChange {
  const PlanChange({
    required this.date,
    required this.accountId,
    required this.kind,
    this.from,
    this.to,
  });

  final DateTime date;
  final String accountId;
  final PlanChangeKind kind;

  /// Old and new time, in minutes after midnight (from: removed and moved;
  /// to: added and moved).
  final int? from;
  final int? to;

  static PlanChange? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final date = DateTime.tryParse(json['date'] as String? ?? '');
    final id = json['accountId'];
    final kind = PlanChangeKind.values
        .where((k) => k.name == json['change'])
        .firstOrNull;
    if (date == null || id is! String || kind == null) return null;
    return PlanChange(
      date: dateOnly(date),
      accountId: id,
      kind: kind,
      from: parseMinutes(json['from']),
      to: parseMinutes(json['to']),
    );
  }
}

/// The manager changed the rep's plan (G6); the BE lists what changed.
@immutable
class ManagerEdit {
  const ManagerEdit({required this.at, this.note, this.changes = const []});

  /// When the manager saved the change; identifies the edit.
  final String at;
  final String? note;
  final List<PlanChange> changes;

  static ManagerEdit? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final at = json['at'];
    if (at is! String || at.isEmpty) return null;
    final note = json['note'];
    final raw = json['changes'];
    return ManagerEdit(
      at: at,
      note: note is String && note.trim().isNotEmpty ? note.trim() : null,
      changes: [
        if (raw is List<Object?>)
          for (final c in raw) ?PlanChange.fromJson(c),
      ],
    );
  }
}

/// The week number shown as "Week 50": the ISO week of the Monday in a
/// Sunday-to-Thursday working week.
int weekNumber(DateTime weekStart) {
  final monday = dateOnly(weekStart).add(const Duration(days: 1));
  final thursday = monday.add(Duration(days: 4 - monday.weekday));
  final firstThursday = DateTime.utc(thursday.year, 1, 1);
  final dayOfYear = thursday.difference(firstThursday).inDays;
  return dayOfYear ~/ 7 + 1;
}

/// The Sunday that starts the working week containing [now].
DateTime weekStartOf(DateTime now) {
  final today = dateOnly(now);
  return today.subtract(Duration(days: today.weekday % 7));
}

/// The Sunday that starts the working week after the one containing [now].
DateTime nextWeekStart(DateTime now) {
  final today = dateOnly(now);
  // DateTime.weekday: Monday 1 … Sunday 7.
  final daysToSunday = 7 - (today.weekday % 7);
  return today.add(Duration(days: daysToSunday));
}

DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// `HH:mm` to minutes after midnight; null when malformed.
int? parseMinutes(Object? value) {
  if (value is! String) return null;
  final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(value);
  if (m == null) return null;
  final h = int.parse(m[1]!), min = int.parse(m[2]!);
  if (h > 23 || min > 59) return null;
  return h * 60 + min;
}

String formatMinutes(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';
