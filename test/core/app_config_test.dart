import 'package:axil_rep_mobile/core/config/app_config.dart';
import 'package:axil_rep_mobile/core/networking/mock/mock_backend.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mock mode needs no API address', () {
    final c = AppConfig.from(
      apiBaseUrl: '',
      useMockApi: true,
      releaseBuild: false,
    );
    expect(c.useMockApi, isTrue);
    expect(c.apiBaseUrl, MockBackend.mockBaseUrl);
  });

  test('mock mode is refused in release builds', () {
    expect(
      () =>
          AppConfig.from(apiBaseUrl: '', useMockApi: true, releaseBuild: true),
      throwsStateError,
    );
  });

  test('real mode requires an address and normalises it', () {
    expect(
      () => AppConfig.from(
        apiBaseUrl: '',
        useMockApi: false,
        releaseBuild: false,
      ),
      throwsStateError,
    );
    final c = AppConfig.from(
      apiBaseUrl: 'https://api.example.test/v1',
      useMockApi: false,
      releaseBuild: true,
    );
    expect(c.apiBaseUrl.toString(), 'https://api.example.test/v1/');
    expect(c.useMockApi, isFalse);
  });
}
