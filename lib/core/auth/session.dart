import 'field_role.dart';

/// Token pair returned by `POST /auth/login` and `POST /auth/refresh`.
class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    required this.accessTokenExpiresAt,
    required this.refreshToken,
    required this.refreshTokenExpiresAt,
  });

  factory AuthTokens.fromJson(Map<String, Object?> json) => AuthTokens(
    accessToken: json['accessToken']! as String,
    accessTokenExpiresAt: DateTime.parse(
      json['accessTokenExpiresAt']! as String,
    ),
    refreshToken: json['refreshToken']! as String,
    refreshTokenExpiresAt: DateTime.parse(
      json['refreshTokenExpiresAt']! as String,
    ),
  );

  final String accessToken;
  final DateTime accessTokenExpiresAt;
  final String refreshToken;
  final DateTime refreshTokenExpiresAt;

  Map<String, Object?> toJson() => {
    'accessToken': accessToken,
    'accessTokenExpiresAt': accessTokenExpiresAt.toIso8601String(),
    'refreshToken': refreshToken,
    'refreshTokenExpiresAt': refreshTokenExpiresAt.toIso8601String(),
  };
}

/// The signed-in user as returned by `GET /me`.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.locale,
    required this.roles,
    required this.permissions,
    required this.scopes,
  });

  factory UserProfile.fromJson(Map<String, Object?> json) => UserProfile(
    id: json['id']! as String,
    name: json['name'] as String? ?? '',
    locale: json['locale'] as String?,
    roles: _strings(json['roles']),
    permissions: _strings(json['permissions']),
    scopes: _strings(json['scopes']),
  );

  final String id;
  final String name;
  final String? locale;
  final List<String> roles;
  final List<String> permissions;
  final List<String> scopes;

  List<FieldRole> get fieldRoles => FieldRole.fromRoleCodes(roles);

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'locale': locale,
    'roles': roles,
    'permissions': permissions,
    'scopes': scopes,
  };

  static List<String> _strings(Object? value) =>
      value is List ? value.whereType<String>().toList() : const [];
}

/// Everything the app keeps about the signed-in user between launches.
class Session {
  const Session({
    required this.tokens,
    required this.profile,
    required this.activeRole,
  });

  factory Session.fromJson(Map<String, Object?> json) {
    final profile = UserProfile.fromJson(
      json['profile']! as Map<String, Object?>,
    );
    final role = FieldRole.fromCode(json['activeRole'] as String?);
    if (role == null || !profile.fieldRoles.contains(role)) {
      throw const FormatException('Stored session has no valid field role');
    }
    return Session(
      tokens: AuthTokens.fromJson(json['tokens']! as Map<String, Object?>),
      profile: profile,
      activeRole: role,
    );
  }

  final AuthTokens tokens;
  final UserProfile profile;

  /// The role whose tabs are shown; switchable when the user holds both.
  final FieldRole activeRole;

  Session withActiveRole(FieldRole role) =>
      Session(tokens: tokens, profile: profile, activeRole: role);

  Session withTokens(AuthTokens newTokens) =>
      Session(tokens: newTokens, profile: profile, activeRole: activeRole);

  Map<String, Object?> toJson() => {
    'tokens': tokens.toJson(),
    'profile': profile.toJson(),
    'activeRole': activeRole.code,
  };
}

/// The server no longer accepts the session (refresh token revoked or
/// expired); the rep has to sign in again.
class SessionExpiredException implements Exception {
  const SessionExpiredException();

  @override
  String toString() => 'SessionExpiredException';
}
