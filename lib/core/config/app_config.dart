import 'package:flutter/foundation.dart';

import '../networking/mock/mock_backend.dart';
import 'firebase_settings.dart';

/// Settings that differ per company build.
///
/// They are passed at build time with
/// `--dart-define-from-file=flavors/<name>/dart_defines.json` (per-company
/// flavors, docs/FLAVORS.md), so no company address or credential lives in
/// the source.
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    this.useMockApi = false,
    this.firebase,
  });

  /// Root of the BE REST API, always ending with `/`.
  final Uri apiBaseUrl;

  /// Serve every call from [MockBackend] instead of a real BE. For
  /// development and demos while BE endpoints are being built.
  final bool useMockApi;

  /// The company's Firebase project; null in builds without push.
  final FirebaseSettings? firebase;

  factory AppConfig.fromEnvironment() => AppConfig.from(
    apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
    useMockApi: const bool.fromEnvironment('USE_MOCK_API'),
    releaseBuild: kReleaseMode,
    firebase: FirebaseSettings.fromEnvironment(),
  );

  /// Validates raw build settings; separate from [AppConfig.fromEnvironment]
  /// so the rules can be tested.
  factory AppConfig.from({
    required String apiBaseUrl,
    required bool useMockApi,
    required bool releaseBuild,
    FirebaseSettings? firebase,
  }) {
    if (useMockApi) {
      if (releaseBuild) {
        throw StateError('USE_MOCK_API is not allowed in release builds.');
      }
      return AppConfig(
        apiBaseUrl: MockBackend.mockBaseUrl,
        useMockApi: true,
        firebase: firebase,
      );
    }
    if (apiBaseUrl.isEmpty) {
      throw StateError(
        'API_BASE_URL is not set. Build with '
        '--dart-define=API_BASE_URL=https://<company-api-host>/ '
        'or, for development, --dart-define=USE_MOCK_API=true',
      );
    }
    return AppConfig(
      apiBaseUrl: normaliseBaseUrl(Uri.parse(apiBaseUrl)),
      firebase: firebase,
    );
  }

  /// Adds the trailing slash that [Uri.resolve] needs to keep a path prefix.
  static Uri normaliseBaseUrl(Uri url) =>
      url.path.endsWith('/') ? url : url.replace(path: '${url.path}/');
}
