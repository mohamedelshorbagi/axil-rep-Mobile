import 'dart:convert';

import 'package:axil_rep_mobile/features/doctors/data/doctor_repository.dart';
import 'package:axil_rep_mobile/features/visits/visit_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mock_world.dart';
import '../../helpers/pump_app.dart';

/// My doctors (AXILR-168) end to end against the in-app mock BE: the list
/// with search and filters, the profile, suggestions to the manager
/// (offline, then sent) and Start visit.
void main() {
  late MockWorld world;

  setUp(() => world = MockWorld());

  /// Lets Drift and the mock BE finish their real async work, then
  /// rebuilds. Fake time alone never delivers Drift's stream results.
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

  Future<void> tapKey(WidgetTester tester, String key) async {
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
    await tester.tap(target);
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

  List<(String, Map<String, Object?>)> queued() => [
    for (final op in world.sync.state.operations)
      (op.kind, jsonDecode(op.payload) as Map<String, Object?>),
  ];

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(world.db.close);
  }

  testWidgets('the list: count, search, class and specialty filters', (
    tester,
  ) async {
    await openDoctors(tester);
    expect(find.textContaining('8 doctors'), findsOneWidget);
    expect(find.byKey(const Key('doctors.item.doc-hany')), findsOneWidget);
    expect(find.text('Cardiology · Class A'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('doctors.search')), 'salma');
    await settle(tester);
    expect(find.byKey(const Key('doctors.item.doc-salma')), findsOneWidget);
    expect(find.byKey(const Key('doctors.item.doc-hany')), findsNothing);

    // Search also finds the area.
    await tester.enterText(
      find.byKey(const Key('doctors.search')),
      'heliopolis',
    );
    await settle(tester);
    expect(find.byKey(const Key('doctors.item.doc-rana')), findsOneWidget);
    expect(find.byKey(const Key('doctors.item.doc-hany')), findsNothing);

    await tester.enterText(find.byKey(const Key('doctors.search')), 'zzz');
    await settle(tester);
    expect(find.byKey(const Key('doctors.noMatch')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('doctors.search')), '');
    await tapKey(tester, 'doctors.class.B');
    expect(find.byKey(const Key('doctors.item.doc-rana')), findsOneWidget);
    expect(find.byKey(const Key('doctors.item.doc-hany')), findsNothing);

    await tapKey(tester, 'doctors.class.all');
    await tapKey(tester, 'doctors.specialty.Cardiology');
    expect(find.byKey(const Key('doctors.item.doc-hany')), findsOneWidget);
    expect(find.byKey(const Key('doctors.item.doc-rana')), findsOneWidget);
    expect(find.byKey(const Key('doctors.item.doc-salma')), findsNothing);
    await closeApp(tester);
  });

  testWidgets('the profile: facts, linked pharmacies, last visits', (
    tester,
  ) async {
    await openDoctors(tester);
    await tapKey(tester, 'doctors.item.doc-hany');
    expect(find.text('Dr. Hany Fawzy'), findsOneWidget);
    expect(find.text('Consultant · Cardiology · Class A'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('doctor.window'))).data,
      '11:00–13:00',
    );
    expect(find.text('20–40 a day'), findsOneWidget);
    expect(find.text('A · B'), findsOneWidget);
    await reveal(tester, 'doctor.pharmacy.ph-nile');
    expect(find.byKey(const Key('doctor.pharmacy.ph-hayah')), findsOneWidget);
    expect(find.text('Nile Pharmacy'), findsOneWidget);
    await reveal(tester, 'doctor.visit.hist-1');
    expect(find.byKey(const Key('doctor.visit.hist-2')), findsOneWidget);
    expect(find.textContaining('Cardiora, Lipovan'), findsOneWidget);
    expect(find.textContaining('2 samples'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a suggested change is queued offline, shown as waiting, '
      'then sent', (tester) async {
    await openDoctors(tester);
    world.offline = true;
    await tapKey(tester, 'doctors.item.doc-salma');
    expect(find.byKey(const Key('doctor.changePending')), findsNothing);

    await tapKey(tester, 'doctor.suggestChange');
    // Nothing changed yet: nothing is sent.
    await tapKey(tester, 'doctorChange.send');
    expect(find.byKey(const Key('doctorChange.error')), findsOneWidget);
    expect(queued(), isEmpty);

    await tapKey(tester, 'doctorChange.prescriber');
    await tester.tap(find.text('No').last);
    await settle(tester);
    await tapKey(tester, 'doctorChange.pharmacy.ph-nile');
    await tapKey(tester, 'doctorChange.send');

    final ops = queued();
    expect(ops, hasLength(1));
    final (kind, payload) = ops.single;
    expect(kind, 'doctor.change');
    expect(payload['accountId'], 'doc-salma');
    expect(payload['changes'], {
      'prescriber': false,
      'pharmacies': ['ph-hayah', 'ph-nile'],
    });
    expect(find.byKey(const Key('doctor.changePending')), findsOneWidget);

    world.offline = false;
    world.sync.syncNow().ignore();
    await settle(tester);
    expect(queued(), isEmpty);
    // The BE now holds it as pending: still waiting for the manager.
    expect(find.byKey(const Key('doctor.changePending')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('suggest a new doctor: required fields, queued, shown', (
    tester,
  ) async {
    await openDoctors(tester);
    world.offline = true;
    await tapKey(tester, 'doctors.suggest');
    await tapKey(tester, 'doctorSuggest.send');
    expect(find.text('Required'), findsWidgets);
    expect(queued(), isEmpty);

    await tester.enterText(
      find.byKey(const Key('doctorSuggest.name')),
      'Dr. Sherif Hanna',
    );
    await tester.enterText(
      find.byKey(const Key('doctorSuggest.specialty')),
      'Endocrinology',
    );
    await tester.enterText(
      find.byKey(const Key('doctorSuggest.place')),
      'Nasr City',
    );
    await tapKey(tester, 'doctorSuggest.send');
    final (kind, payload) = queued().single;
    expect(kind, 'doctor.suggest');
    expect(payload['name'], 'Dr. Sherif Hanna');
    expect(payload.containsKey('phone'), isFalse);
    final banner = find.text(
      'Suggested Dr. Sherif Hanna. Waiting for your manager.',
    );
    // Below the list of doctors.
    await tester.scrollUntilVisible(
      banner,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(banner, findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('Start visit opens the planned visit for that doctor', (
    tester,
  ) async {
    await openDoctors(tester);
    await tapKey(tester, 'doctors.item.doc-hany');
    await tapKey(tester, 'doctor.start');
    expect(find.byKey(const Key('visit.checkIn')), findsOneWidget);
    expect(find.text('Dr. Hany Fawzy'), findsWidgets);
    await closeApp(tester);
  });

  testWidgets('My doctors and the profile in Arabic are right-to-left', (
    tester,
  ) async {
    await openDoctors(tester, locale: const Locale('ar'));
    expect(find.text('د. هاني فوزي'), findsOneWidget);
    expect(find.text('قلب · الفئة A'), findsOneWidget);
    expect(
      directionOf(tester, find.byKey(const Key('doctors.search'))),
      TextDirection.rtl,
    );
    await tapKey(tester, 'doctors.item.doc-hany');
    expect(find.text('استشاري'), findsWidgets);
    expect(
      directionOf(tester, find.byKey(const Key('doctor.line'))),
      TextDirection.rtl,
    );
    // The time range stays left to right inside Arabic.
    final window = tester.widget<Text>(find.byKey(const Key('doctor.window')));
    expect(window.textDirection, TextDirection.ltr);
    expect(window.data, '11:00–13:00');
    await closeApp(tester);
  });
}
