import '../../../core/auth/session.dart';

/// Why the last sign-in attempt failed.
enum AuthFailure {
  invalidCredentials,
  tooManyAttempts,
  network,
  notFieldUser,
  unexpected,
}

sealed class AuthState {
  const AuthState();
}

/// Reading the stored session at launch.
final class AuthRestoring extends AuthState {
  const AuthRestoring();
}

final class AuthSignedOut extends AuthState {
  const AuthSignedOut({this.failure, this.submitting = false});

  final AuthFailure? failure;
  final bool submitting;
}

final class AuthSignedIn extends AuthState {
  const AuthSignedIn(this.session);

  final Session session;
}
