import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../config/firebase_settings.dart';
import 'push_service.dart';

/// Push through the company's own Firebase project (D6), configured at
/// build time ([FirebaseSettings], AXILR-154). Android and iOS only.
class FirebasePushService implements PushService {
  FirebasePushService(this._settings);

  final FirebaseSettings _settings;
  final _events = StreamController<PushEvent>.broadcast();
  Future<FirebaseMessaging?>? _ready;

  /// The app was launched by tapping a notification.
  bool _launchedByTap = false;

  /// Null on a platform Firebase is not set up for.
  static FirebasePushService? create(FirebaseSettings? settings) {
    if (settings == null || kIsWeb) return null;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS => FirebasePushService(settings),
      _ => null,
    };
  }

  FirebaseOptions get _options => FirebaseOptions(
    apiKey: _settings.apiKey,
    appId: defaultTargetPlatform == TargetPlatform.iOS
        ? _settings.iosAppId
        : _settings.androidAppId,
    messagingSenderId: _settings.messagingSenderId,
    projectId: _settings.projectId,
  );

  Future<FirebaseMessaging?> _start() async {
    try {
      await Firebase.initializeApp(options: _options);
      final messaging = FirebaseMessaging.instance;
      FirebaseMessaging.onMessage.listen(
        (_) => _events.add(const PushReceived()),
      );
      FirebaseMessaging.onMessageOpenedApp.listen(
        (_) => _events.add(const PushOpened()),
      );
      _launchedByTap = await messaging.getInitialMessage() != null;
      return messaging;
    } on Object {
      // Push never blocks the app; the inbox still fills from sync.
      return null;
    }
  }

  @override
  Future<bool> register() async {
    final messaging = await (_ready ??= _start());
    if (messaging == null) return false;
    try {
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return false;
      }
      await messaging.register();
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Stream<String> get registrations async* {
    final messaging = await (_ready ??= _start());
    if (messaging != null) yield* messaging.onRegistered;
  }

  @override
  Stream<PushEvent> get events async* {
    await (_ready ??= _start());
    if (_launchedByTap) {
      _launchedByTap = false;
      yield const PushOpened();
    }
    yield* _events.stream;
  }
}
