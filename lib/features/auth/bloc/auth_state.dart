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
  const AuthSignedOut({
    this.failure,
    this.submitting = false,
    this.wipeDevice = false,
  });

  final AuthFailure? failure;
  final bool submitting;

  /// The rep signed out on purpose: remove their data from the device. False
  /// when the session only ended (expired), so unsynced work is kept for
  /// the same rep's next sign-in.
  final bool wipeDevice;
}

final class AuthSignedIn extends AuthState {
  const AuthSignedIn(this.session);

  final Session session;
}
