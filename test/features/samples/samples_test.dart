import 'dart:convert';

import 'package:axil_rep_mobile/features/doctors/data/doctor_models.dart';
import 'package:axil_rep_mobile/features/samples/data/sample_models.dart';
import 'package:axil_rep_mobile/features/samples/data/sample_repository.dart';
import 'package:axil_rep_mobile/features/visits/data/visit_models.dart';
import 'package:axil_rep_mobile/features/visits/data/visit_repository.dart';
import 'package:axil_rep_mobile/features/visits/visit_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mock_world.dart';
import '../../helpers/pump_app.dart';

VisitRecord _visit(
  String id,
  Map<String, int> samples, {
  bool done = true,
  bool signed = true,
}) {
  final at = DateTime.utc(2026, 12, 8, 10);
  return VisitRecord(
    id: id,
    day: '2026-12-08',
    accountId: 'doc-hany',
    samples: samples,
    signature: signed
        ? Signature(
            at: at,
            strokes: const [
              [Offset(0.1, 0.2), Offset(0.5, 0.6)],
            ],
          )
        : null,
    finishedAt: done ? at.add(const Duration(minutes: 12)) : null,
  );
}

/// AXILR-169: the sample bag (MR-16), samples with the doctor's signature
/// in the visit (MR-08) and the visit summary (MR-11).
void main() {
  group('bag balance', () {
    const items = [
      BagItem(productId: 'b', allocated: 40, given: 36),
      BagItem(productId: 'a', allocated: 60, given: 38),
    ];

    test('left is allocated less given, office and phone', () {
      final bag = SampleBag.build(
        items,
        {'sent'},
        [
          _visit('phone', {'a': 5, 'b': 0}),
          _visit('sent', {'a': 7}),
          _visit('open', {'a': 9}, done: false),
        ],
      );
      expect([for (final l in bag.lines) l.productId], ['a', 'b']);
      expect(bag.left('a'), 60 - 38 - 5, reason: 'only the visit on the phone');
      expect(bag.left('b'), 4);
      expect(bag.line('b')!.low, isTrue);
      expect(bag.line('a')!.low, isFalse);
      expect(bag.allocated, 100);
      expect(bag.given, 79);
      expect(bag.leftTotal, 21);
      expect(bag.left('missing'), 0);
    });

    test('the bag never goes below zero', () {
      final bag = SampleBag.build(
        const [BagItem(productId: 'a', allocated: 10, given: 8)],
        const {},
        [
          _visit('v1', {'a': 2}),
          _visit('v2', {'a': 3}),
        ],
      );
      expect(bag.left('a'), 0);
      expect(BagItem.fromJson('x', {'allocated': 0}), isNull);
      expect(BagItem.fromJson('x', {'allocated': 5, 'given': -3})!.given, 0);
    });

    test('handouts on the phone join the office ones, newest first', () {
      final pulled = Handout.fromJson('h1', {
        'accountId': 'doc-omar',
        'at': '2026-12-01T09:00:00Z',
        'items': [
          {'productId': 'a', 'qty': 2},
          {'productId': 'b', 'qty': 0},
        ],
      })!;
      expect(pulled.items, {'a': 2});
      final all = Handout.merge(
        [pulled],
        [
          _visit('phone', {'a': 3}),
          _visit('h1', {'a': 2}),
          _visit('none', {'a': 0}),
        ],
      );
      expect([for (final h in all) h.id], ['phone', 'h1']);
      expect(all.first.onPhone, isTrue);
      expect(all.first.units, 3);
      expect(all.last.onPhone, isFalse);
    });

    test('a visit keeps its samples and signature', () {
      final record = VisitRecord.fromJson(
        _visit('v', {'a': 2, 'b': 0}).toJson(),
      )!;
      expect(record.samples, {'a': 2, 'b': 0});
      expect(record.sampleUnits, 2);
      expect(record.signature!.strokes.single, const [
        Offset(0.1, 0.2),
        Offset(0.5, 0.6),
      ]);
      expect(record.signature!.toJson()['strokes'], [
        [0.1, 0.2, 0.5, 0.6],
      ]);
      final past = PastVisit.fromRecord(record, waiting: false);
      expect(past.samplesGiven.single.qty, 2);
      expect(past.samplesGiven.single.signed, isTrue);
      expect(Signature.fromJson({'at': 'x', 'strokes': <Object?>[]}), isNull);
    });
  });

  group('app', () {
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

    Future<void> reveal(WidgetTester tester, String key) async {
      await tester.scrollUntilVisible(
        find.byKey(Key(key)),
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pump();
    }

    Future<void> tapKey(WidgetTester tester, String key) async {
      final target = find.byKey(Key(key));
      if (target.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          target,
          200,
          scrollable: find
              .descendant(
                of: find.byType(ListView).last,
                matching: find.byType(Scrollable),
              )
              .first,
        );
      }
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
        ),
        locale: locale,
      );
      await settle(tester);
    }

    List<(String, Map<String, Object?>)> queued() => [
      for (final op in world.sync.state.operations)
        (op.kind, jsonDecode(op.payload) as Map<String, Object?>),
    ];

    Future<void> sign(WidgetTester tester) async {
      await tapKey(tester, 'visit.signature.collect');
      expect(find.text('Dr. Salma Nabil signs for 2 sample units.'), findsOne);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('signature.save')))
            .onPressed,
        isNull,
        reason: 'nothing to save before the doctor signs',
      );
      await tester.timedDrag(
        find.byKey(const Key('signature.pad')),
        const Offset(160, 60),
        const Duration(milliseconds: 300),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('signature.save')));
      await settle(tester);
    }

    Future<void> closeApp(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(world.db.close);
    }

    testWidgets('samples in a visit stay within the bag, need the '
        "doctor's signature and leave the bag", (tester) async {
      await open(tester);
      world.offline = true;
      await tapKey(tester, 'today.start');
      await tapKey(tester, 'visit.checkIn');
      await tapKey(tester, 'visit.product.cardiora');
      await tapKey(tester, 'visit.rating.cardiora.4');

      expect(find.text('Samples given'), findsOne);
      expect(find.text('Needed for every sample handed out'), findsOne);
      await tapKey(tester, 'visit.samples.add');
      await tester.tap(find.byKey(const Key('visit.samples.pick.cardiora')));
      await settle(tester);
      expect(find.text('22 left in your bag'), findsOne);

      // Typing more than is left stops at what the bag holds.
      await tapKey(tester, 'visit.sample.qty.cardiora');
      await tester.enterText(
        find.byKey(const Key('visit.sample.qtyField')),
        '30',
      );
      await tester.tap(find.byKey(const Key('visit.sample.qtyOk')));
      await settle(tester);
      expect(find.text('0 left in your bag'), findsOne);
      expect(
        tester
            .widget<IconButton>(
              find.byKey(const Key('visit.sample.more.cardiora')),
            )
            .onPressed,
        isNull,
      );
      await tapKey(tester, 'visit.sample.qty.cardiora');
      await tester.enterText(
        find.byKey(const Key('visit.sample.qtyField')),
        '2',
      );
      await tester.tap(find.byKey(const Key('visit.sample.qtyOk')));
      await settle(tester);
      expect(find.text('20 left in your bag'), findsOne);

      await tapKey(tester, 'visit.finish');
      expect(
        find.text("Collect the doctor's signature for the samples."),
        findsOne,
      );
      expect(queued().map((o) => o.$1), [VisitRepository.checkInKind]);

      await sign(tester);
      expect(find.textContaining('Signed by Dr. Salma Nabil · '), findsOne);
      // A change after signing needs a new signature.
      await tapKey(tester, 'visit.sample.more.cardiora');
      expect(find.text('Needed for every sample handed out'), findsOne);
      await tapKey(tester, 'visit.sample.less.cardiora');
      await sign(tester);

      await tapKey(tester, 'visit.finish');
      expect(find.text('Dr. Salma Nabil · done'), findsOne);
      expect(
        find.text(
          '2 sample units recorded and taken from your bag. Saved on the '
          'phone; it syncs when you have signal.',
        ),
        findsOne,
      );
      expect(find.text('Signed by the doctor'), findsOne);
      final report = queued()
          .firstWhere((o) => o.$1 == VisitRepository.reportKind)
          .$2;
      expect(report['samples'], [
        {'productId': 'cardiora', 'qty': 2},
      ]);
      final strokes =
          (report['signature']! as Map<String, Object?>)['strokes']!
              as List<Object?>;
      expect((strokes.single! as List<Object?>).length, greaterThan(2));

      await tapKey(tester, 'summary.done');
      await tapKey(tester, 'shell.tab.samples');
      expect(
        tester
            .widget<Text>(find.byKey(const Key('samples.bag.cardiora.left')))
            .data,
        '20',
      );
      await reveal(tester, 'samples.handout.${report['id']}');
      expect(find.text('On the phone'), findsOne);

      world.offline = false;
      world.sync.syncNow().ignore();
      await settle(tester);
      expect(queued(), isEmpty);
      // The office counted it: the handout is signed, the bag the same.
      expect(find.text('On the phone'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(Key('samples.handout.${report['id']}')),
          matching: find.text('Signed'),
        ),
        findsOne,
      );
      await tester.drag(find.byType(ListView).last, const Offset(0, 3000));
      await settle(tester);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('samples.bag.cardiora.left')))
            .data,
        '20',
      );
      await closeApp(tester);
    });

    testWidgets('the bag warns when low and asks for more offline', (
      tester,
    ) async {
      await open(tester);
      world.offline = true;
      await tapKey(tester, 'shell.tab.samples');
      expect(find.text('My samples'), findsOne);
      expect(
        tester.widget<Text>(find.byKey(const Key('samples.left'))).data,
        '74',
      );
      expect(find.text('units left of 180'), findsOne);
      expect(find.text('Running low: Lipovan.'), findsOne);

      await tapKey(tester, 'samples.requestMore');
      await tester.tap(find.byKey(const Key('samples.requestProduct.glucxr')));
      await tester.enterText(find.byKey(const Key('samples.requestQty')), '0');
      await tester.tap(find.byKey(const Key('samples.requestSend')));
      await tester.pump();
      expect(find.text('Enter 1 to 9999 units.'), findsOne);
      await tester.enterText(find.byKey(const Key('samples.requestQty')), '25');
      await tester.tap(find.byKey(const Key('samples.requestSend')));
      await settle(tester);

      final (kind, payload) = queued().single;
      expect(kind, SampleRepository.requestKind);
      expect(payload['productId'], 'glucxr');
      expect(payload['qty'], 25);
      const waiting =
          'Request sent: 25 × Glucanet XR. Waiting for your manager.';
      expect(find.text(waiting), findsOne);

      world.offline = false;
      world.sync.syncNow().ignore();
      await settle(tester);
      expect(queued(), isEmpty);
      expect(find.text(waiting), findsOne, reason: 'pending at the office');
      await reveal(tester, 'samples.handout.hist-1');
      expect(find.text('2 × Cardiora'), findsWidgets);
      await closeApp(tester);
    });

    testWidgets('My samples in Arabic is right-to-left', (tester) async {
      await open(tester, locale: const Locale('ar'));
      await tapKey(tester, 'shell.tab.samples');
      expect(find.text('عيناتي'), findsOne);
      expect(directionOf(tester, find.text('عيناتي')), TextDirection.rtl);
      expect(find.text('في حقيبتك'), findsOne);
      // Batch and expiry stay left to right.
      final batch = tester.widget<Text>(
        find.text('تشغيلة CR-2611 · صلاحية 2027-08'),
      );
      expect(batch.textDirection, TextDirection.ltr);
      await closeApp(tester);
    });
  });
}
