/// Settings that differ per company build.
///
/// They are passed at build time with `--dart-define` (the per-company
/// flavors in AXILR-154 will supply them), so no company address or
/// credential lives in the source.
class AppConfig {
  const AppConfig({required this.apiBaseUrl});

  /// Root of the BE REST API, always ending with `/`.
  final Uri apiBaseUrl;

  factory AppConfig.fromEnvironment() {
    const raw = String.fromEnvironment('API_BASE_URL');
    if (raw.isEmpty) {
      throw StateError(
        'API_BASE_URL is not set. Build with '
        '--dart-define=API_BASE_URL=https://<company-api-host>/',
      );
    }
    return AppConfig(apiBaseUrl: normaliseBaseUrl(Uri.parse(raw)));
  }

  /// Adds the trailing slash that [Uri.resolve] needs to keep a path prefix.
  static Uri normaliseBaseUrl(Uri url) =>
      url.path.endsWith('/') ? url : url.replace(path: '${url.path}/');
}
