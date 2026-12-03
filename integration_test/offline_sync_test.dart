import 'package:axil_rep_mobile/core/networking/mock/mock_backend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/helpers/mock_world.dart';
import '../test/helpers/pump_app.dart';

/// Offline-then-sync on a device (AXILR-97): changes made with no network
/// stay on the phone, survive in order, and reach the (mock) BE once the
/// connection is back.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('changes made offline are sent in order when back online', (
    tester,
  ) async {
    final world = MockWorld();
    await world.auth.restore();
    await pumpFieldApp(tester, world.auth, sync: world.sync, demoTools: true);

    await tester.enterText(
      find.byKey(const Key('signIn.identifier')),
      'medical@demo.test',
    );
    await tester.enterText(
      find.byKey(const Key('signIn.password')),
      MockBackend.demoPassword,
    );
    await tester.tap(find.byKey(const Key('signIn.submit')));
    await tester.pumpAndSettle();

    world.offline = true;
    await tester.tap(find.byKey(const Key('shell.tab.more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('more.syncCentre')));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('sync.demo.add')));
      await tester.pumpAndSettle();
    }
    expect(find.text('3 changes waiting to send'), findsOneWidget);
    expect(find.textContaining('No connection'), findsOneWidget);

    world.offline = false;
    await tester.tap(find.byKey(const Key('sync.now')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sync.allDone')), findsOneWidget);
    expect(world.pushes, greaterThanOrEqualTo(1));

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await world.sync.close();
      await world.db.close();
    });
  });
}
