import 'dart:convert';

import 'package:axil_rep_mobile/core/location/location_service.dart';
import 'package:axil_rep_mobile/features/visits/data/visit_repository.dart';
import 'package:axil_rep_mobile/features/visits/visit_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mock_world.dart';
import '../../helpers/pump_app.dart';

/// The medical rep's day (AXILR-82) end to end against the in-app mock BE:
/// today's schedule, GPS check-in, the visit report with voice notes, and
/// the offline queue.
void main() {
  late MockWorld world;
  late FakeLocationService location;
  late FakeVoiceRecorder recorder;

  setUp(() {
    world = MockWorld();
    location = FakeLocationService();
    recorder = FakeVoiceRecorder();
  });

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

  Future<void> openToday(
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
        location: location,
        recorder: () => recorder,
      ),
      demoTools: true,
      locale: locale,
    );
    await settle(tester);
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final target = find.byKey(Key(key));
    if (target.evaluate().isEmpty) {
      // Lists build only what is on screen: scroll until it exists.
      await tester.scrollUntilVisible(
        target,
        200,
        // The screen's list, not the scroller inside a text field.
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
    }
    await tester.ensureVisible(find.byKey(Key(key)));
    // A snackbar from the step before may cover the bottom actions.
    for (final m in tester.stateList<ScaffoldMessengerState>(
      find.byType(ScaffoldMessenger),
    )) {
      m.removeCurrentSnackBar();
    }
    await tester.pump();
    await tester.tap(find.byKey(Key(key)));
    await settle(tester);
  }

  Future<void> scrollToTop(WidgetTester tester) async {
    await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
    await settle(tester);
  }

  List<(String, Map<String, Object?>)> pending() => [
    for (final op in world.sync.state.operations)
      (op.kind, jsonDecode(op.payload) as Map<String, Object?>),
  ];

  /// A doctor visit needs a product presented and rated (AXILR-136).
  Future<void> present(
    WidgetTester tester, [
    String product = 'cardiora',
    int stars = 4,
  ]) async {
    await tapKey(tester, 'visit.product.$product');
    await tapKey(tester, 'visit.rating.$product.$stars');
  }

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(world.db.close);
  }

  testWidgets('a scheduled visit: check in on site, report with a voice '
      'note, finish', (tester) async {
    await openToday(tester);
    expect(find.text('0 of 5 visits done'), findsOneWidget);
    expect(find.text('Dr. Salma Nabil'), findsWidgets);

    await tapKey(tester, 'today.start');
    expect(find.byKey(const Key('visit.checkIn')), findsOneWidget);
    await tapKey(tester, 'visit.checkIn');
    expect(location.requests, 1);
    expect(find.byKey(const Key('visit.checkedIn')), findsOneWidget);
    expect(find.byKey(const Key('visit.flagged')), findsNothing);

    await present(tester);
    await tapKey(tester, 'visit.feedback.positive');
    await tester.enterText(
      find.byKey(const Key('visit.notes')),
      'Asked about the combination with Lipovan.',
    );
    await tapKey(tester, 'visit.record');
    expect(recorder.recording, isTrue);
    await tester.pump(const Duration(seconds: 3));
    expect(find.byKey(const Key('visit.recording')), findsOneWidget);
    await tapKey(tester, 'visit.record');
    expect(find.byKey(const Key('visit.voice.0')), findsOneWidget);

    world.offline = true; // keep the queue visible for the assertions
    await tapKey(tester, 'visit.finish');
    // The summary (MR-11) replaces the visit.
    expect(find.text('Dr. Salma Nabil · done'), findsOneWidget);
    expect(
      find.text('Saved on the phone; it syncs when you have signal.'),
      findsOneWidget,
    );
    expect(find.text('Cardiora'), findsOneWidget);
    expect(find.text('1 voice notes'), findsOneWidget);
    await tapKey(tester, 'summary.done');
    await scrollToTop(tester);
    expect(find.text('1 of 5 visits done'), findsOneWidget);

    final ops = pending();
    final report = ops.firstWhere((o) => o.$1 == VisitRepository.reportKind);
    expect(report.$2['products'], ['cardiora']);
    expect(report.$2['ratings'], {'cardiora': 4});
    expect(report.$2['jointVisit'], isFalse);
    expect(report.$2['feedback'], 'positive');
    expect(report.$2['notes'], 'Asked about the combination with Lipovan.');
    final voice = ops.firstWhere((o) => o.$1 == VisitRepository.voiceKind);
    expect(voice.$2['visitId'], report.$2['id']);
    expect(voice.$2['audio'], base64Encode([1, 2, 3, 4]));
    await closeApp(tester);
  });

  testWidgets('checking in far from the clinic needs a reason and is '
      'flagged', (tester) async {
    await openToday(tester);
    world.offline = true;
    // Dr. Tamer Adel is in Heliopolis, more than 3 km from the demo spot.
    await tapKey(tester, 'today.stop.3');
    await tapKey(tester, 'visit.checkIn');
    expect(find.byKey(const Key('visit.far')), findsOneWidget);
    expect(find.textContaining('(zone 200 m)'), findsOneWidget);
    final confirm = find.byKey(const Key('visit.farConfirm'));
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('visit.farReason')),
      'Clinic moved to the hospital today',
    );
    await settle(tester);
    await tapKey(tester, 'visit.farConfirm');
    expect(find.byKey(const Key('visit.flagged')), findsOneWidget);

    final checkIn = pending().single;
    expect(checkIn.$1, VisitRepository.checkInKind);
    expect(checkIn.$2['farReason'], 'Clinic moved to the hospital today');
    expect(checkIn.$2['distanceM'], greaterThan(3000));
    expect(checkIn.$2['mocked'], isFalse);
    await closeApp(tester);
  });

  testWidgets('location refused: the rep is told how to allow it, then '
      'checks in', (tester) async {
    location.result = const LocationDenied(permanently: true);
    await openToday(tester);
    await tapKey(tester, 'today.start');
    await tapKey(tester, 'visit.checkIn');
    expect(
      find.text(
        'Location is blocked for this app. Allow it in Settings, then try '
        'again.',
      ),
      findsOneWidget,
    );
    await tapKey(tester, 'visit.openSettings');
    expect(location.settingsOpened, 1);

    location.result = const FakeLocationAt.demo(mocked: true);
    await tapKey(tester, 'visit.checkIn');
    expect(find.byKey(const Key('visit.checkedIn')), findsOneWidget);
    expect(
      find.textContaining('Mock location detected'),
      findsOneWidget,
      reason: 'a mock location is recorded and shown, never hidden',
    );
    await closeApp(tester);
  });

  testWidgets('a visit done offline waits in the queue and is sent later', (
    tester,
  ) async {
    await openToday(tester);
    world.offline = true;
    await tapKey(tester, 'today.start');
    await tapKey(tester, 'visit.checkIn');
    await present(tester);
    await tapKey(tester, 'visit.finish');
    await tapKey(tester, 'summary.done');
    expect(pending().map((o) => o.$1), [
      VisitRepository.checkInKind,
      VisitRepository.reportKind,
    ]);

    world.offline = false;
    world.sync.syncNow().ignore();
    await settle(tester);
    expect(pending(), isEmpty);
    expect(world.pushes, greaterThan(0));
    await scrollToTop(tester);
    expect(find.text('1 of 5 visits done'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('an unplanned visit is added to the day', (tester) async {
    await openToday(tester);
    await tapKey(tester, 'today.addUnplanned');
    await tapKey(tester, 'today.pick.doc-wael');
    await tapKey(tester, 'visit.checkIn');
    // Dr. Wael is far from the demo spot too.
    await tester.enterText(
      find.byKey(const Key('visit.farReason')),
      'Doctor asked to meet at the hospital',
    );
    await settle(tester);
    await tapKey(tester, 'visit.farConfirm');
    await present(tester, 'lipovan', 5);
    await tapKey(tester, 'visit.finish');
    await tapKey(tester, 'summary.done');
    await scrollToTop(tester);
    expect(find.text('1 of 6 visits done'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Unplanned'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Unplanned'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('no microphone: the rep is told, the visit goes on', (
    tester,
  ) async {
    recorder.granted = false;
    await openToday(tester);
    await tapKey(tester, 'today.start');
    await tapKey(tester, 'visit.checkIn');
    await tapKey(tester, 'visit.record');
    expect(find.byKey(const Key('visit.micDenied')), findsOneWidget);
    expect(find.byKey(const Key('visit.finish')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a doctor visit cannot finish without a product rated 1 to 5', (
    tester,
  ) async {
    await openToday(tester);
    world.offline = true;
    await tapKey(tester, 'today.start');
    await tapKey(tester, 'visit.checkIn');

    await tapKey(tester, 'visit.finish');
    expect(find.text('Pick at least one product you presented.'), findsOne);
    expect(pending().map((o) => o.$1), [VisitRepository.checkInKind]);

    await tapKey(tester, 'visit.product.cardiora');
    // The warning follows what is still missing.
    expect(
      find.text('Rate every product you presented, 1 to 5 stars.'),
      findsOne,
    );
    await tapKey(tester, 'visit.finish');
    expect(
      find.text('Rate every product you presented, 1 to 5 stars.'),
      findsOne,
    );
    expect(pending(), hasLength(1));

    await tapKey(tester, 'visit.rating.cardiora.2');
    expect(find.byKey(const Key('visit.finishProblem')), findsNothing);
    // Removing the product drops its rating with it.
    await scrollToTop(tester);
    await tapKey(tester, 'visit.product.cardiora');
    await tapKey(tester, 'visit.product.cardiora');
    await tapKey(tester, 'visit.finish');
    expect(find.byKey(const Key('visit.finishProblem')), findsOne);
    await tapKey(tester, 'visit.rating.cardiora.5');
    await tapKey(tester, 'visit.finish');
    final report = pending().last;
    expect(report.$1, VisitRepository.reportKind);
    expect(report.$2['ratings'], {'cardiora': 5});
    await closeApp(tester);
  });

  testWidgets('joint visit, a doctor request and a reminder are saved '
      'offline and followed up', (tester) async {
    await openToday(tester);
    expect(find.text('1 reminder due'), findsOne);
    world.offline = true;
    await tapKey(tester, 'today.start');
    await tapKey(tester, 'visit.checkIn');
    await present(tester);
    await tapKey(tester, 'visit.joint');

    await tapKey(tester, 'visit.addRequest');
    final save = find.byKey(const Key('visit.requestSave'));
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tapKey(tester, 'visit.requestType.samples');
    await tester.enterText(
      find.byKey(const Key('visit.requestNote')),
      'Ten starter packs',
    );
    await tapKey(tester, 'visit.requestSave');
    expect(find.byKey(const Key('visit.request.0')), findsOne);

    await tapKey(tester, 'visit.addReminder');
    await tester.enterText(
      find.byKey(const Key('visit.reminderNote')),
      'Bring the new study',
    );
    await settle(tester);
    await tapKey(tester, 'visit.reminderSave');
    expect(find.byKey(const Key('visit.reminder.0')), findsOne);

    await tapKey(tester, 'visit.finish');
    await tapKey(tester, 'summary.done');
    final ops = pending();
    final report = ops.firstWhere((o) => o.$1 == VisitRepository.reportKind);
    expect(report.$2['jointVisit'], isTrue);
    final requests = report.$2['requests']! as List<Object?>;
    expect(requests.single, containsPair('type', 'samples'));
    expect(requests.single, containsPair('note', 'Ten starter packs'));
    final reminder = ops.firstWhere(
      (o) => o.$1 == VisitRepository.reminderKind,
    );
    expect(reminder.$2['accountId'], 'doc-salma');
    expect(reminder.$2['visitId'], report.$2['id']);
    expect(reminder.$2['note'], 'Bring the new study');
    final due = DateTime.parse(reminder.$2['due']! as String);
    final today = DateTime.now();
    expect(
      due.difference(DateTime(today.year, today.month, today.day)).inDays,
      7,
    );

    // Follow-ups show the offline work at once.
    await scrollToTop(tester);
    await tapKey(tester, 'today.followUps');
    final requestId = (requests.single! as Map<String, Object?>)['id'];
    final reminderId = reminder.$2['id'];
    expect(find.byKey(Key('followUps.reminder.$reminderId')), findsOne);
    expect(find.byKey(const Key('followUps.reminder.rem-demo-1')), findsOne);
    expect(
      find.descendant(
        of: find.byKey(Key('followUps.request.$requestId.status')),
        matching: find.text('Waiting to send'),
      ),
      findsOne,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('followUps.request.req-demo-1.status')),
        matching: find.text('Done'),
      ),
      findsOne,
    );

    // Marking a reminder done works offline too.
    await tapKey(tester, 'followUps.reminder.rem-demo-1');
    expect(
      find.byKey(const Key('followUps.reminder.rem-demo-1')),
      findsNothing,
    );
    expect(pending().last.$1, VisitRepository.reminderDoneKind);

    world.offline = false;
    world.sync.syncNow().ignore();
    await settle(tester);
    expect(pending(), isEmpty);
    expect(
      find.byKey(const Key('followUps.reminder.rem-demo-1')),
      findsNothing,
    );
    expect(find.byKey(Key('followUps.reminder.$reminderId')), findsOne);
    expect(
      find.descendant(
        of: find.byKey(Key('followUps.request.$requestId.status')),
        matching: find.text('Open'),
      ),
      findsOne,
    );
    await closeApp(tester);
  });

  testWidgets('follow-ups in Arabic are right-to-left', (tester) async {
    await openToday(tester, locale: const Locale('ar'));
    expect(find.text('تذكير واحد مستحق'), findsOne);
    await tapKey(tester, 'today.followUps');
    final reminder = find.byKey(const Key('followUps.reminder.rem-demo-1'));
    expect(directionOf(tester, reminder), TextDirection.rtl);
    expect(find.text('المتابعات'), findsOne);
    expect(find.text('تم'), findsOne);
    await closeApp(tester);
  });

  testWidgets('today in Arabic is right-to-left with Arabic names', (
    tester,
  ) async {
    await openToday(tester, locale: const Locale('ar'));
    final progress = find.byKey(const Key('today.progress'));
    expect(directionOf(tester, progress), TextDirection.rtl);
    expect(find.text('تمت 0 من 5 زيارات'), findsOneWidget);
    expect(find.text('د. سلمى نبيل'), findsWidgets);
    await tapKey(tester, 'today.start');
    expect(find.text('سجّل الوصول هنا'), findsOneWidget);
    await closeApp(tester);
  });
}
