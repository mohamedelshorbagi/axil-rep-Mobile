import '../../../core/auth/session.dart';
import '../../../core/networking/api_client.dart';

/// Calls to the BE authentication API (axil-rep-BE AXILR-42).
class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  Future<AuthTokens> login(String identifier, String password) async =>
      AuthTokens.fromJson(
        _map(
          await _client.post(
            'auth/login',
            body: {'identifier': identifier, 'password': password},
          ),
        ),
      );

  Future<UserProfile> me(String accessToken) async => UserProfile.fromJson(
    _map(await _client.get('me', accessToken: accessToken)),
  );

  /// Exchanges the refresh token for a new token pair.
  Future<AuthTokens> refresh(String refreshToken) async => AuthTokens.fromJson(
    _map(
      await _client.post('auth/refresh', body: {'refreshToken': refreshToken}),
    ),
  );

  /// Revokes the refresh token on the server.
  Future<void> logout(String refreshToken) async {
    await _client.post('auth/logout', body: {'refreshToken': refreshToken});
  }

  static Map<String, Object?> _map(Object? body) {
    if (body is Map<String, Object?>) return body;
    throw const FormatException('Expected a JSON object from the BE');
  }
}
