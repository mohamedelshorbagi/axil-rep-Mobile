import 'package:axil_rep_mobile/core/location/location_service.dart';
import 'package:axil_rep_mobile/features/deliveries/sales_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/helpers/fakes.dart';
import '../test/helpers/mock_world.dart';
import '../test/helpers/pump_app.dart';

/// Delivery check-in and offline-then-sync on a device (AXILR-107): a
/// delivery checked in and confirmed with its photo while offline stays on
/// the phone and reaches the (mock) BE once the connection is back.
/// Location comes from the demo spot and the camera is faked, so the test
/// does not depend on where the device is or on someone pressing the
/// shutter.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a delivery done offline is checked in, kept and sent later', (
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
    await tester.tap(find.byKey(const Key('shell.tab.deliveries')));
    await tester.pumpAndSettle();
    expect(find.text('1 of 3 delivered'), findsOneWidget);

    world.offline = true;
    for (final key in [
      'deliveries.deliver.10479',
      'delivery.checkIn',
      'delivery.photo',
      'delivery.confirm',
    ]) {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }
    expect(world.sync.state.operations, hasLength(2));

    world.offline = false;
    await world.sync.syncNow();
    await tester.pumpAndSettle();
    expect(world.sync.state.operations, isEmpty);
    expect(world.pushes, greaterThanOrEqualTo(1));

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await world.sync.close();
      await world.db.close();
    });
  });
}
