import 'dart:convert';

import 'package:axil_rep_mobile/core/camera/photo_capture.dart';
import 'package:axil_rep_mobile/features/deliveries/data/delivery_models.dart';
import 'package:axil_rep_mobile/features/deliveries/sales_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mock_world.dart';
import '../../helpers/pump_app.dart';

/// The sales rep's day (AXILR-107) end to end against the in-app mock BE:
/// Today, deliveries with check-in and proof photo, pharmacies and the
/// pharmacy visit, offline then synced.
void main() {
  late MockWorld world;
  late FakeLocationService location;
  late FakePhotoCapture camera;

  setUp(() {
    world = MockWorld();
    location = FakeLocationService();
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

  Future<void> openApp(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    await world.signIn('sales');
    await pumpFieldApp(
      tester,
      world.auth,
      sync: world.sync,
      sales: SalesServices(
        repository: world.sales,
        location: location,
        camera: camera,
      ),
      demoTools: true,
      locale: locale,
    );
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
    await tester.ensureVisible(find.byKey(Key(key)));
    for (final m in tester.stateList<ScaffoldMessengerState>(
      find.byType(ScaffoldMessenger),
    )) {
      m.removeCurrentSnackBar();
    }
    await tester.pump();
    await tester.tap(find.byKey(Key(key)));
    await settle(tester);
  }

  List<(String, Map<String, Object?>)> pending() => [
    for (final op in world.sync.state.operations)
      (op.kind, jsonDecode(op.payload) as Map<String, Object?>),
  ];

  Finder statusOf(String id, String text) => find.descendant(
    of: find.byKey(Key('deliveries.item.$id.status')),
    matching: find.text(text),
  );

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(world.db.close);
  }

  testWidgets('Today shows the deliveries and suggests pharmacies to visit', (
    tester,
  ) async {
    await openApp(tester);
    expect(find.text('1 of 3 delivered'), findsOne);
    expect(find.textContaining('#10479 · El-Shifa Pharmacy'), findsOne);
    expect(find.textContaining('EGP 6,240.50'), findsOne);
    await tester.scrollUntilVisible(
      find.byKey(const Key('salesToday.suggest.ph-hikma')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Stock last updated 3 days ago'), findsOne);
    expect(find.text('No visit for 12 days'), findsOne);
    expect(
      find.byKey(const Key('salesToday.suggest.ph-shifa')),
      findsNothing,
      reason: 'fresh stock and a recent visit',
    );
    await closeApp(tester);
  });

  testWidgets('a delivery done offline: check in, photo required, '
      'then sent', (tester) async {
    await openApp(tester);
    await tapKey(tester, 'shell.tab.deliveries');
    expect(find.text('1 of 3 delivered'), findsOne);
    world.offline = true;

    await tapKey(tester, 'deliveries.deliver.10479');
    expect(find.text('Order #10479'), findsOne);
    expect(find.byKey(const Key('delivery.confirm')), findsNothing);
    await tapKey(tester, 'delivery.checkIn');
    expect(location.requests, 1);
    expect(find.byKey(const Key('delivery.checkedIn')), findsOne);
    expect(find.byKey(const Key('delivery.flagged')), findsNothing);
    expect(find.textContaining('from the pharmacy'), findsOne);

    await tapKey(tester, 'delivery.confirm');
    expect(find.byKey(const Key('delivery.photoMissing')), findsOne);
    expect(pending().map((o) => o.$1), [SalesOps.deliveryCheckIn]);

    await tapKey(tester, 'delivery.photo');
    expect(camera.opened, 1);
    expect(find.byKey(const Key('delivery.photoPreview')), findsOne);
    expect(find.byKey(const Key('delivery.photoMissing')), findsNothing);
    await tapKey(tester, 'delivery.confirm');
    expect(find.text('Delivered. It syncs when you have signal.'), findsOne);

    expect(statusOf('10479', 'Delivered'), findsOne);
    expect(find.byKey(const Key('deliveries.item.10479.pending')), findsOne);
    await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
    await settle(tester);
    expect(find.text('2 of 3 delivered'), findsOne);
    final ops = pending();
    expect(ops.map((o) => o.$1), [
      SalesOps.deliveryCheckIn,
      SalesOps.deliveryProof,
    ]);
    final checkIn = ops.first.$2;
    expect(checkIn['id'], '10479');
    expect(checkIn['distanceM'], lessThan(50));
    final proof = ops.last.$2;
    expect(proof['photo'], base64Encode([9, 8, 7, 6]));
    expect(proof['mime'], 'image/jpeg');
    expect(
      proof.keys.where((k) => k.toLowerCase().contains('cash')),
      isEmpty,
      reason: 'no cash collected step (decision 2026-12-03)',
    );

    world.offline = false;
    world.sync.syncNow().ignore();
    await settle(tester);
    expect(pending(), isEmpty);
    expect(
      find.byKey(const Key('deliveries.item.10479.pending')),
      findsNothing,
    );
    expect(statusOf('10479', 'Delivered'), findsOne);
    await closeApp(tester);
  });

  testWidgets('start a delivery, check in far away with a reason; camera '
      'refused is explained', (tester) async {
    camera.next = const PhotoDenied();
    await openApp(tester);
    await tapKey(tester, 'shell.tab.deliveries');
    world.offline = true;
    expect(statusOf('10482', 'Preparing'), findsOne);

    await tapKey(tester, 'deliveries.start.10482');
    expect(statusOf('10482', 'On the way'), findsOne);
    expect(pending().single.$1, SalesOps.deliveryStart);

    // Al-Nour Pharmacy is about 150 m from the demo spot.
    await tapKey(tester, 'deliveries.deliver.10482');
    await tapKey(tester, 'delivery.checkIn');
    expect(find.byKey(const Key('delivery.far')), findsOne);
    expect(find.textContaining('(zone 50 m)'), findsOne);
    await tester.enterText(
      find.byKey(const Key('delivery.farReason')),
      'Street closed, parked at the corner',
    );
    await settle(tester);
    await tapKey(tester, 'delivery.farConfirm');
    expect(find.byKey(const Key('delivery.flagged')), findsOne);
    final checkIn = pending().last.$2;
    expect(checkIn['farReason'], 'Street closed, parked at the corner');
    expect(checkIn['distanceM'], greaterThan(50));

    await tapKey(tester, 'delivery.photo');
    expect(find.byKey(const Key('delivery.cameraDenied')), findsOne);
    await closeApp(tester);
  });

  testWidgets('search a pharmacy, see its stock, visit it offline', (
    tester,
  ) async {
    await openApp(tester);
    await tapKey(tester, 'shell.tab.pharmacies');
    expect(find.byKey(const Key('pharmacies.item.ph-nour')), findsOne);
    await tester.enterText(find.byKey(const Key('pharmacies.search')), 'shifa');
    await settle(tester);
    expect(find.byKey(const Key('pharmacies.item.ph-nour')), findsNothing);

    await tapKey(tester, 'pharmacies.item.ph-shifa');
    expect(find.text('Dr. Ahmed Mansour'), findsOne);
    expect(find.byKey(const Key('pharmacy.stock.airvent')), findsOne);
    world.offline = true;

    await tapKey(tester, 'pharmacy.visit');
    await tapKey(tester, 'pharmacyVisit.checkIn');
    expect(find.byKey(const Key('pharmacyVisit.checkedIn')), findsOne);
    await tapKey(tester, 'pharmacyVisit.check.displayed');
    await tapKey(tester, 'pharmacyVisit.check.offerExplained');
    await tapKey(tester, 'pharmacyVisit.note');
    await tester.enterText(
      find.byKey(const Key('pharmacyVisit.note')),
      'Asked for more Airvent before winter',
    );
    await tapKey(tester, 'pharmacyVisit.save');
    expect(
      find.text('Pharmacy visit saved. It syncs when you have signal.'),
      findsOne,
    );
    expect(find.byKey(const Key('pharmacy.visited')), findsOne);

    final ops = pending();
    expect(ops.map((o) => o.$1), [SalesOps.visitCheckIn, SalesOps.visitReport]);
    final report = ops.last.$2;
    expect(report['id'], ops.first.$2['id']);
    expect(report['checks'], {
      'displayed': true,
      'stockChecked': false,
      'offerExplained': true,
    });
    expect(report['note'], 'Asked for more Airvent before winter');

    world.offline = false;
    world.sync.syncNow().ignore();
    await settle(tester);
    expect(pending(), isEmpty);
    expect(find.byKey(const Key('pharmacy.visited')), findsOne);
    await closeApp(tester);
  });

  Finder qtyOf(String id) => find.byKey(Key('pharmacyVisit.qty.$id'));
  String shown(WidgetTester tester, String id) =>
      tester.widget<Text>(qtyOf(id)).data!;

  testWidgets('shelf counts and a shelf photo are saved offline, update the '
      'stock at once and sync', (tester) async {
    await openApp(tester);
    await tapKey(tester, 'shell.tab.pharmacies');
    await tapKey(tester, 'pharmacies.item.ph-shifa');
    world.offline = true;
    await tapKey(tester, 'pharmacy.visit');
    await tapKey(tester, 'pharmacyVisit.checkIn');

    // Stocked products first, each "not counted" until the rep counts it.
    expect(find.byKey(const Key('pharmacyVisit.shelf.cardiora')), findsOne);
    expect(shown(tester, 'airvent'), '–');
    expect(find.textContaining('Last count 3'), findsOne);

    // + from "not counted" is 1, − is 0 (not on the shelf).
    await tapKey(tester, 'pharmacyVisit.more.airvent');
    await tapKey(tester, 'pharmacyVisit.more.airvent');
    expect(shown(tester, 'airvent'), '2');
    await tapKey(tester, 'pharmacyVisit.less.gastrimed');
    expect(shown(tester, 'gastrimed'), '0');
    expect(find.textContaining('Not on the shelf'), findsOne);

    // A large count is typed.
    await tapKey(tester, 'pharmacyVisit.qty.cardiora');
    await tester.enterText(
      find.byKey(const Key('pharmacyVisit.qtyField')),
      '20',
    );
    await tapKey(tester, 'pharmacyVisit.qtyOk');
    expect(shown(tester, 'cardiora'), '20');

    await tapKey(tester, 'pharmacyVisit.photo');
    expect(camera.opened, 1);
    expect(find.byKey(const Key('pharmacyVisit.photoPreview')), findsOne);
    await tapKey(tester, 'pharmacyVisit.save');

    final report = pending().last.$2;
    expect(
      report['availability'],
      unorderedEquals([
        {'productId': 'airvent', 'qty': 2},
        {'productId': 'gastrimed', 'qty': 0},
        {'productId': 'cardiora', 'qty': 20},
      ]),
    );
    expect(report['photo'], base64Encode([9, 8, 7, 6]));
    expect(report['mime'], 'image/jpeg');

    // Offline, the pharmacy page already shows the new counts.
    Finder stockQty(String id, String qty) => find.descendant(
      of: find.byKey(Key('pharmacy.stock.$id')),
      matching: find.text(qty),
    );
    expect(stockQty('airvent', '2'), findsOne);
    expect(stockQty('cardiora', '20'), findsOne);
    expect(stockQty('gastrimed', '0'), findsOne);

    world.offline = false;
    world.sync.syncNow().ignore();
    await settle(tester);
    expect(pending(), isEmpty);
    expect(stockQty('airvent', '2'), findsOne);
    expect(stockQty('gastrimed', '0'), findsOne);
    await closeApp(tester);
  });

  testWidgets('a refused camera leaves the visit savable without a photo', (
    tester,
  ) async {
    camera.next = const PhotoDenied();
    await openApp(tester);
    await tapKey(tester, 'shell.tab.pharmacies');
    await tapKey(tester, 'pharmacies.item.ph-shifa');
    world.offline = true;
    await tapKey(tester, 'pharmacy.visit');
    await tapKey(tester, 'pharmacyVisit.checkIn');
    await tapKey(tester, 'pharmacyVisit.photo');
    expect(find.byKey(const Key('pharmacyVisit.cameraDenied')), findsOne);
    expect(find.byKey(const Key('pharmacyVisit.photoPreview')), findsNothing);
    await tapKey(tester, 'pharmacyVisit.save');
    final report = pending().last.$2;
    expect(report.containsKey('photo'), isFalse);
    expect(report['availability'], isEmpty);
    await closeApp(tester);
  });

  testWidgets('the shelf count in Arabic is right-to-left', (tester) async {
    await openApp(tester, locale: const Locale('ar'));
    await tapKey(tester, 'shell.tab.pharmacies');
    await tapKey(tester, 'pharmacies.item.ph-shifa');
    await tapKey(tester, 'pharmacy.visit');
    await tapKey(tester, 'pharmacyVisit.checkIn');
    final tile = find.byKey(const Key('pharmacyVisit.shelf.airvent'));
    expect(directionOf(tester, tile), TextDirection.rtl);
    expect(find.text('المنتجات على الرف'), findsOne);
    await tapKey(tester, 'pharmacyVisit.less.airvent');
    expect(find.textContaining('غير موجود على الرف'), findsOne);
    await closeApp(tester);
  });

  testWidgets('deliveries in Arabic are right-to-left', (tester) async {
    await openApp(tester, locale: const Locale('ar'));
    await tapKey(tester, 'shell.tab.deliveries');
    final progress = find.byKey(const Key('deliveries.progress'));
    expect(directionOf(tester, progress), TextDirection.rtl);
    expect(find.text('تم تسليم 1 من 3'), findsOne);
    expect(find.textContaining('صيدلية الشفاء'), findsWidgets);
    expect(find.text('تسجيل الوصول والتسليم'), findsOne);
    await closeApp(tester);
  });
}
