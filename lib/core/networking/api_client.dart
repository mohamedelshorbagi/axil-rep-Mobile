import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// The BE answered with a non-success status.
class ApiException implements Exception {
  const ApiException(this.statusCode);

  final int statusCode;

  bool get isUnauthorized => statusCode == 401;
  bool get isRateLimited => statusCode == 429;

  @override
  String toString() => 'ApiException($statusCode)';
}

/// The BE could not be reached: no connection, DNS failure or timeout.
class NetworkException implements Exception {
  const NetworkException();

  @override
  String toString() => 'NetworkException';
}

/// Thin JSON-over-HTTP client for the BE. Paths are relative to [baseUrl]
/// (for example `auth/login`). Request and response bodies are never logged
/// because they carry credentials and personal data.
class ApiClient {
  ApiClient({
    required this._baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 20),
  }) : _http = httpClient ?? http.Client();

  final Uri _baseUrl;
  final http.Client _http;
  final Duration timeout;

  Future<Object?> get(String path, {String? accessToken}) =>
      _send('GET', path, accessToken: accessToken);

  Future<Object?> post(String path, {Object? body, String? accessToken}) =>
      _send('POST', path, body: body, accessToken: accessToken);

  Future<Object?> _send(
    String method,
    String path, {
    Object? body,
    String? accessToken,
  }) async {
    final request = http.Request(method, _baseUrl.resolve(path))
      ..headers['Accept'] = 'application/json';
    if (accessToken != null) {
      request.headers['Authorization'] = 'Bearer $accessToken';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      final streamed = await _http.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } on http.ClientException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode);
    }
    return response.body.isEmpty ? null : jsonDecode(response.body);
  }
}
