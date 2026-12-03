import 'package:axil_rep_mobile/app.dart';
import 'package:axil_rep_mobile/core/auth/field_role.dart';
import 'package:axil_rep_mobile/core/config/company_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';

void main() {
  test('reads names, colours per role, languages and modules', () {
    final config = CompanyConfig.fromJson(
      testConfigJson(modules: {'samples': false}),
    );
    expect(config.nameFor(const Locale('en')), 'Test Company');
    expect(config.nameFor(const Locale('ar')), 'شركة الاختبار');
    expect(config.seedFor(null), const Color(0xFF00695C));
    expect(config.seedFor(FieldRole.medical), const Color(0xFF1565C0));
    expect(config.seedFor(FieldRole.sales), const Color(0xFF2E7D32));
    expect(config.locales, const [Locale('en'), Locale('ar')]);
    expect(config.defaultLocale, const Locale('en'));
    expect(config.isModuleOn('samples'), isFalse);
    expect(config.isModuleOn('plan'), isTrue, reason: 'unlisted means on');
  });

  test('bad values fall back to the neutral look instead of failing', () {
    final config = CompanyConfig.fromJson({
      'company': {
        'name': {'en': '  '},
        'logoUrl': 'http://insecure.example.test/logo.png',
      },
      'theme': {
        'primary': 'blue',
        'roles': {'medical_rep': '#12345'},
      },
      'locales': ['fr'],
      'defaultLocale': 'fr',
      'modules': {'samples': 'no'},
    });
    expect(config.nameFor(const Locale('en')), isNull);
    expect(config.logoUrl, isNull, reason: 'only https logos');
    expect(config.seedFor(FieldRole.medical), isNull);
    expect(config.locales, CompanyConfig.appLocales);
    expect(config.defaultLocale, isNull);
    expect(config.isModuleOn('samples'), isTrue);
  });

  test('a missing translation of the name falls back to English', () {
    final config = CompanyConfig.fromJson({
      'company': {
        'name': {'en': 'Only English'},
      },
    });
    expect(config.nameFor(const Locale('ar')), 'Only English');
  });

  test('the neutral config has no company name or colour', () {
    expect(CompanyConfig.neutral.nameFor(const Locale('en')), isNull);
    expect(CompanyConfig.neutral.seedFor(FieldRole.medical), isNull);
  });

  group('language resolution', () {
    final arabicOnly = CompanyConfig.fromJson(
      testConfigJson(locales: ['ar'])..['defaultLocale'] = 'ar',
    );
    final both = CompanyConfig.fromJson(testConfigJson());

    test('uses the device language when the company offers it', () {
      expect(resolveLocale(const Locale('ar', 'EG'), both), const Locale('ar'));
    });

    test('otherwise the company default', () {
      expect(resolveLocale(const Locale('fr'), both), const Locale('en'));
      expect(resolveLocale(const Locale('en'), arabicOnly), const Locale('ar'));
    });
  });
}
