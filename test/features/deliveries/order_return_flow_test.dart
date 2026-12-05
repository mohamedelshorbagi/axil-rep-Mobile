import 'dart:convert';

import 'package:axil_rep_mobile/core/camera/photo_capture.dart';
import 'package:axil_rep_mobile/features/deliveries/data/order_models.dart';
import 'package:axil_rep_mobile/features/deliveries/sales_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mock_world.dart';
import '../../helpers/pump_app.dart';

/// Orders on behalf of a pharmacy and expired-stock returns (AXILR-133)
/// end to end against the in-app mock BE, offline then synced.
void main() {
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
        location: FakeLocationService(),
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

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(world.db.close);
  }

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    if (target.evaluate().isNotEmpty) return;
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: find.byType(Scrollable).last,
    );
  }

  Future<void> openPharmacy(WidgetTester tester, String id) async {
    await tapKey(tester, 'shell.tab.pharmacies');
    await tapKey(tester, 'pharmacies.item.$id');
  }

  testWidgets('an order on behalf placed offline is queued without prices, '
      'then priced by the BE', (tester) async {
    await openApp(tester);
    await openPharmacy(tester, 'ph-shifa');
    await scrollTo(tester, find.byKey(const Key('pharmacy.noOrders')));
    expect(find.byKey(const Key('pharmacy.noOrders')), findsOne);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 3000));
    await settle(tester);
    world.offline = true;

    await tapKey(tester, 'pharmacy.order');
    expect(find.text('Order on behalf'), findsOne);
    final send = find.byKey(const Key('order.send'));
    expect(tester.widget<FilledButton>(send).onPressed, isNull);

    for (var i = 0; i < 3; i++) {
      await tapKey(tester, 'order.more.cardiora');
    }
    await tapKey(tester, 'order.less.cardiora');
    expect(
      tester.widget<Text>(find.byKey(const Key('order.qty.cardiora'))).data,
      '2',
    );
    // A large quantity is typed.
    await tapKey(tester, 'order.qty.airvent');
    await tester.enterText(find.byKey(const Key('order.qtyField')), '10');
    await tapKey(tester, 'order.qtyOk');
    // 240 × 2 × 0.95 + 130 × 10 × 0.95, before the cash discount.
    expect(find.text('EGP 1,691'), findsOne);
    await tester.scrollUntilVisible(
      find.byKey(const Key('order.pay')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Credit'));
    await settle(tester);

    await tapKey(tester, 'order.send');
    expect(
      find.text('Order sent to tele sales. It syncs when you have signal.'),
      findsOne,
    );
    final (kind, order) = pending().single;
    expect(kind, OrderOps.orderCreate);
    expect(order['pharmacyId'], 'ph-shifa');
    expect(order['onBehalf'], isTrue);
    expect(order['pay'], 'credit');
    expect(order['lines'], [
      {'productId': 'cardiora', 'qty': 2},
      {'productId': 'airvent', 'qty': 10},
    ]);
    expect(
      order.keys.where((k) => k.contains('total') || k.contains('price')),
      isEmpty,
      reason: 'the BE prices every order',
    );
    final id = order['id']! as String;
    await scrollTo(tester, find.text('Waiting to send'));
    expect(find.text('Waiting to send'), findsOne);
    expect(find.byKey(Key('order.item.$id.pending')), findsOne);

    world.offline = false;
    world.sync.syncNow().ignore();
    await settle(tester);
    expect(pending(), isEmpty);
    expect(find.text('Order #10490'), findsOne);
    expect(find.textContaining('12 packs · Credit · EGP 1,691'), findsOne);
    expect(
      find.descendant(
        of: find.byKey(Key('order.item.$id.status')),
        matching: find.text('Requested'),
      ),
      findsOne,
    );
    await closeApp(tester);
  });

  testWidgets('Returns tab: earlier returns with their outcome, and a new '
      'return checked, queued offline and sent', (tester) async {
    camera.next = const PhotoDenied();
    await openApp(tester);
    await tapKey(tester, 'shell.tab.returns');
    expect(find.textContaining('R-204 · Gastrimed × 8'), findsOne);
    expect(find.textContaining('Replacement on the next delivery'), findsOne);
    expect(find.textContaining('Not expired yet'), findsOne);
    expect(
      find.descendant(
        of: find.byKey(const Key('return.item.ret-demo-2.status')),
        matching: find.text('Rejected'),
      ),
      findsOne,
    );
    world.offline = true;

    await tapKey(tester, 'returns.new');
    await tapKey(tester, 'returns.pick.ph-misr');
    expect(find.text('Expired-stock return'), findsOne);
    await tapKey(tester, 'return.send');
    expect(find.text('Choose the product'), findsOne);
    expect(find.text('Enter 1 to 9999 packs'), findsOne);
    expect(find.text('Choose the expiry month'), findsOne);
    expect(find.text('Enter the batch number'), findsOne);
    expect(pending(), isEmpty);

    await tapKey(tester, 'return.product');
    await tester.tap(find.text('Glucanet XR').last);
    await settle(tester);
    await tester.enterText(find.byKey(const Key('return.qty')), '6');
    final expiry = DateTime.now();
    final month = '${expiry.year}-${expiry.month.toString().padLeft(2, '0')}';
    await tapKey(tester, 'return.expiry');
    // The open menu wraps the item; the tap still reaches it.
    await tester.tap(
      find.byKey(Key('return.expiry.$month')).last,
      warnIfMissed: false,
    );
    await settle(tester);
    await tester.enterText(find.byKey(const Key('return.batch')), 'GX-2512');
    await tapKey(tester, 'return.photo');
    expect(find.byKey(const Key('return.cameraDenied')), findsOne);

    await tapKey(tester, 'return.send');
    expect(
      find.text('Return sent for approval. It syncs when you have signal.'),
      findsOne,
    );
    final (kind, payload) = pending().single;
    expect(kind, OrderOps.returnCreate);
    expect(payload['pharmacyId'], 'ph-misr');
    expect(payload['productId'], 'glucxr');
    expect(payload['qty'], 6);
    expect(payload['expiry'], month);
    expect(payload['batch'], 'GX-2512');
    expect(payload.containsKey('photo'), isFalse, reason: 'optional');
    final id = payload['id']! as String;
    expect(find.byKey(Key('return.item.$id.pending')), findsOne);

    world.offline = false;
    world.sync.syncNow().ignore();
    await settle(tester);
    expect(pending(), isEmpty);
    expect(
      find.descendant(
        of: find.byKey(Key('return.item.$id.status')),
        matching: find.text('Waiting for approval'),
      ),
      findsOne,
    );
    await closeApp(tester);
  });

  testWidgets('a return from the pharmacy page carries the photo of the '
      'packs', (tester) async {
    await openApp(tester);
    await openPharmacy(tester, 'ph-hikma');
    world.offline = true;
    await tapKey(tester, 'pharmacy.return');
    await tapKey(tester, 'return.product');
    await tester.tap(find.text('Airvent').last);
    await settle(tester);
    await tester.enterText(find.byKey(const Key('return.qty')), '2');
    final now = DateTime.now();
    final month = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    await tapKey(tester, 'return.expiry');
    // The open menu wraps the item; the tap still reaches it.
    await tester.tap(
      find.byKey(Key('return.expiry.$month')).last,
      warnIfMissed: false,
    );
    await settle(tester);
    await tester.enterText(find.byKey(const Key('return.batch')), 'AV-1');
    await tapKey(tester, 'return.photo');
    expect(camera.opened, 1);
    expect(find.byKey(const Key('return.photoPreview')), findsOne);
    await tapKey(tester, 'return.send');

    final payload = pending().single.$2;
    expect(payload['photo'], base64Encode([9, 8, 7, 6]));
    expect(payload['mime'], 'image/jpeg');
    await scrollTo(tester, find.textContaining('Airvent × 2'));
    expect(find.byKey(const Key('pharmacy.noReturns')), findsNothing);
    expect(find.textContaining('Airvent × 2'), findsOne);
    await closeApp(tester);
  });

  testWidgets('returns and the order screen in Arabic are right-to-left', (
    tester,
  ) async {
    await openApp(tester, locale: const Locale('ar'));
    await tapKey(tester, 'shell.tab.returns');
    final item = find.byKey(const Key('return.item.ret-demo-1'));
    expect(directionOf(tester, item), TextDirection.rtl);
    expect(find.text('معتمد'), findsOne);
    expect(find.textContaining('البديل في التوصيل القادم'), findsOne);

    await openPharmacy(tester, 'ph-nour');
    await tapKey(tester, 'pharmacy.order');
    expect(find.text('طلب نيابة عن الصيدلية'), findsOne);
    expect(find.text('الإجمالي التقديري قبل الخصم النقدي'), findsOne);
    await closeApp(tester);
  });
}
