import 'package:axil_rep_mobile/core/config/branding_cubit.dart';
import 'package:axil_rep_mobile/core/config/settings_store.dart';
import 'package:axil_rep_mobile/features/auth/bloc/auth_cubit.dart';
import 'package:axil_rep_mobile/core/theme/field_palette.dart';
import 'package:axil_rep_mobile/shared/widgets/field_tab_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

void main() {
  late InMemorySessionStore sessions;
  late InMemorySettingsStore settings;

  setUp(() {
    sessions = InMemorySessionStore();
    settings = InMemorySettingsStore();
  });

  Future<BrandingCubit> branding({Map<String, bool> modules = const {}}) async {
    final cubit = BrandingCubit(
      api: configApi(testConfigJson(modules: modules)),
      store: settings,
    );
    await cubit.load();
    return cubit;
  }

  Future<AuthCubit> signedOut() async {
    final cubit = FakeBackend().cubit(sessions);
    await cubit.restore();
    return cubit;
  }

  Future<AuthCubit> signedIn(List<String> roles) async {
    final cubit = FakeBackend(roles: roles).cubit(sessions);
    await cubit.restore();
    await cubit.signIn(testIdentifier, testPassword);
    return cubit;
  }

  // The brand colour drives the palette's primary action colour (AXILR-167).
  Color primaryOf(WidgetTester tester) =>
      tester.element(find.byType(FieldTabBar)).palette.pri;

  Color seeded(int rgb) => Color(0xFF000000 | rgb);

  testWidgets('sign-in shows the company name from the config', (tester) async {
    await pumpFieldApp(tester, await signedOut(), branding: await branding());
    expect(find.text('Test Company'), findsOneWidget);
  });

  testWidgets('Arabic sign-in shows the Arabic name, right-to-left', (
    tester,
  ) async {
    await pumpFieldApp(
      tester,
      await signedOut(),
      branding: await branding(),
      locale: const Locale('ar'),
    );
    final name = find.byKey(const Key('signIn.companyName'));
    expect(tester.widget<Text>(name).data, 'شركة الاختبار');
    expect(directionOf(tester, name), TextDirection.rtl);
  });

  testWidgets('without a config the app is unbranded', (tester) async {
    await pumpFieldApp(tester, await signedOut());
    expect(find.byKey(const Key('signIn.companyName')), findsNothing);
  });

  testWidgets('the colours follow the active role', (tester) async {
    await pumpFieldApp(
      tester,
      await signedIn(['medical_rep', 'sales_rep']),
      branding: await branding(),
    );
    expect(primaryOf(tester), seeded(0x1565C0));

    await tester.tap(find.byKey(const Key('shell.tab.more')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sales rep'));
    await tester.pumpAndSettle();
    expect(primaryOf(tester), seeded(0x2E7D32));
  });

  testWidgets('a module switched off removes its tab', (tester) async {
    await pumpFieldApp(
      tester,
      await signedIn(['medical_rep']),
      branding: await branding(modules: {'samples': false}),
    );
    expect(find.byKey(const Key('shell.tab.samples')), findsNothing);
    expect(find.byKey(const Key('shell.tab.plan')), findsOneWidget);
  });

  testWidgets('choosing Arabic in More switches the app to RTL and back', (
    tester,
  ) async {
    final brand = await branding();
    await pumpFieldApp(
      tester,
      await signedIn(['medical_rep']),
      branding: brand,
      locale: null,
    );
    await tester.tap(find.byKey(const Key('shell.tab.more')));
    await tester.pumpAndSettle();
    expect(directionOf(tester, find.text('More')), TextDirection.ltr);

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('المزيد'), findsWidgets);
    expect(directionOf(tester, find.text('اللغة')), TextDirection.rtl);
    expect(settings.values[BrandingCubit.languageKey], 'ar');

    await tester.tap(find.text('إعداد الهاتف'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(settings.values.containsKey(BrandingCubit.languageKey), isFalse);
  });
}
