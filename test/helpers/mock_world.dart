import 'package:axil_rep_mobile/core/networking/api_client.dart';
import 'package:axil_rep_mobile/core/networking/mock/mock_backend.dart';
import 'package:axil_rep_mobile/core/sync/sync_cubit.dart';
import 'package:axil_rep_mobile/core/sync/sync_database.dart';
import 'package:axil_rep_mobile/features/auth/bloc/auth_cubit.dart';
import 'package:axil_rep_mobile/features/auth/data/auth_api.dart';
import 'package:axil_rep_mobile/features/plan/data/plan_repository.dart';
import 'package:axil_rep_mobile/features/deliveries/data/sales_repository.dart';
import 'package:axil_rep_mobile/features/visits/data/visit_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes.dart';

/// The app's auth and sync against the in-app mock BE, behind a network
/// that tests can switch off.
class MockWorld {
  MockWorld({DateTime Function()? clock})
    : backend = MockBackend(latency: Duration.zero, clock: clock);

  final MockBackend backend;
  final InMemorySessionStore store = InMemorySessionStore();
  final SyncDatabase db = testDatabase();
  bool offline = false;
  int pushes = 0;

  late final http.Client client = MockClient((request) async {
    if (offline) throw http.ClientException('offline');
    if (request.url.path == '/sync/push') pushes++;
    final forwarded = http.Request(request.method, request.url)
      ..headers.addAll(request.headers)
      ..body = request.body;
    return http.Response.fromStream(await backend.client.send(forwarded));
  });

  late final AuthCubit auth = AuthCubit(
    api: AuthApi(
      ApiClient(baseUrl: MockBackend.mockBaseUrl, httpClient: client),
    ),
    store: store,
  );

  late final SyncCubit sync = testSyncCubit(auth, db: db, client: client);

  late final PlanRepository plan = PlanRepository(
    db: db,
    sync: sync,
    api: ApiClient(baseUrl: MockBackend.mockBaseUrl, httpClient: client),
    token: auth.accessToken,
  );

  late final VisitRepository visits = VisitRepository(db: db, sync: sync);

  late final SalesRepository sales = SalesRepository(db: db, sync: sync);

  /// Signs in a demo account ([key] from [MockBackend.accounts]).
  Future<AuthCubit> signIn([String key = 'medical']) async {
    await auth.restore();
    final account = MockBackend.accounts.firstWhere((a) => a.key == key);
    await auth.signIn(account.email, MockBackend.demoPassword);
    return auth;
  }
}
