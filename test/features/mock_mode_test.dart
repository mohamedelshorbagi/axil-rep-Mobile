import 'package:axil_rep_mobile/app.dart';
import 'package:axil_rep_mobile/core/networking/api_client.dart';
import 'package:axil_rep_mobile/core/networking/mock/mock_backend.dart';
import 'package:axil_rep_mobile/features/auth/bloc/auth_cubit.dart';
import 'package:axil_rep_mobile/features/auth/data/auth_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';

String bannerMessage(WidgetTester tester) =>
    tester.widget<Banner>(find.byKey(const Key('app.mockBanner'))).message;

void main() {
  Future<AuthCubit> pumpMockApp(WidgetTester tester, Locale locale) async {
    final backend = MockBackend(latency: Duration.zero);
    final api = AuthApi(
      ApiClient(baseUrl: MockBackend.mockBaseUrl, httpClient: backend.client),
    );
    final cubit = AuthCubit(api: api, store: InMemorySessionStore());
    await cubit.restore();
    await tester.pumpWidget(
      FieldApp(
        authCubit: cubit,
        syncCubit: testSyncCubit(cubit, client: backend.client),
        locale: locale,
        showMockBanner: true,
      ),
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  testWidgets('demo sales account signs in end to end on the mock', (
    tester,
  ) async {
    await pumpMockApp(tester, const Locale('en'));
    expect(bannerMessage(tester), 'Demo data');

    await tester.enterText(
      find.byKey(const Key('signIn.identifier')),
      'sales@demo.test',
    );
    await tester.enterText(
      find.byKey(const Key('signIn.password')),
      MockBackend.demoPassword,
    );
    await tester.tap(find.byKey(const Key('signIn.submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('shell.tab.deliveries')), findsOneWidget);
  });

  testWidgets('demo banner is translated in Arabic', (tester) async {
    await pumpMockApp(tester, const Locale('ar'));
    expect(bannerMessage(tester), 'بيانات تجريبية');
  });

  testWidgets('no banner when the real BE is used', (tester) async {
    final cubit = FakeBackend().cubit(InMemorySessionStore());
    await cubit.restore();
    await tester.pumpWidget(
      FieldApp(
        authCubit: cubit,
        syncCubit: testSyncCubit(cubit),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app.mockBanner')), findsNothing);
  });
}
