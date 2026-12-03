import 'package:axil_rep_mobile/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/helpers/fakes.dart';

/// Sign in, relaunch offline, sign out: the AXILR-44 acceptance path on a
/// device, against a fake BE so it needs no server.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('session survives a relaunch offline and sign-out clears it', (
    tester,
  ) async {
    final backend = FakeBackend(roles: ['sales_rep']);
    final store = InMemorySessionStore();

    final db = testDatabase();
    final first = backend.cubit(store);
    await first.restore();
    await tester.pumpWidget(
      FieldApp(
        authCubit: first,
        syncCubit: testSyncCubit(first, db: db),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('signIn.identifier')),
      testIdentifier,
    );
    await tester.enterText(
      find.byKey(const Key('signIn.password')),
      testPassword,
    );
    await tester.tap(find.byKey(const Key('signIn.submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shell.tab.deliveries')), findsOneWidget);

    // Relaunch with no network: the stored session is enough.
    backend.offline = true;
    final relaunched = backend.cubit(store);
    await relaunched.restore();
    await tester.pumpWidget(
      FieldApp(
        key: UniqueKey(),
        authCubit: relaunched,
        syncCubit: testSyncCubit(relaunched, db: db),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shell.tab.deliveries')), findsOneWidget);

    await tester.tap(find.byKey(const Key('shell.tab.more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('more.signOut')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('more.signOut.confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('signIn.submit')), findsOneWidget);
    expect(store.saved, isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
}
