import 'dart:convert';
import 'dart:io';

import 'package:axil_rep_mobile/core/config/firebase_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const full = {
    'FIREBASE_PROJECT_ID': 'project-test',
    'FIREBASE_MESSAGING_SENDER_ID': '123',
    'FIREBASE_API_KEY': 'key-test',
    'FIREBASE_ANDROID_APP_ID': '1:123:android:abc',
    'FIREBASE_IOS_APP_ID': '1:123:ios:abc',
  };

  test('all empty means no Firebase', () {
    expect(FirebaseSettings.from(const {}), isNull);
    expect(
      FirebaseSettings.from({for (final k in FirebaseSettings.keys) k: ' '}),
      isNull,
    );
  });

  test('a full set is read', () {
    final s = FirebaseSettings.from(full)!;
    expect(s.projectId, 'project-test');
    expect(s.messagingSenderId, '123');
    expect(s.apiKey, 'key-test');
    expect(s.androidAppId, '1:123:android:abc');
    expect(s.iosAppId, '1:123:ios:abc');
  });

  test('a partial set is refused and names what is missing', () {
    final partial = Map.of(full)..remove('FIREBASE_IOS_APP_ID');
    expect(
      () => FirebaseSettings.from(partial),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('FIREBASE_IOS_APP_ID'),
        ),
      ),
    );
  });

  test('the committed demo flavor sets every key the app reads', () {
    final json = jsonDecode(
      File('flavors/demo/dart_defines.json').readAsStringSync(),
    ) as Map<String, Object?>;
    expect(
      json.keys,
      containsAll(<String>[
        'API_BASE_URL',
        'USE_MOCK_API',
        ...FirebaseSettings.keys,
      ]),
    );
    expect(
      FirebaseSettings.from(json.map((k, v) => MapEntry(k, '$v'))),
      isNull,
      reason: 'the demo flavor has no Firebase project',
    );
  });
}
