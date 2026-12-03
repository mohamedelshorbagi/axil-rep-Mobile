import 'package:axil_rep_mobile/core/sync/sync_queue.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/mock_world.dart';
import '../../helpers/pump_app.dart';

void main() {
  late MockWorld world;

  Future<void> pumpSignedIn(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    world = MockWorld();
    await world.signIn();
    await pumpFieldApp(
      tester,
      world.auth,
      sync: world.sync,
      locale: locale,
      demoTools: true,
    );
  }

  Future<void> openSyncCentre(WidgetTester tester) async {
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is IconButton && '${w.key}'.contains('sync.status'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    // Drift needs the real event loop, which widget tests only give in
    // runAsync.
    await tester.runAsync(() async {
      await world.sync.close();
      await world.db.close();
    });
  }

  /// Queues a change the way a rep would (demo tools), back on the shell.
  Future<void> addDemoChange(WidgetTester tester) async {
    await openSyncCentre(tester);
    await tester.tap(find.byKey(const Key('sync.demo.add')));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
  }

  testWidgets('the app bar shows synced when nothing is waiting', (
    tester,
  ) async {
    await pumpSignedIn(tester);
    expect(find.byKey(const Key('sync.status.synced')), findsOneWidget);

    await openSyncCentre(tester);
    expect(find.byKey(const Key('sync.allDone')), findsOneWidget);
    expect(find.text('Everything is synced.'), findsWidgets);
    await finish(tester);
  });

  testWidgets('offline changes stay visible and go when back online', (
    tester,
  ) async {
    await pumpSignedIn(tester);
    world.offline = true;
    await openSyncCentre(tester);

    await tester.tap(find.byKey(const Key('sync.demo.add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sync.demo.add')));
    await tester.pumpAndSettle();

    expect(find.text('2 changes waiting to send'), findsOneWidget);
    expect(find.byKey(const Key('sync.problem')), findsOneWidget);
    expect(find.textContaining('No connection'), findsOneWidget);
    expect(find.textContaining('Waiting to send'), findsNWidgets(2));
    expect(find.text('1 failed attempt'), findsOneWidget);

    world.offline = false;
    await tester.tap(find.byKey(const Key('sync.now')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sync.allDone')), findsOneWidget);
    expect(find.byKey(const Key('sync.problem')), findsNothing);
    await finish(tester);
  });

  testWidgets('a conflict shows both versions; keep mine sends mine', (
    tester,
  ) async {
    await pumpSignedIn(tester);
    await openSyncCentre(tester);

    await tester.tap(find.byKey(const Key('sync.demo.conflict')));
    await tester.pumpAndSettle();

    final op = world.sync.state.operations.single;
    expect(op.status, OperationStatus.conflict);
    expect(find.text('1 change needs your review'), findsOneWidget);
    expect(find.text('Your version'), findsOneWidget);
    expect(find.text('Server version'), findsOneWidget);
    expect(find.textContaining('district manager'), findsOneWidget);

    await tester.tap(find.byKey(Key('sync.keepMine.${op.clientId}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sync.allDone')), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a conflict can be dropped for the server version', (
    tester,
  ) async {
    await pumpSignedIn(tester);
    await openSyncCentre(tester);
    await tester.tap(find.byKey(const Key('sync.demo.conflict')));
    await tester.pumpAndSettle();
    final id = world.sync.state.operations.single.clientId;

    await tester.ensureVisible(find.byKey(Key('sync.useServer.$id')));
    await tester.tap(find.byKey(Key('sync.useServer.$id')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sync.allDone')), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a rejection shows the reason and can be discarded', (
    tester,
  ) async {
    await pumpSignedIn(tester);
    await openSyncCentre(tester);
    await tester.tap(find.byKey(const Key('sync.demo.reject')));
    await tester.pumpAndSettle();

    final id = world.sync.state.operations.single.clientId;
    expect(
      find.text('Refused by the server', findRichText: true),
      findsNothing,
    );
    expect(find.textContaining('Refused by the server'), findsOneWidget);
    expect(find.textContaining('this record is closed'), findsOneWidget);

    await tester.ensureVisible(find.byKey(Key('sync.discard.$id')));
    await tester.tap(find.byKey(Key('sync.discard.$id')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sync.allDone')), findsOneWidget);
    await finish(tester);
  });

  testWidgets('the indicator counts waiting changes', (tester) async {
    await pumpSignedIn(tester);
    world.offline = true;
    await addDemoChange(tester);

    expect(find.byKey(const Key('sync.status.offline')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('sync.status.offline')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    await finish(tester);
  });

  testWidgets('sign out warns about unsent changes and wipes them', (
    tester,
  ) async {
    await pumpSignedIn(tester);
    world.offline = true;
    await addDemoChange(tester);

    await tester.tap(find.byKey(const Key('shell.tab.more')));
    await tester.pumpAndSettle();
    expect(find.text('1 change waiting to send'), findsOneWidget);
    await tester.tap(find.byKey(const Key('more.signOut')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('more.signOut.unsyncedWarning')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('more.signOut.confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('signIn.submit')), findsOneWidget);
    expect(await tester.runAsync(() => SyncQueue(world.db).pending()), isEmpty);
    await finish(tester);
  });

  testWidgets('sign out without unsent changes shows no warning', (
    tester,
  ) async {
    await pumpSignedIn(tester);
    await tester.tap(find.byKey(const Key('shell.tab.more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('more.signOut')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('more.signOut.unsyncedWarning')), findsNothing);
    await finish(tester);
  });

  testWidgets('sync centre in Arabic is right-to-left', (tester) async {
    await pumpSignedIn(tester, locale: const Locale('ar'));
    world.offline = true;
    await addDemoChange(tester);
    await openSyncCentre(tester);

    expect(find.text('مركز المزامنة'), findsOneWidget);
    expect(find.text('تغيير واحد في انتظار الإرسال'), findsOneWidget);
    expect(find.text('زامن الآن'), findsOneWidget);
    expect(
      directionOf(tester, find.byKey(const Key('sync.now'))),
      TextDirection.rtl,
    );
    await finish(tester);
  });
}
