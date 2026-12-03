import 'package:axil_rep_mobile/core/auth/field_role.dart';
import 'package:axil_rep_mobile/core/auth/session.dart';
import 'package:axil_rep_mobile/core/networking/api_client.dart';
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

  test('sign-out marks the device for wiping', () async {
    final cubit = backend.cubit(store);
    await cubit.restore();
    await cubit.signIn(testIdentifier, testPassword);
    await cubit.signOut();
    expect((cubit.state as AuthSignedOut).wipeDevice, isTrue);
  });

  group('access token', () {
    Future<AuthCubit> signedIn({Duration later = Duration.zero}) async {
      var now = testNow;
      final cubit = AuthCubit(api: backend.api, store: store, clock: () => now);
      await cubit.restore();
      await cubit.signIn(testIdentifier, testPassword);
      now = testNow.add(later);
      return cubit;
    }

    test('a fresh token is used as it is', () async {
      final cubit = await signedIn();
      expect(await cubit.accessToken(), 'access-1');
      expect(backend.refreshCalls, 0);
    });

    test('a token about to expire is refreshed and stored', () async {
      final cubit = await signedIn(later: const Duration(minutes: 15));
      expect(await cubit.accessToken(), 'access-2');
      expect(backend.refreshCalls, 1);
      expect(store.saved?.tokens.refreshToken, 'refresh-2');
      expect(
        (cubit.state as AuthSignedIn).session.tokens.accessToken,
        'access-2',
      );
    });

    test('a refused token is refreshed once for concurrent callers', () async {
      final cubit = await signedIn();
      final tokens = await Future.wait([
        cubit.accessToken(forceRefresh: true),
        cubit.accessToken(forceRefresh: true),
      ]);
      expect(tokens, ['access-2', 'access-2']);
      expect(backend.refreshCalls, 1);
    });

    test('a refused refresh token ends the session but keeps the rep '
        'signed in on the device', () async {
      final cubit = await signedIn();
      backend.refreshStatus = 401;
      await expectLater(
        cubit.accessToken(forceRefresh: true),
        throwsA(isA<SessionExpiredException>()),
      );
      expect(cubit.state, isA<AuthSignedIn>());
    });

    test('offline refresh fails with a network error, not an ended '
        'session', () async {
      final cubit = await signedIn();
      backend.offline = true;
      await expectLater(
        cubit.accessToken(forceRefresh: true),
        throwsA(isA<NetworkException>()),
      );
    });

    test('sign in again keeps local data', () async {
      final cubit = await signedIn();
      await cubit.signInAgain();
      final state = cubit.state as AuthSignedOut;
      expect(state.wipeDevice, isFalse);
      expect(store.saved, isNull);
    });

    test('no token without a session', () async {
      final cubit = backend.cubit(store);
      await cubit.restore();
      await expectLater(
        cubit.accessToken(),
        throwsA(isA<SessionExpiredException>()),
      );
    });
  });
}
