import 'dart:async';

/// Something push told the app (AXILR-121).
sealed class PushEvent {
  const PushEvent();
}

/// A notification arrived while the app was open: the inbox should refresh.
class PushReceived extends PushEvent {
  const PushReceived();
}

/// The rep tapped a notification outside the app: open the inbox.
class PushOpened extends PushEvent {
  const PushOpened();
}

/// The phone's push channel. The push id is only an address for this app on
/// this phone; it is never logged.
abstract interface class PushService {
  /// Asks for the notification permission (once, after sign-in) and starts
  /// registration; false when push is off, refused or unavailable.
  Future<bool> register();

  /// The push id to send to the BE: the first one and every new one.
  Stream<String> get registrations;

  /// Notifications received or tapped.
  Stream<PushEvent> get events;
}

/// A build without push (the demo flavor, web, tests): the inbox still
/// fills from sync.
class NoPushService implements PushService {
  const NoPushService();

  @override
  Future<bool> register() async => false;

  @override
  Stream<String> get registrations => const Stream.empty();

  @override
  Stream<PushEvent> get events => const Stream.empty();
}
