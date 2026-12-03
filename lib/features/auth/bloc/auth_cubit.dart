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
    emit(const AuthSignedOut());
    if (current is AuthSignedIn) {
      await _revokeQuietly(current.session.tokens.refreshToken);
    }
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
