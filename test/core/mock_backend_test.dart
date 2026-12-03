import 'package:axil_rep_mobile/core/auth/field_role.dart';
import 'package:axil_rep_mobile/core/networking/api_client.dart';
import 'package:axil_rep_mobile/core/networking/mock/mock_backend.dart';
import 'package:axil_rep_mobile/features/auth/data/auth_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockBackend mock;
  late AuthApi api;
  late ApiClient client;

  setUp(() {
    mock = MockBackend(
      latency: Duration.zero,
      clock: () => DateTime.utc(2026, 12, 3),
    );
    client = ApiClient(
      baseUrl: MockBackend.mockBaseUrl,
      httpClient: mock.client,
    );
    api = AuthApi(client);
  });

  test(
    'every demo account signs in by email or phone with its roles',
    () async {
      for (final account in MockBackend.accounts) {
        for (final id in [account.email, account.phone]) {
          final tokens = await api.login(id, MockBackend.demoPassword);
          final me = await api.me(tokens.accessToken);
          expect(me.name, account.name);
          expect(me.roles, account.roles);
        }
      }
    },
  );

  test('roles cover medical, sales, both and a non-field user', () async {
    final roles = MockBackend.accounts
        .map((a) => FieldRole.fromRoleCodes(a.roles))
        .toList();
    expect(roles, [
      [FieldRole.medical],
      [FieldRole.sales],
      [FieldRole.medical, FieldRole.sales],
      <FieldRole>[],
    ]);
  });

  test('wrong password and unknown user are 401, like the real BE', () async {
    await expectLater(
      api.login('medical@demo.test', 'wrong'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
    );
    await expectLater(
      api.login('nobody@demo.test', MockBackend.demoPassword),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
    );
  });

  test('tokens expire 15 minutes and 30 days out', () async {
    final t = await api.login('sales@demo.test', MockBackend.demoPassword);
    expect(t.accessTokenExpiresAt, DateTime.utc(2026, 12, 3, 0, 15));
    expect(t.refreshTokenExpiresAt, DateTime.utc(2027, 1, 2));
  });

  test('a token from an earlier run is still recognised (stateless)', () async {
    final t = await MockBackend(latency: Duration.zero).client.post(
      Uri.parse('https://mock-api.invalid/auth/login'),
      body:
          '{"identifier":"both@demo.test","password":"${MockBackend.demoPassword}"}',
    );
    final access = RegExp('"accessToken":"([^"]+)"')
        .firstMatch(t.body)!
        .group(1)!;
    final me = await api.me(access);
    expect(me.roles, ['medical_rep', 'sales_rep']);
  });

  test('refresh, logout and password endpoints answer like the BE', () async {
    final t = await api.login('medical@demo.test', MockBackend.demoPassword);
    final refreshed = await client.post(
      'auth/refresh',
      body: {'refreshToken': t.refreshToken},
    );
    expect((refreshed! as Map)['accessToken'], isNot(t.accessToken));
    await expectLater(
      client.post('auth/refresh', body: {'refreshToken': 'forged'}),
      throwsA(isA<ApiException>()),
    );
    await api.logout(t.refreshToken);
    expect(
      await client.post(
        'auth/password/reset-request',
        body: {'identifier': 'x'},
      ),
      isNull,
    );
  });

  test('endpoints not mocked yet return 404', () async {
    await expectLater(
      client.get('plans/current'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404)),
    );
  });
}
