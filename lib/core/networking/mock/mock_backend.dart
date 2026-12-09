import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

part 'mock_doctors.dart';
part 'mock_notifications.dart';
part 'mock_plans.dart';
part 'mock_sales.dart';
part 'mock_samples.dart';
part 'mock_visits.dart';
part 'mock_work.dart';

/// A demo account served by [MockBackend]. All accounts are invented.
class MockAccount {
  const MockAccount({
    required this.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.roles,
  });

  final String key;
  final String name;
  final String email;
  final String phone;
  final List<String> roles;
}

/// Stand-in for axil-rep-BE while its endpoints are being built.
///
/// It answers with the same paths, status codes and JSON shapes as the real
/// API, so switching an endpoint to the real BE needs no app change. Turn it
/// on with `--dart-define=USE_MOCK_API=true` (debug and profile builds only).
///
/// Tokens are self-describing (`mock-access.<account>.<n>`), so the mock
/// keeps no state and still recognises a session restored after a relaunch.
///
/// To mock a new endpoint, add a case to [_route] that returns the shape
/// documented in the BE OpenAPI contract.
class MockBackend {
  MockBackend({
    this.latency = const Duration(milliseconds: 400),
    DateTime Function()? clock,
    bool demoData = true,
  }) : _clock = clock ?? DateTime.now {
    // Reference data the first pull delivers, as the real BE will.
    if (demoData) {
      for (final e in demoAccounts.entries) {
        _changes.add({
          'entity': 'account',
          'id': e.key,
          'deleted': false,
          'data': e.value,
        });
      }
      _seedVisits();
      _seedPlans();
      _seedSales();
      _seedDoctors();
      _seedSamples();
      _seedWork();
      _seedNotifications();
    }
  }

  /// Base URL the app uses in mock mode; nothing is ever sent to it.
  static final mockBaseUrl = Uri.parse('https://mock-api.invalid/');

  /// Invented doctors and a linked pharmacy for the medical rep demo; the
  /// first pull delivers them as `account` records.
  static Map<String, Map<String, Object?>> get demoAccounts => {
    for (final e in _demoAccounts.entries)
      e.key: {...e.value, ...?_demoPlaces[e.key], ...?_demoDoctorFacts[e.key]},
  };

  /// Shared password of every demo account. Not a real credential.
  static const demoPassword = 'Demo-1234';

  static const accounts = [
    MockAccount(
      key: 'medical',
      name: 'Demo Medical Rep',
      email: 'medical@demo.test',
      phone: '01000000001',
      roles: ['medical_rep'],
    ),
    MockAccount(
      key: 'sales',
      name: 'Demo Sales Rep',
      email: 'sales@demo.test',
      phone: '01000000002',
      roles: ['sales_rep'],
    ),
    MockAccount(
      key: 'both',
      name: 'Demo Dual Rep',
      email: 'both@demo.test',
      phone: '01000000003',
      roles: ['medical_rep', 'sales_rep'],
    ),
    MockAccount(
      key: 'manager',
      name: 'Demo District Manager',
      email: 'manager@demo.test',
      phone: '01000000004',
      roles: ['district_manager'],
    ),
  ];

  /// PROPOSED company config (docs/INTEGRATION.md) until axil-rep-BE
  /// AXILR-48 defines the real one. An invented demo company; public, so
  /// the sign-in screen is branded too.
  static const demoConfig = <String, Object?>{
    'company': {
      'name': {'en': 'Demo Company', 'ar': 'شركة تجريبية'},
      'logoUrl': null,
    },
    'theme': {
      'primary': '#00695C',
      'secondary': '#F9A825',
      'roles': {'medical_rep': '#1565C0', 'sales_rep': '#2E7D32'},
    },
    'locales': ['en', 'ar'],
    'defaultLocale': 'en',
    'modules': {
      'plan': true,
      'doctors': true,
      'samples': true,
      'pharmacies': true,
      'deliveries': true,
      'returns': true,
    },
    'rules': {'visitCheckInRadiusM': 200, 'deliveryCheckInRadiusM': 50},
  };

  /// Simulated network delay, so loading states are visible in demos.
  final Duration latency;
  final DateTime Function() _clock;
  int _counter = 0;

  // Sync state lives only in memory: a relaunch starts a fresh server.
  final Map<String, Map<String, Object?>> _appliedOps = {};
  final List<Map<String, Object?>> _changes = [];

  late final http.Client client = MockClient((request) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return _route(request);
  });

  http.Response _route(http.Request request) {
    // The mock always runs at the root of [mockBaseUrl], so paths match the
    // BE routes exactly.
    return switch ('${request.method} ${request.url.path}') {
      'POST /auth/login' => _login(request),
      'POST /auth/refresh' => _refresh(request),
      'POST /auth/logout' => http.Response('', 204),
      'POST /auth/password/reset-request' => http.Response('', 202),
      'POST /auth/password/set' => http.Response('', 204),
      'GET /config' => _json(demoConfig),
      'GET /plans/options' => _authorized(request, () => _planOptions(request)),
      'POST /demo/plans/decide' => _authorized(
        request,
        () => _decidePlan(request),
      ),
      'POST /demo/plans/edit' => _authorized(request, () => _editPlan(request)),
      'GET /me' => _me(request),
      'POST /sync/push' => _authorized(request, () => _syncPush(request)),
      'GET /sync/pull' => _authorized(request, () => _syncPull(request)),
      _ => _problem(404, 'Not mocked yet'),
    };
  }

  http.Response _login(http.Request request) {
    final body = _body(request);
    final identifier = (body['identifier'] as String? ?? '')
        .trim()
        .toLowerCase();
    final account = accounts.where(
      (a) => a.email == identifier || a.phone == identifier,
    );
    if (account.isEmpty || body['password'] != demoPassword) {
      return _problem(401, 'Invalid credentials');
    }
    return _tokens(account.first);
  }

  http.Response _refresh(http.Request request) {
    final account = _accountFrom(
      _body(request)['refreshToken'],
      'mock-refresh',
    );
    return account == null
        ? _problem(401, 'Invalid refresh token')
        : _tokens(account);
  }

  static MockAccount? _caller(http.Request request) {
    final header = request.headers['Authorization'] ?? '';
    return header.startsWith('Bearer ')
        ? _accountFrom(header.substring(7), 'mock-access')
        : null;
  }

  http.Response _authorized(
    http.Request request,
    http.Response Function() handler,
  ) => _caller(request) == null ? _problem(401, 'Unauthorized') : handler();

  /// PROPOSED sync contract (docs/INTEGRATION.md), until axil-rep-BE
  /// AXILR-96 defines the real one. Demo triggers in an operation's payload:
  /// `"simulate": "conflict"` answers conflict (unless the rep chose to keep
  /// their version) and `"simulate": "reject"` answers rejected.
  http.Response _syncPush(http.Request request) {
    final operations = _body(request)['operations'];
    if (operations is! List<Object?>) return _problem(400, 'Bad request');
    final results = <Map<String, Object?>>[];
    for (final raw in operations) {
      if (raw is! Map<String, Object?>) return _problem(400, 'Bad request');
      final clientId = raw['clientId'];
      final kind = raw['kind'];
      final payload = raw['payload'];
      if (clientId is! String ||
          kind is! String ||
          payload is! Map<String, Object?>) {
        return _problem(400, 'Bad request');
      }
      final simulate = payload['simulate'];
      if (_appliedOps.containsKey(clientId)) {
        results.add({'clientId': clientId, 'status': 'duplicate'});
      } else if (simulate == 'reject') {
        results.add({
          'clientId': clientId,
          'status': 'rejected',
          'reason': 'Demo rejection: this record is closed.',
        });
      } else if (simulate == 'conflict' && raw['resolution'] != 'keepClient') {
        results.add({
          'clientId': clientId,
          'status': 'conflict',
          'serverVersion': {
            for (final e in payload.entries)
              if (e.key != 'simulate') e.key: e.value,
            'note': 'Changed on the server by the district manager (demo).',
            'updatedAt': _clock().toUtc().toIso8601String(),
          },
        });
      } else {
        _appliedOps[clientId] = payload;
        _changes.add(
          _visitChange(kind, payload) ??
              _doctorChange(kind, payload) ??
              _salesChange(kind, payload) ??
              _samplesChange(kind, payload) ??
              _workChange(kind, payload) ??
              _notificationChange(kind, payload) ??
              _changeFor(clientId, kind, payload),
        );
        results.add({'clientId': clientId, 'status': 'applied'});
      }
    }
    return _json({'results': results});
  }

  http.Response _syncPull(http.Request request) {
    final since = int.tryParse(request.url.queryParameters['since'] ?? '');
    final from = (since ?? 0).clamp(0, _changes.length);
    return _json({
      'changes': _changes.sublist(from),
      'cursor': '${_changes.length}',
      'hasMore': false,
    });
  }

  http.Response _me(http.Request request) {
    final account = _caller(request);
    if (account == null) return _problem(401, 'Unauthorized');
    return _json({
      'id':
          '00000000-0000-0000-0000-00000000000${accounts.indexOf(account) + 1}',
      'name': account.name,
      'locale': 'en',
      'roles': account.roles,
      'permissions': <String>[],
      'scopes': ['global'],
    });
  }

  http.Response _tokens(MockAccount account) {
    final now = _clock().toUtc();
    final n = ++_counter;
    return _json({
      'accessToken': 'mock-access.${account.key}.$n',
      'accessTokenExpiresAt': now
          .add(const Duration(minutes: 15))
          .toIso8601String(),
      'refreshToken': 'mock-refresh.${account.key}.$n',
      'refreshTokenExpiresAt': now
          .add(const Duration(days: 30))
          .toIso8601String(),
    });
  }

  static MockAccount? _accountFrom(Object? token, String prefix) {
    if (token is! String) return null;
    final parts = token.split('.');
    if (parts.length != 3 || parts.first != prefix) return null;
    for (final a in accounts) {
      if (a.key == parts[1]) return a;
    }
    return null;
  }

  static Map<String, Object?> _body(http.Request request) {
    try {
      final decoded = jsonDecode(request.body);
      return decoded is Map<String, Object?> ? decoded : const {};
    } on FormatException {
      return const {};
    }
  }

  static http.Response _json(Object body) => http.Response(
    jsonEncode(body),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  static http.Response _problem(int status, String title) => http.Response(
    jsonEncode({'status': status, 'title': title}),
    status,
    headers: {'content-type': 'application/problem+json'},
  );
}
