import 'dart:convert';

import 'package:axil_rep_mobile/features/doctors/data/doctor_repository.dart';
import 'package:axil_rep_mobile/features/plan/data/plan_models.dart';
import 'package:axil_rep_mobile/features/visits/visit_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mock_world.dart';
import '../../helpers/pump_app.dart';

/// AXILR-171 against the in-app mock BE: past visit details (MR-17) and
/// the doctor request screen (MR-10), offline, then sent.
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

  Future<void> openDoctors(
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
    await tester.tap(find.byKey(const Key('shell.tab.doctors')));
    await settle(tester);
  }

  Future<void> reveal(WidgetTester tester, String key) async {
    final target = find.byKey(Key(key));
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        target,
        200,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .last,
      );
    }
    await tester.ensureVisible(target);
    await tester.pump();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await reveal(tester, key);
    await tester.tap(find.byKey(Key(key)));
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

  Future<void> sendNow(WidgetTester tester) async {
    world.offline = false;
    world.sync.syncNow().ignore();
    await settle(tester);
  }

  testWidgets('a past visit opens its details: presented, samples, '
      'feedback', (tester) async {
    await openDoctors(tester);
    await tapKey(tester, 'doctors.item.doc-hany');
    await tapKey(tester, 'doctor.visit.hist-1');

    expect(
      find.text('Checked in 11:04 · 38 m · 14 min in the clinic'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('pastVisit.product.cardiora')), findsOneWidget);
    expect(find.byKey(const Key('pastVisit.product.lipovan')), findsOneWidget);
    expect(find.text('Time per slide'), findsNWidgets(2));
    expect(find.text('0:42'), findsOneWidget);
    await reveal(tester, 'pastVisit.sample.cardiora');
    expect(find.text('2 × Cardiora'), findsOneWidget);
    expect(find.text('Signed by the doctor'), findsOneWidget);
    await reveal(tester, 'pastVisit.voice');
    expect(find.text('Request: Cardiora 2026 study summary'), findsOneWidget);
    expect(find.text('0:52'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('an older record without details still opens', (tester) async {
    await openDoctors(tester);
    await tapKey(tester, 'doctors.item.doc-rana');
    await tapKey(tester, 'doctor.visit.hist-5');
    expect(find.byKey(const Key('pastVisit.checkIn')), findsNothing);
    expect(find.byKey(const Key('pastVisit.product.cardiora')), findsOneWidget);
    expect(find.text('No samples given.'), findsOneWidget);
    expect(find.text('Concerned'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a normal request is kept offline, shown, then sent', (
    tester,
  ) async {
    await openDoctors(tester);
    world.offline = true;
    await tapKey(tester, 'doctors.item.doc-salma');
    await tapKey(tester, 'doctor.request');
    expect(find.text('Doctor request'), findsOneWidget);

    await tapKey(tester, 'request.send');
    expect(find.text('Required'), findsOneWidget);
    expect(queued(), isEmpty);

    await tester.enterText(
      find.byKey(const Key('request.note')),
      'Patient leaflets in Arabic',
    );
    await tapKey(tester, 'request.send');
    final (kind, payload) = queued().single;
    expect(kind, 'doctor.request');
    expect(payload['accountId'], 'doc-salma');
    expect(payload['type'], 'other');
    expect(payload['note'], 'Patient leaflets in Arabic');
    expect(find.text('Saved. It shows at your next visit.'), findsOneWidget);
    expect(
      find.text('Open request: Patient leaflets in Arabic'),
      findsOneWidget,
    );

    await sendNow(tester);
    expect(queued(), isEmpty);
    // The office now has it open.
    expect(
      find.text('Open request: Patient leaflets in Arabic'),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('a joint visit goes to the manager with day and time', (
    tester,
  ) async {
    await openDoctors(tester);
    world.offline = true;
    await tapKey(tester, 'doctors.item.doc-hany');
    await tapKey(tester, 'doctor.request');
    await tapKey(tester, 'request.kind.manager');
    expect(find.byKey(const Key('request.date')), findsOneWidget);
    expect(find.byKey(const Key('request.time')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('request.note')),
      'Wants to discuss the outcomes study with you',
    );
    await tapKey(tester, 'request.send');

    final (kind, payload) = queued().single;
    expect(kind, 'doctor.jointVisit');
    final now = DateTime.now();
    expect(
      payload['date'],
      isoDate(DateTime(now.year, now.month, now.day + 1)),
    );
    expect(payload['time'], '13:00');
    final ask = find.byKey(Key('doctor.ask.${payload['id']}'));
    expect(ask, findsOneWidget);
    expect(find.textContaining('Joint visit asked for'), findsOneWidget);

    await sendNow(tester);
    expect(queued(), isEmpty);
    expect(ask, findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a marketing request needs a product, a cost and a purpose', (
    tester,
  ) async {
    await openDoctors(tester);
    world.offline = true;
    await tapKey(tester, 'doctors.item.doc-omar');
    await tapKey(tester, 'doctor.request');
    await tapKey(tester, 'request.kind.marketing');
    await tapKey(tester, 'request.send');
    expect(find.byKey(const Key('request.productsError')), findsOneWidget);
    expect(find.text('Required'), findsWidgets);
    expect(queued(), isEmpty);

    await tapKey(tester, 'request.mkType.clinic');
    await tapKey(tester, 'request.product.glucxr');
    await tester.enterText(find.byKey(const Key('request.estimate')), '9000');
    await tester.enterText(
      find.byKey(const Key('request.purpose')),
      'Diabetes awareness day at the clinic',
    );
    await tapKey(tester, 'request.send');

    final (kind, payload) = queued().single;
    expect(kind, 'marketing.request');
    expect(payload['accountId'], 'doc-omar');
    expect(payload['type'], 'clinic');
    expect(payload['products'], ['glucxr']);
    expect(payload['estimate'], 9000);
    expect(find.text('Sent to your manager for approval.'), findsOneWidget);
    expect(
      find.text('Marketing request: Clinic support. Waiting for your manager.'),
      findsOneWidget,
    );

    await sendNow(tester);
    expect(queued(), isEmpty);
    expect(
      find.text('Marketing request: Clinic support. Waiting for your manager.'),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('request and past visit in Arabic are right-to-left', (
    tester,
  ) async {
    await openDoctors(tester, locale: const Locale('ar'));
    await tapKey(tester, 'doctors.item.doc-hany');
    await tapKey(tester, 'doctor.visit.hist-1');
    expect(find.text('العينات المسلّمة'), findsOneWidget);
    expect(
      directionOf(tester, find.text('العينات المسلّمة')),
      TextDirection.rtl,
    );
    // Slide times stay m:ss left to right.
    expect(
      tester.widget<Text>(find.text('0:42')).textDirection,
      TextDirection.ltr,
    );

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tapKey(tester, 'doctor.request');
    expect(find.text('طلب الطبيب'), findsOneWidget);
    expect(
      directionOf(tester, find.byKey(const Key('request.note'))),
      TextDirection.rtl,
    );
    await closeApp(tester);
  });
}
