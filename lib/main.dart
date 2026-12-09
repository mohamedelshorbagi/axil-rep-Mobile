import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/auth/session_store.dart';
import 'core/config/branding_cubit.dart';
import 'core/config/app_config.dart';
import 'core/config/settings_store.dart';
import 'core/networking/api_client.dart';
import 'core/networking/mock/mock_backend.dart';
import 'core/sync/sync_api.dart';
import 'core/sync/sync_cubit.dart';
import 'core/sync/sync_database.dart';
import 'core/sync/sync_engine.dart';
import 'core/sync/sync_queue.dart';
import 'features/doctors/data/doctor_repository.dart';
import 'features/auth/bloc/auth_cubit.dart';
import 'features/auth/data/auth_api.dart';
import 'features/plan/data/plan_repository.dart';
import 'features/visits/data/visit_repository.dart';
import 'core/camera/photo_capture.dart';
import 'features/deliveries/data/sales_repository.dart';
import 'features/deliveries/sales_services.dart';
import 'features/visits/visit_services.dart';
import 'features/work/data/work_repository.dart';
import 'features/work/work_services.dart';
import 'features/notifications/data/notification_repository.dart';
import 'core/push/firebase_push_service.dart';
import 'core/push/push_service.dart';
import 'core/audio/voice_recorder.dart';
import 'core/location/location_service.dart';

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
  final db = SyncDatabase.onDevice();
  final queue = SyncQueue(db);
  final syncCubit = SyncCubit(
    db: db,
    queue: queue,
    engine: SyncEngine(
      db: db,
      queue: queue,
      api: SyncApi(apiClient, authCubit.accessToken),
    ),
  );
  final brandingCubit = BrandingCubit(
    api: apiClient,
    store: DriftSettingsStore(db),
  );
  unawaited(brandingCubit.load());
  unawaited(authCubit.restore());
  runApp(
    FieldApp(
      authCubit: authCubit,
      syncCubit: syncCubit,
      brandingCubit: brandingCubit,
      planRepository: PlanRepository(
        db: db,
        sync: syncCubit,
        api: apiClient,
        token: authCubit.accessToken,
      ),
      visits: VisitServices(
        repository: VisitRepository(db: db, sync: syncCubit),
        // The mock build stands at a fixed demo spot; real builds use GPS.
        location: config.useMockApi
            ? const DemoLocationService()
            : const GeolocatorLocationService(),
        recorder: RecordVoiceRecorder.new,
        doctors: DoctorRepository(db: db, sync: syncCubit),
      ),
      sales: SalesServices(
        repository: SalesRepository(db: db, sync: syncCubit),
        location: config.useMockApi
            ? const DemoLocationService()
            : const GeolocatorLocationService(),
        camera: ImagePickerPhotoCapture(),
      ),
      work: WorkServices(
        repository: WorkRepository(db: db, sync: syncCubit),
        camera: ImagePickerPhotoCapture(),
      ),
      notifications: NotificationRepository(
        db: db,
        sync: syncCubit,
        // Builds without a Firebase project (the demo flavor, web) have no
        // push; the inbox still fills from sync.
        push:
            FirebasePushService.create(config.firebase) ??
            const NoPushService(),
      ),
      showMockBanner: config.useMockApi,
    ),
  );
}
