import 'package:axil_rep_mobile/core/auth/field_role.dart';
import 'package:axil_rep_mobile/core/auth/session.dart';
import 'package:axil_rep_mobile/features/auth/bloc/auth_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeBackend backend;
  late InMemorySessionStore store;

  setUp(() {
    backend = FakeBackend();
    store = InMemorySessionStore();
  });

  test('sign-in stores the session and picks the field role', () async {
    final cubit = backend.cubit(store);
    await cubit.restore();
    await cubit.signIn('  $testIdentifier ', testPassword);

    final state = cubit.state as AuthSignedIn;
    expect(state.session.activeRole, FieldRole.medical);
    expect(state.session.tokens.refreshToken, 'refresh-1');
    expect(store.saved?.profile.name, 'Test Rep');
  });

  test(
    'wrong password reports invalid credentials and stores nothing',
    () async {
      final cubit = backend.cubit(store);
      await cubit.restore();
      await cubit.signIn(testIdentifier, 'wrong');

      expect(
        (cubit.state as AuthSignedOut).failure,
        AuthFailure.invalidCredentials,
      );
      expect(store.saved, isNull);
    },
  );

  test('rate limit and offline map to their own failures', () async {
    final cubit = backend.cubit(store);
    await cubit.restore();

    backend.loginStatus = 429;
    await cubit.signIn(testIdentifier, testPassword);
    expect((cubit.state as AuthSignedOut).failure, AuthFailure.tooManyAttempts);

    backend
      ..loginStatus = 200
      ..offline = true;
    await cubit.signIn(testIdentifier, testPassword);
    expect((cubit.state as AuthSignedOut).failure, AuthFailure.network);
  });

  test(
    'a user without a field role is refused and the token revoked',
    () async {
      backend.roles = ['district_manager'];
      final cubit = backend.cubit(store);
      await cubit.restore();
      await cubit.signIn(testIdentifier, testPassword);

      expect((cubit.state as AuthSignedOut).failure, AuthFailure.notFieldUser);
      expect(backend.calls, contains('POST /auth/logout'));
      expect(store.saved, isNull);
    },
  );

  test('restore works offline from the stored session', () async {
    final first = backend.cubit(store);
    await first.restore();
    await first.signIn(testIdentifier, testPassword);
    backend
      ..offline = true
      ..calls.clear();

    final relaunched = backend.cubit(store);
    await relaunched.restore();

    expect(relaunched.state, isA<AuthSignedIn>());
    expect(backend.calls, isEmpty);
  });

  test('restore drops a session whose refresh token expired', () async {
    store.saved = Session(
      tokens: AuthTokens(
        accessToken: 'a',
        accessTokenExpiresAt: testNow,
        refreshToken: 'r',
        refreshTokenExpiresAt: testNow.subtract(const Duration(minutes: 1)),
      ),
      profile: const UserProfile(
        id: 'x',
        name: 'Test Rep',
        locale: 'en',
        roles: ['sales_rep'],
        permissions: [],
        scopes: [],
      ),
      activeRole: FieldRole.sales,
    );
    final cubit = backend.cubit(store);
    await cubit.restore();

    expect(cubit.state, isA<AuthSignedOut>());
    expect(store.saved, isNull);
  });

  test('switchRole only switches to a role the user holds', () async {
    backend.roles = ['medical_rep', 'sales_rep'];
    final cubit = backend.cubit(store);
    await cubit.restore();
    await cubit.signIn(testIdentifier, testPassword);

    await cubit.switchRole(FieldRole.sales);
    expect((cubit.state as AuthSignedIn).session.activeRole, FieldRole.sales);
    expect(store.saved?.activeRole, FieldRole.sales);

    backend.roles = ['medical_rep'];
    final single = backend.cubit(InMemorySessionStore());
    await single.restore();
    await single.signIn(testIdentifier, testPassword);
    await single.switchRole(FieldRole.sales);
    expect(
      (single.state as AuthSignedIn).session.activeRole,
      FieldRole.medical,
    );
  });

  test('sign-out clears the device even when offline', () async {
    final cubit = backend.cubit(store);
    await cubit.restore();
    await cubit.signIn(testIdentifier, testPassword);
    backend.offline = true;

    await cubit.signOut();

    expect(cubit.state, isA<AuthSignedOut>());
    expect(store.saved, isNull);
  });
}
