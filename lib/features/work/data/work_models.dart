import 'dart:ui' show Locale;

/// How a target is counted.
enum TargetUnit { count, egp }

/// One target the manager set for the rep for a month (F-05), with the
/// actual figure so far. Pulled as a `target` record.
class Target {
  const Target({
    required this.id,
    required this.role,
    required this.names,
    required this.actual,
    required this.goal,
    required this.period,
    this.unit = TargetUnit.count,
    this.order = 0,
  });

  final String id;

  /// `medical_rep` or `sales_rep`: whose target it is.
  final String role;

  /// Name by language code (`en`, `ar`).
  final Map<String, String> names;
  final num actual;
  final num goal;

  /// `YYYY-MM`.
  final String period;
  final TargetUnit unit;

  /// Position in the list; lower first.
  final int order;

  String name(Locale locale) =>
      names[locale.languageCode] ??
      names['en'] ??
      names.values.firstOrNull ??
      id;

  /// Share of the goal reached, 0 when there is no goal.
  double get progress => goal <= 0 ? 0 : actual / goal;

  /// Whole percent achieved (can pass 100).
  int get percent => (progress * 100).round();

  /// The last day of [period].
  DateTime get closes {
    final parts = period.split('-');
    return DateTime(int.parse(parts[0]), int.parse(parts[1]) + 1, 0);
  }

  /// Null when the record is not usable: no name, no goal or a bad period.
  static Target? fromJson(String id, Map<String, Object?> json) {
    final names = <String, String>{
      if (json['name'] case final Map<String, Object?> m)
        for (final e in m.entries)
          if (e.value case final String s when s.trim().isNotEmpty) e.key: s,
    };
    final goal = json['goal'];
    final period = json['period'];
    if (names.isEmpty ||
        goal is! num ||
        goal <= 0 ||
        period is! String ||
        !RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(period)) {
      return null;
    }
    final actual = json['actual'];
    return Target(
      id: id,
      role: json['role'] as String? ?? '',
      names: names,
      actual: actual is num && actual > 0 ? actual : 0,
      goal: goal,
      period: period,
      unit: json['unit'] == 'egp' ? TargetUnit.egp : TargetUnit.count,
      order: (json['order'] as num?)?.toInt() ?? 0,
    );
  }
}

/// What an expense was for (F-07).
enum ExpenseType { fuel, transport, parking, hospitality, conference, other }

/// Where an expense stands.
enum ExpenseStatus {
  /// Still in the sync queue on the phone.
  sending,

  /// With the manager.
  pending,
  approved,
  rejected,
}

/// An expense the rep asked to be paid back (F-06). The money is paid
/// outside the app.
class Expense {
  const Expense({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    this.note = '',
    this.status = ExpenseStatus.pending,
    this.reason,
  });

  final String id;
  final ExpenseType type;

  /// EGP, up to two decimals.
  final num amount;

  /// `YYYY-MM-DD`.
  final String date;
  final String note;
  final ExpenseStatus status;

  /// Why the manager sent it back.
  final String? reason;

  static Expense? fromJson(Map<String, Object?> json, {ExpenseStatus? status}) {
    final id = json['id'];
    final type = ExpenseType.values.asNameMap()[json['type']];
    final amount = json['amount'];
    final date = json['date'];
    if (id is! String ||
        type == null ||
        amount is! num ||
        amount <= 0 ||
        date is! String ||
        DateTime.tryParse(date) == null) {
      return null;
    }
    final reason = json['reason'];
    return Expense(
      id: id,
      type: type,
      amount: amount,
      date: date,
      note: json['note'] as String? ?? '',
      status:
          status ??
          ExpenseStatus.values.asNameMap()[json['status']] ??
          ExpenseStatus.pending,
      reason: reason is String && reason.trim().isNotEmpty ? reason : null,
    );
  }

  /// Office ones and the ones still queued, newest date first; a queued
  /// one the office already has is shown once, as the office has it.
  static List<Expense> merge(List<Expense> pulled, List<Expense> queued) {
    final ids = {for (final e in pulled) e.id};
    return [
      for (final e in queued)
        if (!ids.contains(e.id)) e,
      ...pulled,
    ]..sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
  }
}
