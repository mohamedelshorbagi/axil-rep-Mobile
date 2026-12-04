import 'dart:convert';

import 'package:axil_rep_mobile/core/auth/session.dart';
import 'package:axil_rep_mobile/core/auth/session_store.dart';
import 'package:axil_rep_mobile/core/audio/voice_recorder.dart';
import 'package:axil_rep_mobile/core/camera/photo_capture.dart';
import 'package:axil_rep_mobile/core/location/location_service.dart';
import 'package:axil_rep_mobile/core/networking/api_client.dart';
import 'package:axil_rep_mobile/core/sync/sync_api.dart';
import 'package:axil_rep_mobile/core/sync/sync_cubit.dart';
import 'package:axil_rep_mobile/core/sync/sync_database.dart';
import 'package:axil_rep_mobile/core/sync/sync_engine.dart';
import 'package:axil_rep_mobile/core/sync/sync_queue.dart';
import 'package:axil_rep_mobile/features/auth/bloc/auth_cubit.dart';
import 'package:axil_rep_mobile/features/auth/data/auth_api.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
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
  int refreshStatus = 200;
  int refreshCalls = 0;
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
      case '/auth/refresh':
        refreshCalls++;
        if (refreshStatus != 200) return http.Response('', refreshStatus);
        return _json(tokensJson(access: 'access-2', refresh: 'refresh-2'));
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

  static Map<String, Object?> tokensJson({
    String access = 'access-1',
    String refresh = 'refresh-1',
  }) => {
    'accessToken': access,
    'accessTokenExpiresAt': testNow
        .add(const Duration(minutes: 15))
        .toIso8601String(),
    'refreshToken': refresh,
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

/// In-memory store; streams close synchronously so widget tests end cleanly.
SyncDatabase testDatabase() => SyncDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// A BE that accepts every pushed operation and has no server changes.
http.Client acceptingSyncClient() => MockClient((request) async {
  switch (request.url.path) {
    case '/sync/push':
      final ops =
          (jsonDecode(request.body) as Map<String, Object?>)['operations']!
              as List<Object?>;
      return http.Response(
        jsonEncode({
          'results': [
            for (final o in ops)
              {
                'clientId': (o! as Map<String, Object?>)['clientId'],
                'status': 'applied',
              },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    case '/sync/pull':
      return http.Response(
        jsonEncode({'changes': <Object?>[], 'cursor': '0', 'hasMore': false}),
        200,
        headers: {'content-type': 'application/json'},
      );
  }
  return http.Response('', 404);
});

/// Sync wired to [client] (default: [acceptingSyncClient]) and the auth
/// cubit's tokens; no periodic timer.
SyncCubit testSyncCubit(
  AuthCubit auth, {
  SyncDatabase? db,
  http.Client? client,
  String Function()? newId,
}) {
  final database = db ?? testDatabase();
  final queue = SyncQueue(database, newId: newId);
  return SyncCubit(
    db: database,
    queue: queue,
    tick: null,
    engine: SyncEngine(
      db: database,
      queue: queue,
      api: SyncApi(
        ApiClient(
          baseUrl: Uri.parse('https://api.example.test/'),
          httpClient: client ?? acceptingSyncClient(),
        ),
        auth.accessToken,
      ),
    ),
  );
}

/// Company config in the proposed `GET config` shape (INTEGRATION.md); an
/// invented company.
Map<String, Object?> testConfigJson({
  Map<String, bool> modules = const {},
  List<String> locales = const ['en', 'ar'],
}) => {
  'company': {
    'name': {'en': 'Test Company', 'ar': 'شركة الاختبار'},
    'logoUrl': null,
  },
  'theme': {
    'primary': '#00695C',
    'roles': {'medical_rep': '#1565C0', 'sales_rep': '#2E7D32'},
  },
  'locales': locales,
  'defaultLocale': 'en',
  'modules': modules,
};

/// An HTTP client whose `GET /config` answers [config]; null means offline.
http.Client configClient(Map<String, Object?>? config) =>
    MockClient((request) async {
      if (config == null) throw http.ClientException('offline');
      if (request.url.path != '/config') return http.Response('', 404);
      return http.Response.bytes(
        utf8.encode(jsonEncode(config)),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

ApiClient configApi(Map<String, Object?>? config) => ApiClient(
  baseUrl: Uri.parse('https://api.example.test/'),
  httpClient: configClient(config),
);

/// Location for tests: answers [result] and counts the requests.
class FakeLocationService implements LocationService {
  FakeLocationService([this.result = const FakeLocationAt.demo()]);

  LocationResult result;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<LocationResult> current() async {
    requests++;
    return result;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

/// The demo spot of the mock build, as a test fix.
class FakeLocationAt extends LocationFix {
  const FakeLocationAt.demo({super.mocked})
    : super(
        lat: DemoLocationService.demoLat,
        lng: DemoLocationService.demoLng,
        accuracyM: 10,
      );
}

/// Microphone for tests: [granted] decides the permission; stop() returns
/// a few bytes of "audio".
class FakeVoiceRecorder implements VoiceRecorder {
  FakeVoiceRecorder({this.granted = true});

  bool granted;
  bool recording = false;

  @override
  Future<bool> start() async {
    if (!granted) return false;
    recording = true;
    return true;
  }

  @override
  Future<VoiceClip?> stop() async {
    recording = false;
    return const VoiceClip(bytes: [1, 2, 3, 4], duration: Duration(seconds: 3));
  }

  @override
  Future<void> cancel() async => recording = false;

  @override
  Future<void> dispose() async {}
}

/// Camera for tests: answers [next] (a tiny "photo" by default).
class FakePhotoCapture implements PhotoCapture {
  PhotoResult next = const PhotoTaken(Photo(bytes: [9, 8, 7, 6]));
  int opened = 0;

  @override
  Future<PhotoResult> take() async {
    opened++;
    return next;
  }
}
