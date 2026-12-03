import 'package:axil_rep_mobile/features/auth/bloc/auth_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeBackend backend;
  late InMemorySessionStore store;

  setUp(() {
    backend = FakeBackend();
    store = InMemorySessionStore();
  });

  Future<AuthCubit> signedOut(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    final cubit = backend.cubit(store);
    await cubit.restore();
    await pumpFieldApp(tester, cubit, locale: locale);
    return cubit;
  }

  testWidgets('empty fields are rejected before calling the BE', (
    tester,
  ) async {
    await signedOut(tester);
    await tester.tap(find.byKey(const Key('signIn.submit')));
    await tester.pumpAndSettle();

    expect(find.text('Required'), findsNWidgets(2));
    expect(backend.calls, isEmpty);
  });

  testWidgets('wrong password shows the error in English', (tester) async {
    await signedOut(tester);
    await tester.enterText(
      find.byKey(const Key('signIn.identifier')),
      testIdentifier,
    );
    await tester.enterText(find.byKey(const Key('signIn.password')), 'wrong');
    await tester.tap(find.byKey(const Key('signIn.submit')));
    await tester.pumpAndSettle();

    expect(
      find.text('Wrong email, mobile number or password.'),
      findsOneWidget,
    );
  });

  testWidgets('Arabic sign-in is right-to-left and shows Arabic errors', (
    tester,
  ) async {
    backend.offline = true;
    await signedOut(tester, locale: const Locale('ar'));

    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(directionOf(tester, find.text('تسجيل الدخول')), TextDirection.rtl);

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

    expect(
      find.text('لا يوجد اتصال بالخادم. تحقق من الإنترنت وحاول مرة أخرى.'),
      findsOneWidget,
    );
  });

  testWidgets('correct credentials open the shell', (tester) async {
    await signedOut(tester);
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

    expect(find.byKey(const Key('shell.tabs')), findsOneWidget);
  });
}
