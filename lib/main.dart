import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/auth/session_store.dart';
import 'core/config/app_config.dart';
import 'core/networking/api_client.dart';
import 'core/networking/mock/mock_backend.dart';
import 'features/auth/bloc/auth_cubit.dart';
import 'features/auth/data/auth_api.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  final apiClient = ApiClient(
    baseUrl: config.apiBaseUrl,
    httpClient: config.useMockApi ? MockBackend().client : null,
  );
  final authCubit = AuthCubit(
    api: AuthApi(apiClient),
    store: SecureSessionStore(const FlutterSecureStorage()),
  );
  unawaited(authCubit.restore());
  runApp(FieldApp(authCubit: authCubit, showMockBanner: config.useMockApi));
}
