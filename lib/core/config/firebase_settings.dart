/// The company's Firebase project, passed at build time from
/// `flavors/<name>/dart_defines.json` (AXILR-154) so no Firebase file or key
/// is committed.
///
/// These are client identifiers, not secrets: Firebase restricts them to the
/// company's app ids. Push registration (AXILR-121) turns them into
/// `FirebaseOptions`.
class FirebaseSettings {
  const FirebaseSettings({
    required this.projectId,
    required this.messagingSenderId,
    required this.apiKey,
    required this.androidAppId,
    required this.iosAppId,
  });

  final String projectId;
  final String messagingSenderId;
  final String apiKey;
  final String androidAppId;
  final String iosAppId;

  /// Names of the build settings, in the order of the constructor.
  static const keys = [
    'FIREBASE_PROJECT_ID',
    'FIREBASE_MESSAGING_SENDER_ID',
    'FIREBASE_API_KEY',
    'FIREBASE_ANDROID_APP_ID',
    'FIREBASE_IOS_APP_ID',
  ];

  static FirebaseSettings? fromEnvironment() => from({
    'FIREBASE_PROJECT_ID': const String.fromEnvironment('FIREBASE_PROJECT_ID'),
    'FIREBASE_MESSAGING_SENDER_ID': const String.fromEnvironment(
      'FIREBASE_MESSAGING_SENDER_ID',
    ),
    'FIREBASE_API_KEY': const String.fromEnvironment('FIREBASE_API_KEY'),
    'FIREBASE_ANDROID_APP_ID': const String.fromEnvironment(
      'FIREBASE_ANDROID_APP_ID',
    ),
    'FIREBASE_IOS_APP_ID': const String.fromEnvironment('FIREBASE_IOS_APP_ID'),
  });

  /// Null when every value is empty (a build without push, such as the demo
  /// flavor); an error when only some are set, so a half-configured company
  /// build fails at launch instead of silently missing notifications.
  static FirebaseSettings? from(Map<String, String> values) {
    String value(String key) => values[key]?.trim() ?? '';
    final missing = keys.where((k) => value(k).isEmpty).toList();
    if (missing.length == keys.length) return null;
    if (missing.isNotEmpty) {
      throw StateError(
        'Firebase is partly configured; missing ${missing.join(', ')} '
        'in the flavor dart_defines.json.',
      );
    }
    return FirebaseSettings(
      projectId: value('FIREBASE_PROJECT_ID'),
      messagingSenderId: value('FIREBASE_MESSAGING_SENDER_ID'),
      apiKey: value('FIREBASE_API_KEY'),
      androidAppId: value('FIREBASE_ANDROID_APP_ID'),
      iosAppId: value('FIREBASE_IOS_APP_ID'),
    );
  }
}
