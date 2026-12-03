import 'dart:convert';

import 'package:axil_rep_mobile/core/auth/session.dart';
import 'package:axil_rep_mobile/core/auth/session_store.dart';
import 'package:axil_rep_mobile/core/networking/api_client.dart';
import 'package:axil_rep_mobile/features/auth/bloc/auth_cubit.dart';
import 'package:axil_rep_mobile/features/auth/data/auth_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Clearly fake test data; no real people or credentials.
const testIdentifier = 'rep@example.test';
const testPassword = 'not-a-real-password';
final testNow = DateTime.utc(2026, 12, 3, 9);

class InMemorySessionStore implements SessionStore {
  Session? saved;

  @override
  Future<Session?> read() async => saved;

  @override
  Future<void> write(Session session) async => saved = session;

  @override
  Future<void> clear() async => saved = null;
}

/// Answers the BE auth endpoints the way axil-rep-BE AXILR-42 does.
class FakeBackend {
  FakeBackend({this.roles = const ['medical_rep']});

  List<String> roles;
  bool offline = false;
  int loginStatus = 200;
  final List<String> calls = [];

  late final http.Client client = MockClient((request) async {
    calls.add('${request.method} ${request.url.path}');
    if (offline) throw http.ClientException('offline');
    switch (request.url.path) {
      case '/auth/login':
        if (loginStatus != 200) return http.Response('', loginStatus);
        final body = jsonDecode(request.body) as Map<String, Object?>;
        if (body['identifier'] != testIdentifier ||
            body['password'] != testPassword) {
          return http.Response('', 401);
        }
        return _json(tokensJson());
      case '/me':
        if (request.headers['Authorization'] != 'Bearer access-1') {
          return http.Response('', 401);
        }
        return _json({
          'id': '00000000-0000-0000-0000-000000000044',
          'name': 'Test Rep',
          'locale': 'en',
          'roles': roles,
          'permissions': <String>[],
          'scopes': ['global'],
        });
      case '/auth/logout':
        return http.Response('', 204);
    }
    return http.Response('', 404);
  });

  AuthApi get api => AuthApi(
    ApiClient(
      baseUrl: Uri.parse('https://api.example.test/'),
      httpClient: client,
    ),
  );

  AuthCubit cubit(SessionStore store) =>
      AuthCubit(api: api, store: store, clock: () => testNow);

  static Map<String, Object?> tokensJson() => {
    'accessToken': 'access-1',
    'accessTokenExpiresAt': testNow
        .add(const Duration(minutes: 15))
        .toIso8601String(),
    'refreshToken': 'refresh-1',
    'refreshTokenExpiresAt': testNow
        .add(const Duration(days: 30))
        .toIso8601String(),
  };

  static http.Response _json(Object body) => http.Response(
    jsonEncode(body),
    200,
    headers: {'content-type': 'application/json'},
  );
}
