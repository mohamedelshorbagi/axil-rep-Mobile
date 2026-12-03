import 'dart:convert';

import '../networking/api_client.dart';
import 'sync_database.dart';

/// Returns a valid access token; [forceRefresh] after the BE answered 401.
typedef AccessTokenProvider = Future<String> Function({bool forceRefresh});

/// What the BE did with one pushed operation.
enum PushStatus {
  /// Stored now.
  applied,

  /// Already stored by an earlier upload of the same client ID.
  duplicate,

  /// The server's record changed since; the rep decides.
  conflict,

  /// Refused, e.g. failed validation; [PushResult.reason] says why.
  rejected,
}

class PushResult {
  const PushResult({
    required this.clientId,
    required this.status,
    this.serverVersion,
    this.reason,
  });

  factory PushResult.fromJson(Map<String, Object?> json) => PushResult(
    clientId: json['clientId']! as String,
    status: PushStatus.values.byName(json['status']! as String),
    serverVersion: json['serverVersion'],
    reason: json['reason'] as String?,
  );

  final String clientId;
  final PushStatus status;
  final Object? serverVersion;
  final String? reason;
}

/// One server record created, changed or deleted since the last pull.
class RecordChange {
  const RecordChange({
    required this.entity,
    required this.id,
    required this.deleted,
    this.data,
  });

  factory RecordChange.fromJson(Map<String, Object?> json) => RecordChange(
    entity: json['entity']! as String,
    id: json['id']! as String,
    deleted: json['deleted'] as bool? ?? false,
    data: json['data'],
  );

  final String entity;
  final String id;
  final bool deleted;
  final Object? data;
}

class PullPage {
  const PullPage({
    required this.changes,
    required this.cursor,
    required this.hasMore,
  });

  factory PullPage.fromJson(Map<String, Object?> json) => PullPage(
    changes: [
      for (final c in json['changes']! as List<Object?>)
        RecordChange.fromJson(c! as Map<String, Object?>),
    ],
    cursor: json['cursor']! as String,
    hasMore: json['hasMore'] as bool? ?? false,
  );

  final List<RecordChange> changes;
  final String cursor;
  final bool hasMore;
}

/// Client of the BE sync endpoints.
///
/// PROPOSED contract, to be confirmed by axil-rep-BE AXILR-96 (see
/// docs/INTEGRATION.md "Sync contract"): `POST sync/push` and
/// `GET sync/pull?since=<cursor>`. Until then only the mock backend answers.
class SyncApi {
  SyncApi(this._client, this._token);

  final ApiClient _client;
  final AccessTokenProvider _token;

  /// Sends operations in order; the BE applies them in the same order and
  /// answers one result per client ID.
  Future<List<PushResult>> push(List<SyncOperation> operations) async {
    final body = {
      'operations': [
        for (final o in operations)
          {
            'clientId': o.clientId,
            'kind': o.kind,
            'payload': jsonDecode(o.payload),
            'createdAt': o.createdAt.toUtc().toIso8601String(),
            if (o.resolution != null) 'resolution': o.resolution,
          },
      ],
    };
    final json = _map(
      await _authorized(
        (token) => _client.post('sync/push', body: body, accessToken: token),
      ),
    );
    return [
      for (final r in json['results']! as List<Object?>)
        PushResult.fromJson(r! as Map<String, Object?>),
    ];
  }

  /// Server changes since [cursor] (null: everything the rep may see).
  Future<PullPage> pull(String? cursor) async {
    final path = cursor == null
        ? 'sync/pull'
        : 'sync/pull?since=${Uri.encodeQueryComponent(cursor)}';
    return PullPage.fromJson(
      _map(await _authorized((token) => _client.get(path, accessToken: token))),
    );
  }

  /// Retries once with a refreshed token when the access token was refused.
  Future<Object?> _authorized(
    Future<Object?> Function(String token) call,
  ) async {
    try {
      return await call(await _token());
    } on ApiException catch (e) {
      if (!e.isUnauthorized) rethrow;
      return call(await _token(forceRefresh: true));
    }
  }

  static Map<String, Object?> _map(Object? body) {
    if (body is Map<String, Object?>) return body;
    throw const FormatException('Expected a JSON object from the BE');
  }
}
