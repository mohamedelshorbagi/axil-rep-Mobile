import 'dart:convert';

import 'package:axil_rep_mobile/core/config/branding_cubit.dart';
import 'package:axil_rep_mobile/core/config/settings_store.dart';
import 'package:axil_rep_mobile/core/networking/api_client.dart';
import 'package:axil_rep_mobile/core/networking/mock/mock_backend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';

void main() {
  late InMemorySettingsStore store;

  setUp(() => store = InMemorySettingsStore());

  test('downloads the config and caches it for the next launch', () async {
    final cubit = BrandingCubit(api: configApi(testConfigJson()), store: store);
    await cubit.load();
    expect(cubit.state.config.nameFor(const Locale('en')), 'Test Company');
    expect(store.values[BrandingCubit.configKey], isNotNull);

    // Next launch offline: the cached look is used.
    final offline = BrandingCubit(api: configApi(null), store: store);
    await offline.load();
    expect(offline.state.config.nameFor(const Locale('ar')), 'شركة الاختبار');
  });

  test('offline on first launch keeps the neutral look', () async {
    final cubit = BrandingCubit(api: configApi(null), store: store);
    await cubit.load();
    expect(cubit.state.config.nameFor(const Locale('en')), isNull);
  });

  test('a BE error keeps the cached config', () async {
    store.values[BrandingCubit.configKey] = jsonEncode(testConfigJson());
    final failing = ApiClient(
      baseUrl: Uri.parse('https://api.example.test/'),
      httpClient: FakeBackend().client, // has no /config: 404
    );
    final cubit = BrandingCubit(api: failing, store: store);
    await cubit.load();
    expect(cubit.state.config.nameFor(const Locale('en')), 'Test Company');
  });

  test('the picked language is stored and restored', () async {
    final cubit = BrandingCubit(store: store);
    await cubit.setLanguage(const Locale('ar'));
    expect(store.values[BrandingCubit.languageKey], 'ar');

    final next = BrandingCubit(store: store);
    await next.load();
    expect(next.state.effectiveLanguage, const Locale('ar'));

    await next.setLanguage(null);
    expect(store.values.containsKey(BrandingCubit.languageKey), isFalse);
  });

  test('a language the company no longer offers is ignored', () async {
    store.values[BrandingCubit.languageKey] = 'ar';
    final cubit = BrandingCubit(
      api: configApi(testConfigJson(locales: ['en'])),
      store: store,
    );
    await cubit.load();
    expect(cubit.state.language, const Locale('ar'));
    expect(cubit.state.effectiveLanguage, isNull);
  });

  test('the mock backend serves a demo config', () async {
    final mock = MockBackend(latency: Duration.zero);
    final cubit = BrandingCubit(
      api: ApiClient(baseUrl: MockBackend.mockBaseUrl, httpClient: mock.client),
      store: store,
    );
    await cubit.load();
    expect(cubit.state.config.nameFor(const Locale('en')), 'Demo Company');
    expect(cubit.state.config.nameFor(const Locale('ar')), 'شركة تجريبية');
  });

  test('settings in the device database survive sign-out wipe', () async {
    final db = testDatabase();
    addTearDown(db.close);
    final drift = DriftSettingsStore(db);
    await drift.write('language', 'ar');
    await db.clearAll();
    expect(await drift.read('language'), 'ar');
    await drift.write('language', 'en');
    expect(await drift.read('language'), 'en');
    await drift.write('language', null);
    expect(await drift.read('language'), isNull);
  });
}
