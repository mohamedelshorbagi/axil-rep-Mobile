import 'package:axil_rep_mobile/core/location/location_service.dart';
import 'package:axil_rep_mobile/features/deliveries/sales_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/helpers/fakes.dart';
import '../test/helpers/mock_world.dart';
import '../test/helpers/pump_app.dart';

/// Order on behalf offline-then-sync on a device (AXILR-133): an order
/// placed for a pharmacy without signal stays on the phone and reaches the
/// (mock) BE once the connection is back, where it gets its number.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('an order on behalf placed offline is kept and sent later', (
    tester,
  ) async {
    final world = MockWorld();
    await world.signIn('sales');
    await pumpFieldApp(
      tester,
      world.auth,
      sync: world.sync,
      demoTools: true,
      sales: SalesServices(
        repository: world.sales,
        location: const DemoLocationService(),
        camera: FakePhotoCapture(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shell.tab.pharmacies')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pharmacies.item.ph-shifa')));
    await tester.pumpAndSettle();

    world.offline = true;
    for (final key in [
      'pharmacy.order',
      'order.more.cardiora',
      'order.more.cardiora',
      'order.send',
    ]) {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }
    expect(world.sync.state.operations, hasLength(1));

    world.offline = false;
    await world.sync.syncNow();
    await tester.pumpAndSettle();
    expect(world.sync.state.operations, isEmpty);
    await tester.scrollUntilVisible(
      find.text('Order #10490'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Order #10490'), findsOne);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await world.sync.close();
      await world.db.close();
    });
  });
}
