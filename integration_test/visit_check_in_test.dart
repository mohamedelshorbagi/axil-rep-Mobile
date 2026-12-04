import 'package:axil_rep_mobile/core/location/location_service.dart';
import 'package:axil_rep_mobile/features/visits/visit_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/helpers/fakes.dart';
import '../test/helpers/mock_world.dart';
import '../test/helpers/pump_app.dart';

/// Visit check-in and offline-then-sync on a device (AXILR-82): a visit
/// checked in and finished with no network stays on the phone and reaches
/// the (mock) BE once the connection is back. Location comes from the demo
/// spot so the test does not depend on where the device is.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a visit done offline is checked in, kept and sent later', (
    tester,
  ) async {
    final world = MockWorld();
    await world.signIn();
    await pumpFieldApp(
      tester,
      world.auth,
      sync: world.sync,
      demoTools: true,
      visits: VisitServices(
        repository: world.visits,
        location: const DemoLocationService(),
        recorder: FakeVoiceRecorder.new,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0 of 5 visits done'), findsOneWidget);

    world.offline = true;
    await tester.tap(find.byKey(const Key('today.start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('visit.checkIn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('visit.checkedIn')), findsOneWidget);
    // A doctor visit needs a product presented and rated (AXILR-136).
    for (final key in ['visit.product.cardiora', 'visit.rating.cardiora.4']) {
      await tester.scrollUntilVisible(
        find.byKey(Key(key)),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('visit.finish')));
    await tester.pumpAndSettle();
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
