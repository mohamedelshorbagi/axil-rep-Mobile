import 'package:axil_rep_mobile/core/networking/mock/mock_backend.dart';
import 'package:axil_rep_mobile/features/plan/data/plan_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final accounts = {
    for (final e in MockBackend.demoAccounts.entries)
      e.key: PlanAccount.fromJson(e.key, e.value),
  };

  test('the next working week starts on the coming Sunday', () {
    // Thu 3 Dec 2026 → Sun 6 Dec; a Sunday itself → the Sunday after.
    expect(nextWeekStart(DateTime(2026, 12, 3)), DateTime.utc(2026, 12, 6));
    expect(nextWeekStart(DateTime(2026, 12, 6)), DateTime.utc(2026, 12, 13));
    expect(nextWeekStart(DateTime(2026, 12, 5)), DateTime.utc(2026, 12, 6));
  });

  test('the current working week starts on the last Sunday', () {
    expect(weekStartOf(DateTime(2026, 12, 3)), DateTime.utc(2026, 11, 29));
    expect(weekStartOf(DateTime(2026, 12, 6)), DateTime.utc(2026, 12, 6));
  });

  test('copy week keeps day types, visits and reasons on the new dates', () {
    final source = WeekPlan.empty(DateTime.utc(2026, 11, 29))
        .replaceDay(
          0,
          PlanDay(
            date: DateTime.utc(2026, 11, 29),
            visits: const [
              PlanVisit(
                accountId: 'doc-tamer',
                minutes: 17 * 60,
                offHoursReason: 'Before the clinic opens',
              ),
            ],
          ),
        )
        .replaceDay(
          2,
          PlanDay(date: DateTime.utc(2026, 12, 1), type: DayType.training),
        );
    final copy = source.copyTo(DateTime.utc(2026, 12, 6));
    expect(copy.id, '2026-12-06');
    expect(copy.days.map((d) => d.date.day), [6, 7, 8, 9, 10]);
    expect(
      copy.days[0].visits.single.offHoursReason,
      'Before the clinic opens',
    );
    expect(copy.days[2].type, DayType.training);
  });

  test('a manager edit is read defensively', () {
    final edit = ManagerEdit.fromJson({
      'at': '2026-12-04T08:00:00Z',
      'note': '  ',
      'changes': [
        {
          'date': '2026-12-06',
          'accountId': 'doc-hany',
          'change': 'moved',
          'from': '11:00',
          'to': '12:00',
        },
        {'date': '2026-12-07', 'accountId': 'doc-omar', 'change': 'renamed'},
        'junk',
      ],
    })!;
    expect(edit.note, isNull);
    expect(edit.changes.single.kind, PlanChangeKind.moved);
    expect(edit.changes.single.from, 11 * 60);
    expect(edit.changes.single.to, 12 * 60);
    expect(ManagerEdit.fromJson({'note': 'no date'}), isNull);
  });

  test('an empty week has five field days, Sunday to Thursday', () {
    final week = WeekPlan.empty(DateTime.utc(2026, 12, 6));
    expect(week.days.map((d) => d.date.day), [6, 7, 8, 9, 10]);
    expect(week.days.every((d) => d.type == DayType.field), isTrue);
    expect(week.id, '2026-12-06');
  });

  test('visits outside the allowed hours are flagged and need a reason', () {
    final hany = accounts['doc-hany']!; // 11:00–13:00
    expect(hany.windowLabel, '11:00–13:00');
    expect(hany.isOffHours(11 * 60), isFalse);
    expect(hany.isOffHours(13 * 60), isFalse);
    expect(hany.isOffHours(18 * 60), isTrue);

    final week = WeekPlan.empty(DateTime.utc(2026, 12, 6));
    final plan = week.replaceDay(
      0,
      week.days[0].copyWith(
        visits: [
          const PlanVisit(accountId: 'doc-hany', minutes: 11 * 60 + 30),
          const PlanVisit(accountId: 'doc-hany', minutes: 18 * 60),
        ],
      ),
    );
    expect(plan.offHours(accounts), hasLength(1));
    expect(plan.missingReasons(accounts), hasLength(1));

    final explained = plan.replaceDay(
      0,
      plan.days[0].copyWith(
        visits: [
          plan.days[0].visits[0],
          plan.days[0].visits[1].copyWith(offHoursReason: 'Asked for it'),
        ],
      ),
    );
    expect(explained.missingReasons(accounts), isEmpty);
  });

  test('visits on training, leave or meeting days do not count', () {
    final week = WeekPlan.empty(DateTime.utc(2026, 12, 6));
    final plan = week.replaceDay(
      1,
      week.days[1].copyWith(
        type: DayType.training,
        visits: [const PlanVisit(accountId: 'doc-omar', minutes: 600)],
      ),
    );
    expect(plan.visits, isEmpty);
    expect(plan.toJson()['days'], hasLength(5));
  });

  test('a plan survives a JSON round trip', () {
    final week = WeekPlan.empty(DateTime.utc(2026, 12, 6));
    final plan = week.replaceDay(
      4,
      week.days[4].copyWith(
        visits: [
          const PlanVisit(
            accountId: 'doc-tamer',
            minutes: 21 * 60 + 30,
            offHoursReason: 'Late list',
          ),
        ],
      ),
    );
    final back = WeekPlan.fromJson(plan.toJson())!;
    expect(back.id, plan.id);
    expect(back.days[4].visits.single.minutes, 21 * 60 + 30);
    expect(back.days[4].visits.single.offHoursReason, 'Late list');
  });

  test('times are parsed strictly', () {
    expect(parseMinutes('09:05'), 545);
    expect(parseMinutes('24:00'), isNull);
    expect(parseMinutes('9h'), isNull);
    expect(formatMinutes(545), '09:05');
  });

  test('accounts read Arabic names and fall back to English', () {
    final salma = accounts['doc-salma']!;
    expect(salma.name(const Locale('ar')), 'د. سلمى نبيل');
    expect(salma.name(const Locale('fr')), 'Dr. Salma Nabil');
    expect(accounts['ph-hayah']!.isPharmacy, isTrue);
  });

  test('a joined visit has names and a type, and a copy starts alone', () {
    final visit = PlanVisit.fromJson(<String, Object?>{
      'accountId': 'd1',
      'time': '10:00',
      'participants': <Object?>['District Manager', 'Area Manager'],
    })!;
    expect(visit.visitType, 3);
    expect(visit.copyWith().visitType, 1);
  });

  test('a zero target has no achievement', () {
    final day = CoreRateDay.fromJson(<String, Object?>{
      'date': '2026-12-06',
      'actual': 2,
      'target': 0,
    })!;
    expect(day.achievement, isNull);
  });
}
