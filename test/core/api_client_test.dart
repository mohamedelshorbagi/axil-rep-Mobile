import 'dart:async';

import 'package:axil_rep_mobile/core/config/app_config.dart';
import 'package:axil_rep_mobile/core/networking/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'keeps a base path prefix and sends JSON with the bearer token',
    () async {
      late http.Request seen;
      final client = ApiClient(
        baseUrl: AppConfig.normaliseBaseUrl(
          Uri.parse('https://api.example.test/v1'),
        ),
        httpClient: MockClient((r) async {
          seen = r;
          return http.Response('{"ok":true}', 200);
        }),
      );

      final body = await client.post(
        'auth/login',
        body: {'a': 1},
        accessToken: 't',
      );

      expect(seen.url.toString(), 'https://api.example.test/v1/auth/login');
      expect(seen.headers['Authorization'], 'Bearer t');
      expect(seen.headers['Content-Type'], startsWith('application/json'));
      expect(seen.body, '{"a":1}');
      expect(body, {'ok': true});
    },
  );

  test('non-2xx becomes ApiException with the status', () async {
    final client = ApiClient(
      baseUrl: Uri.parse('https://api.example.test/'),
      httpClient: MockClient((_) async => http.Response('', 429)),
    );
    expect(
      () => client.get('me'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.isRateLimited,
          'rate limited',
          true,
        ),
      ),
    );
  });

  test('connection failure and timeout become NetworkException', () async {
    final offline = ApiClient(
      baseUrl: Uri.parse('https://api.example.test/'),
      httpClient: MockClient((_) async => throw http.ClientException('down')),
    );
    await expectLater(offline.get('me'), throwsA(isA<NetworkException>()));

    final slow = ApiClient(
      baseUrl: Uri.parse('https://api.example.test/'),
      timeout: const Duration(milliseconds: 10),
      httpClient: MockClient((_) => Completer<http.Response>().future),
    );
    await expectLater(slow.get('me'), throwsA(isA<NetworkException>()));
  });
}
