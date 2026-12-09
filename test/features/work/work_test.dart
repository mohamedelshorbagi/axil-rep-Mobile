import 'dart:convert';

import 'package:axil_rep_mobile/core/camera/photo_capture.dart';
import 'package:axil_rep_mobile/features/deliveries/sales_services.dart';
import 'package:axil_rep_mobile/features/visits/visit_services.dart';
import 'package:axil_rep_mobile/features/work/bloc/new_expense_cubit.dart';
import 'package:axil_rep_mobile/features/work/data/work_models.dart';
import 'package:axil_rep_mobile/features/work/data/work_repository.dart';
import 'package:axil_rep_mobile/features/work/work_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mock_world.dart';
import '../../helpers/pump_app.dart';

/// AXILR-115: My targets (F-05), Expenses (F-06) and New expense with the
/// receipt photo (F-07), offline then sent, against the in-app mock BE.
void main() {
  group('models', () {
    test('a target needs a name, a goal and a month', () {
      final t = Target.fromJson('t', {
        'role': 'medical_rep',
        'name': {'en': 'Visits', 'ar': 'الزيارات'},
        'actual': 178,
        'goal': 186,
        'period': '2026-12',
      })!;
      expect(t.percent, 96);
      expect(t.unit, TargetUnit.count);
      expect(t.closes, DateTime(2026, 12, 31));
      expect(t.name(const Locale('ar')), 'الزيارات');
      expect(
        Target.fromJson('x', {
          'name': {'en': 'A'},
          'goal': 0,
        }),
        isNull,
      );
      expect(
        Target.fromJson('x', {
          'name': {'en': 'A'},
          'goal': 5,
          'period': '2026-13',
        }),
        isNull,
      );
      final over = Target.fromJson('x', {
        'name': {'en': 'A'},
        'goal': 10,
        'actual': 12,
        'unit': 'egp',
        'period': '2026-02',
      })!;
      expect(over.percent, 120);
      expect(over.unit, TargetUnit.egp);
      expect(over.closes, DateTime(2026, 2, 28));
    });

    test('expenses on the phone join the office ones once, newest first', () {
      Expense e(String id, String date, [ExpenseStatus? s]) => Expense.fromJson(
        {'id': id, 'type': 'fuel', 'amount': 10, 'date': date},
        status: s,
      )!;
      final all = Expense.merge(
        [e('a', '2026-12-01'), e('b', '2026-12-05')],
        [
          e('b', '2026-12-05', ExpenseStatus.sending),
          e('c', '2026-12-03', ExpenseStatus.sending),
        ],
      );
      expect([for (final x in all) x.id], ['b', 'c', 'a']);
      expect(all.first.status, ExpenseStatus.pending);
      expect(all[1].status, ExpenseStatus.sending);
      expect(
        Expense.fromJson({
          'id': 'x',
          'type': 'yacht',
          'amount': 1,
          'date': '2026-12-01',
        }),
        isNull,
      );
      expect(
        Expense.fromJson({
          'id': 'x',
          'type': 'fuel',
          'amount': 0,
          'date': '2026-12-01',
        }),
        isNull,
      );
    });

    test('the amount takes up to two decimals, above 0 and up to 100,000', () {
      NewExpenseState s(String a) =>
          NewExpenseState(date: DateTime(2026, 12, 9), amount: a);
      expect(s('420').value, 420);
      expect(s('12,5').value, 12.5);
      expect(s('99.99').value, 99.99);
      expect(s('0').value, isNull);
      expect(s('1.234').value, isNull);
      expect(s('100001').value, isNull);
      expect(s('-5').value, isNull);
      expect(s('abc').value, isNull);
    });
  });

  group('app', () {
    late MockWorld world;
    late FakePhotoCapture camera;

    setUp(() {
      world = MockWorld();
      camera = FakePhotoCapture();
    });

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tapKey(WidgetTester tester, String key) async {
      final target = find.byKey(Key(key));
      await tester.ensureVisible(target);
      for (final m in tester.stateList<ScaffoldMessengerState>(
        find.byType(ScaffoldMessenger),
      )) {
        m.removeCurrentSnackBar();
      }
      await tester.pump();
      await tester.tap(target);
      await settle(tester);
    }

    WorkServices work() => WorkServices(
      repository: WorkRepository(db: world.db, sync: world.sync),
      camera: camera,
    );

    Future<void> open(
      WidgetTester tester, {
      String role = 'medical',
      Locale locale = const Locale('en'),
    }) async {
      await world.signIn(role);
      await pumpFieldApp(
        tester,
        world.auth,
        sync: world.sync,
        visits: VisitServices(
          repository: world.visits,
          location: FakeLocationService(),
          recorder: FakeVoiceRecorder.new,
        ),
        sales: SalesServices(
          repository: world.sales,
          location: FakeLocationService(),
          camera: camera,
        ),
        work: work(),
        locale: locale,
      );
      await settle(tester);
    }

    List<(String, Map<String, Object?>)> queued() => [
      for (final op in world.sync.state.operations)
        (op.kind, jsonDecode(op.payload) as Map<String, Object?>),
    ];

    String text(WidgetTester tester, String key) =>
        tester.widget<Text>(find.byKey(Key(key))).data!;

    Future<void> closeApp(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(world.db.close);
    }

    testWidgets("My targets shows the medical rep's month against actual", (
      tester,
    ) async {
      await open(tester);
      await tapKey(tester, 'shell.tab.more');
      await tapKey(tester, 'more.targets');
      expect(find.text('My targets'), findsOne);
      expect(find.textContaining('set by your manager'), findsOne);
      expect(text(tester, 'targets.item.t-visits.figures'), '178 / 186');
      expect(text(tester, 'targets.item.t-visits.percent'), '96% achieved');
      expect(
        text(tester, 'targets.item.t-phsales.figures'),
        '412,000 / 450,000 EGP',
      );
      expect(find.byKey(const Key('targets.item.t-netsales')), findsNothing);
      expect(
        find.textContaining('count each pharmacy once'),
        findsOne,
        reason: 'a pharmacy linked to several doctors counts once',
      );
      await closeApp(tester);
    });

    testWidgets("the sales rep's Today shows the sales target", (tester) async {
      await open(tester, role: 'sales');
      expect(text(tester, 'targets.summary.figures'), '186,000 / 240,000 EGP');
      await tapKey(tester, 'targets.summary');
      expect(find.text('My targets'), findsOne);
      expect(find.text('78% achieved'), findsWidgets);
      expect(find.byKey(const Key('targets.item.t-visits')), findsNothing);
      await closeApp(tester);
    });

    testWidgets('an expense with its receipt is saved offline, then sent '
        'and waits for approval', (tester) async {
      await open(tester);
      world.offline = true;
      await tapKey(tester, 'shell.tab.more');
      await tapKey(tester, 'more.expenses');
      expect(find.text('Paid back outside the app'), findsOne);
      expect(text(tester, 'expenses.item.e2.status'), 'Approved');
      expect(text(tester, 'expenses.item.e3.status'), 'Sent back');
      expect(
        find.textContaining('Receipt is not readable'),
        findsOne,
        reason: 'the reason shows with a sent back expense',
      );
      expect(text(tester, 'expenses.item.e1.status'), 'Waiting for approval');

      await tapKey(tester, 'expenses.new');
      await tapKey(tester, 'expense.send');
      expect(find.text('Pick the type.'), findsOne);
      expect(find.text('Enter an amount from 0.01 to 100,000.'), findsOne);
      expect(find.text('Add a photo of the receipt.'), findsOne);
      expect(queued(), isEmpty);

      await tapKey(tester, 'expense.type');
      await tester.tap(
        find.byKey(const Key('expense.type.fuel')).last,
        warnIfMissed: false,
      );
      await settle(tester);
      await tester.enterText(find.byKey(const Key('expense.amount')), '250.5');
      await tester.enterText(
        find.byKey(const Key('expense.note')),
        'Fuel for evening clinics',
      );
      camera.next = const PhotoDenied();
      await tapKey(tester, 'expense.receipt');
      expect(find.byKey(const Key('expense.cameraDenied')), findsOne);
      camera.next = const PhotoTaken(Photo(bytes: [1, 2, 3]));
      await tapKey(tester, 'expense.receipt');
      expect(find.byKey(const Key('expense.cameraDenied')), findsNothing);
      await tapKey(tester, 'expense.send');

      final (kind, payload) = queued().single;
      expect(kind, WorkRepository.expenseKind);
      expect(payload['type'], 'fuel');
      expect(payload['amount'], 250.5);
      expect(payload['note'], 'Fuel for evening clinics');
      expect(payload['receipt'], base64Encode([1, 2, 3]));
      expect(payload['date'], isNotNull);
      final id = payload['id']! as String;
      expect(find.text('Fuel · EGP 250.5'), findsOne);
      expect(text(tester, 'expenses.item.$id.status'), 'Waiting to send');

      world.offline = false;
      world.sync.syncNow().ignore();
      await settle(tester);
      expect(queued(), isEmpty);
      expect(text(tester, 'expenses.item.$id.status'), 'Waiting for approval');
      await closeApp(tester);
    });

    testWidgets('Expenses in Arabic is right-to-left', (tester) async {
      await open(tester, locale: const Locale('ar'));
      await tapKey(tester, 'shell.tab.more');
      await tapKey(tester, 'more.expenses');
      expect(find.text('المصروفات'), findsOne);
      expect(directionOf(tester, find.text('المصروفات')), TextDirection.rtl);
      expect(text(tester, 'expenses.item.e2.status'), 'معتمد');
      tester.state<NavigatorState>(find.byType(Navigator).last).pop();
      await settle(tester);
      await tapKey(tester, 'more.targets');
      expect(find.text('مستهدفاتي'), findsOne);
      expect(text(tester, 'targets.item.t-visits.percent'), '96% محقق');
      await closeApp(tester);
    });
  });
}
