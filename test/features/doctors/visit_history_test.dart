import 'dart:convert';

import 'package:axil_rep_mobile/features/doctors/data/doctor_repository.dart';
import 'package:axil_rep_mobile/features/visits/data/visit_repository.dart';
import 'package:axil_rep_mobile/features/visits/visit_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mock_world.dart';
import '../../helpers/pump_app.dart';

/// AXILR-170: visit history (MR-14) and a visit to a linked pharmacy
/// (MR-13) against the in-app mock BE.
void main() {
  late MockWorld world;

  setUp(() => world = MockWorld());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Finder listScrollable() => find
      .descendant(
        of: find.byType(ListView).last,
        matching: find.byType(Scrollable),
      )
      .first;

  Future<void> revealFinder(WidgetTester tester, Finder target) async {
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        target,
        200,
        scrollable: listScrollable(),
      );
    }
    await tester.ensureVisible(target);
    await tester.pump();
  }

  Future<void> reveal(WidgetTester tester, String key) =>
      revealFinder(tester, find.byKey(Key(key)));

  Future<void> toTop(WidgetTester tester) async {
    await tester.drag(find.byType(ListView).last, const Offset(0, 3000));
    await settle(tester);
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await reveal(tester, key);
    for (final m in tester.stateList<ScaffoldMessengerState>(
      find.byType(ScaffoldMessenger),
    )) {
      m.removeCurrentSnackBar();
    }
    await tester.pump();
    await tester.tap(find.byKey(Key(key)));
    await settle(tester);
  }

  Future<void> open(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    await world.signIn();
    await pumpFieldApp(
      tester,
      world.auth,
      sync: world.sync,
      visits: VisitServices(
        repository: world.visits,
        location: FakeLocationService(),
        recorder: FakeVoiceRecorder.new,
        doctors: DoctorRepository(db: world.db, sync: world.sync),
      ),
      locale: locale,
    );
    await settle(tester);
  }

  List<(String, Map<String, Object?>)> queued() => [
    for (final op in world.sync.state.operations)
      (op.kind, jsonDecode(op.payload) as Map<String, Object?>),
  ];

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(world.db.close);
  }

  String count(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('history.count'))).data!;

  testWidgets('history: by day, period filter, search, opens a visit', (
    tester,
  ) async {
    await open(tester);
    await tapKey(tester, 'shell.tab.more');
    await tapKey(tester, 'more.visitHistory');
    expect(find.text('Visit history'), findsOne);
    expect(count(tester), '5 visits');
    expect(find.byKey(const Key('history.visit.hist-3')), findsOne);
    expect(find.text('Synced'), findsWidgets);

    await tapKey(tester, 'history.period.HistoryPeriod.week');
    expect(count(tester), '1 visit', reason: 'only hist-3, 6 days ago');
    await tapKey(tester, 'history.period.HistoryPeriod.month');
    expect(count(tester), '5 visits');
    await tapKey(tester, 'history.period.all');
    await toTop(tester);

    await tester.enterText(find.byKey(const Key('history.search')), 'hany');
    await settle(tester);
    expect(count(tester), '2 visits');
    await tester.enterText(find.byKey(const Key('history.search')), 'zzz');
    await settle(tester);
    expect(find.byKey(const Key('history.empty')), findsOne);
    await tester.enterText(find.byKey(const Key('history.search')), 'hany');
    await settle(tester);

    await tapKey(tester, 'history.visit.hist-1');
    expect(find.text('Dr. Hany Fawzy'), findsWidgets);
    expect(find.byKey(const Key('history.list')), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a linked pharmacy visit counts the shelf offline, then '
      'syncs', (tester) async {
    await open(tester);
    world.offline = true;
    await tapKey(tester, 'shell.tab.doctors');
    await tapKey(tester, 'doctors.item.doc-hany');
    await tapKey(tester, 'doctor.pharmacy.ph-hayah');

    expect(find.text('Al-Hayah Pharmacy'), findsWidgets);
    expect(
      tester.widget<Text>(find.byKey(const Key('visit.subtitle'))).data,
      'Linked to Dr. Hany Fawzy, Dr. Salma Nabil',
    );
    await tapKey(tester, 'visit.checkIn');
    expect(find.textContaining('from the pharmacy'), findsOne);
    expect(find.text('Products available'), findsOne);
    await revealFinder(tester, find.text('Pharmacist feedback'));
    expect(find.text('Samples given'), findsNothing);
    expect(find.text("Doctor's feedback"), findsNothing);
    await toTop(tester);
    expect(find.text('Not counted'), findsWidgets);

    await tapKey(tester, 'visit.avail.more.cardiora');
    await tapKey(tester, 'visit.avail.more.cardiora');
    expect(
      tester
          .widget<Text>(find.byKey(const Key('visit.avail.cardiora.status')))
          .data,
      'On the shelf',
    );
    await tapKey(tester, 'visit.avail.qty.lipovan');
    await tester.enterText(find.byKey(const Key('visit.avail.qtyField')), '0');
    await tester.tap(find.byKey(const Key('visit.avail.qtyOk')));
    await settle(tester);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('visit.avail.lipovan.status')))
          .data,
      'Not on the shelf',
    );

    await tapKey(tester, 'visit.finish');
    final report = queued()
        .firstWhere((o) => o.$1 == VisitRepository.reportKind)
        .$2;
    expect(report['accountId'], 'ph-hayah');
    expect(report['availability'], [
      {'productId': 'cardiora', 'qty': 2},
      {'productId': 'lipovan', 'qty': 0},
    ]);
    await tapKey(tester, 'summary.done');

    world.offline = false;
    world.sync.syncNow().ignore();
    await settle(tester);
    expect(queued(), isEmpty);
    await closeApp(tester);
  });

  testWidgets('history in Arabic is right-to-left', (tester) async {
    await open(tester, locale: const Locale('ar'));
    await tapKey(tester, 'shell.tab.more');
    await tapKey(tester, 'more.visitHistory');
    expect(find.text('سجل الزيارات'), findsOne);
    expect(directionOf(tester, find.text('سجل الزيارات')), TextDirection.rtl);
    expect(count(tester), '5 زيارات');
    await closeApp(tester);
  });
}
