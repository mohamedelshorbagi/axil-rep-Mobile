import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/field_role.dart';
import '../../../core/auth/session.dart';
import '../../../core/auth/session_store.dart';
import '../../../core/networking/api_client.dart';
import '../data/auth_api.dart';
import 'auth_state.dart';

export 'auth_state.dart';

/// Owns the rep's session: restore at launch, sign in, switch role, sign out.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this._api,
    required this._store,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const AuthRestoring());

  final AuthApi _api;
  final SessionStore _store;
  final DateTime Function() _clock;

  /// Restores the stored session without the network, so a rep who signed in
  /// once keeps working offline until the refresh token expires.
  Future<void> restore() async {
    final session = await _store.read();
    if (session == null) {
      emit(const AuthSignedOut());
    } else if (!session.tokens.refreshTokenExpiresAt.isAfter(_clock())) {
      await _store.clear();
      emit(const AuthSignedOut());
    } else {
      emit(AuthSignedIn(session));
    }
  }

  Future<void> signIn(String identifier, String password) async {
    final current = state;
    if (current is! AuthSignedOut || current.submitting) return;
    emit(const AuthSignedOut(submitting: true));
    try {
      final tokens = await _api.login(identifier.trim(), password);
      final profile = await _api.me(tokens.accessToken);
      final roles = profile.fieldRoles;
      if (roles.isEmpty) {
        await _revokeQuietly(tokens.refreshToken);
        emit(const AuthSignedOut(failure: AuthFailure.notFieldUser));
        return;
      }
      final session = Session(
        tokens: tokens,
        profile: profile,
        activeRole: roles.first,
      );
      await _store.write(session);
      emit(AuthSignedIn(session));
    } on ApiException catch (e) {
      emit(
        AuthSignedOut(
          failure: e.isUnauthorized
              ? AuthFailure.invalidCredentials
              : e.isRateLimited
              ? AuthFailure.tooManyAttempts
              : AuthFailure.unexpected,
        ),
      );
    } on NetworkException {
      emit(const AuthSignedOut(failure: AuthFailure.network));
    } on FormatException {
      emit(const AuthSignedOut(failure: AuthFailure.unexpected));
    }
  }

  Future<String>? _refreshing;

  /// A valid access token for calls to the BE, refreshed when it is about to
  /// expire or when [forceRefresh] is set (after a 401).
  ///
  /// Throws [SessionExpiredException] when the server no longer accepts the
  /// refresh token. The rep is not signed out automatically, so unsynced
  /// work stays on the device until they sign in again.
  Future<String> accessToken({bool forceRefresh = false}) {
    final current = state;
    if (current is! AuthSignedIn) {
      return Future.error(const SessionExpiredException());
    }
    final tokens = current.session.tokens;
    final fresh = tokens.accessTokenExpiresAt.isAfter(
      _clock().add(const Duration(seconds: 30)),
    );
    if (fresh && !forceRefresh) return Future.value(tokens.accessToken);
    // Several callers may hit a 401 at once; refresh only once.
    return _refreshing ??= _refresh(current.session)
        .whenComplete(() => _refreshing = null);
  }

  Future<String> _refresh(Session session) async {
    final AuthTokens tokens;
    try {
      tokens = await _api.refresh(session.tokens.refreshToken);
    } on ApiException catch (e) {
      if (e.isUnauthorized) throw const SessionExpiredException();
      rethrow;
    }
    final current = state;
    // Signed out or switched user while refreshing: drop the new tokens.
    if (current is! AuthSignedIn ||
        current.session.profile.id != session.profile.id) {
      throw const SessionExpiredException();
    }
    final updated = current.session.withTokens(tokens);
    await _store.write(updated);
    emit(AuthSignedIn(updated));
    return tokens.accessToken;
  }

  /// Shows the other role's tabs; only for users who hold both roles.
  Future<void> switchRole(FieldRole role) async {
    final current = state;
    if (current is! AuthSignedIn) return;
    final session = current.session;
    if (session.activeRole == role ||
        !session.profile.fieldRoles.contains(role)) {
      return;
    }
    final updated = session.withActiveRole(role);
    await _store.write(updated);
    emit(AuthSignedIn(updated));
  }

  /// Clears everything stored on the device first, then tries to revoke the
  /// refresh token. Signing out works offline; the server-side token then
  /// expires on its own.
  Future<void> signOut() async {
    final current = state;
    await _store.clear();
    emit(const AuthSignedOut(wipeDevice: true));
    if (current is AuthSignedIn) {
      await _revokeQuietly(current.session.tokens.refreshToken);
    }
  }

  /// The server ended the session (refresh token refused): back to sign-in,
  /// keeping unsynced work for when the same rep signs in again.
  Future<void> signInAgain() async {
    await _store.clear();
    emit(const AuthSignedOut());
  }

  Future<void> _revokeQuietly(String refreshToken) async {
    try {
      await _api.logout(refreshToken);
    } on ApiException {
      // Already revoked or expired: nothing left to undo.
    } on NetworkException {
      // Offline: the token expires on the server by itself.
    }
  }
}
