import 'package:axil_rep_mobile/features/auth/bloc/auth_cubit.dart';
import 'package:axil_rep_mobile/shared/widgets/field_tab_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeBackend backend;
  late InMemorySessionStore store;

  setUp(() => store = InMemorySessionStore());

  Future<AuthCubit> signedIn(
    WidgetTester tester,
    List<String> roles, {
    Locale locale = const Locale('en'),
  }) async {
    backend = FakeBackend(roles: roles);
    final cubit = backend.cubit(store);
    await cubit.restore();
    await cubit.signIn(testIdentifier, testPassword);
    await pumpFieldApp(tester, cubit, locale: locale);
    return cubit;
  }

  List<String> tabNames(WidgetTester tester) => [
    for (final t in tester.widget<FieldTabBar>(find.byType(FieldTabBar)).tabs)
      (t.key as ValueKey<String>).value.replaceFirst('shell.tab.', ''),
  ];

  testWidgets('medical rep gets the medical tabs', (tester) async {
    await signedIn(tester, ['medical_rep']);
    expect(tabNames(tester), ['today', 'plan', 'doctors', 'samples', 'more']);
  });

  testWidgets('sales rep gets the sales tabs', (tester) async {
    await signedIn(tester, ['sales_rep']);
    expect(tabNames(tester), [
      'today',
      'pharmacies',
      'deliveries',
      'returns',
      'more',
    ]);
  });

  testWidgets('role switch is offered only to users with both roles', (
    tester,
  ) async {
    await signedIn(tester, ['sales_rep']);
    await tester.tap(find.byKey(const Key('shell.tab.more')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('more.roleSwitch')), findsNothing);
  });

  testWidgets('switching role swaps the tabs and returns to Today', (
    tester,
  ) async {
    await signedIn(tester, ['medical_rep', 'sales_rep']);
    await tester.tap(find.byKey(const Key('shell.tab.more')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sales rep'));
    await tester.pumpAndSettle();

    expect(tabNames(tester), [
      'today',
      'pharmacies',
      'deliveries',
      'returns',
      'more',
    ]);
    expect(find.text('Today'), findsWidgets);
  });

  testWidgets('Arabic shell is right-to-left with Arabic tab labels', (
    tester,
  ) async {
    await signedIn(tester, ['sales_rep'], locale: const Locale('ar'));
    expect(find.text('التوصيلات'), findsOneWidget);
    expect(directionOf(tester, find.text('التوصيلات')), TextDirection.rtl);
  });

  testWidgets('sign out asks first, then clears the session', (tester) async {
    final cubit = await signedIn(tester, ['medical_rep']);
    await tester.tap(find.byKey(const Key('shell.tab.more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('more.signOut')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('more.signOut.confirm')));
    await tester.pumpAndSettle();

    expect(cubit.state, isA<AuthSignedOut>());
    expect(store.saved, isNull);
    expect(find.byKey(const Key('signIn.submit')), findsOneWidget);
  });
}
