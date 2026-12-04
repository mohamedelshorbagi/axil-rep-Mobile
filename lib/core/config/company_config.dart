import 'package:material_ui/material_ui.dart';

import '../auth/field_role.dart';

/// Branding, languages and module switches of the company this build serves,
/// as the BE `GET config` endpoint returns them (proposed contract in
/// docs/INTEGRATION.md until axil-rep-BE AXILR-48 defines the real one).
///
/// Nothing here is hard-coded per company: [CompanyConfig.neutral] is the
/// unbranded look used before the first successful download.
@immutable
class CompanyConfig {
  const CompanyConfig({
    this.names = const {},
    this.logoUrl,
    this.primary,
    this.secondary,
    this.roleColours = const {},
    this.locales = appLocales,
    this.defaultLocale,
    this.modules = const {},
    this.visitRadiusM = defaultVisitRadiusM,
    this.deliveryRadiusM = defaultDeliveryRadiusM,
  });

  /// Medical rep visit check-in zone in metres. ASSUMED 200 m until the BRD
  /// confirms it; each company can change it in its config (`rules`).
  static const defaultVisitRadiusM = 200;

  /// Sales rep check-in zone in metres, at a delivery or a pharmacy visit
  /// (50 m, from the business rules; per company in `rules`).
  static const defaultDeliveryRadiusM = 50;

  /// Languages the app itself is translated into.
  static const appLocales = [Locale('en'), Locale('ar')];

  /// Unbranded fallback: generic name, default colours, both languages.
  static const neutral = CompanyConfig();

  /// Company display name per language code (`en`, `ar`).
  final Map<String, String> names;

  /// HTTPS address of the company logo, if any.
  final Uri? logoUrl;

  /// Brand colour; seeds the colour scheme.
  final Color? primary;

  /// Optional accent colour.
  final Color? secondary;

  /// Per-role brand colour, keyed by [FieldRole]; overrides [primary].
  final Map<FieldRole, Color> roleColours;

  /// Languages this company offers, limited to [appLocales]; never empty.
  final List<Locale> locales;

  /// Language used when the device language is not offered.
  final Locale? defaultLocale;

  /// Module switches; a module that is not listed is on.
  final Map<String, bool> modules;

  /// How far from the doctor a visit check-in counts as on site. Farther is
  /// allowed with a reason and flagged; the BE decides in the end.
  final int visitRadiusM;

  /// How far from the pharmacy a sales rep check-in counts as on site.
  /// Farther is allowed with a reason and flagged to the supervisor.
  final int deliveryRadiusM;

  /// The company name in [locale], falling back to English, then any name.
  String? nameFor(Locale locale) =>
      names[locale.languageCode] ??
      names['en'] ??
      (names.isEmpty ? null : names.values.first);

  /// The brand colour for [role] (or the company colour when no role is
  /// active); null keeps the default scheme.
  Color? seedFor(FieldRole? role) =>
      (role == null ? null : roleColours[role]) ?? primary;

  bool isModuleOn(String module) => modules[module] ?? true;

  /// Reads the BE answer. Unknown or malformed values fall back to the
  /// neutral look rather than failing, so a bad colour never blocks sign-in.
  factory CompanyConfig.fromJson(Map<String, Object?> json) {
    final company = _map(json['company']);
    final theme = _map(json['theme']);
    final roles = _map(theme['roles']);

    final names = <String, String>{
      for (final e in _map(company['name']).entries)
        if (e.value is String && (e.value! as String).trim().isNotEmpty)
          e.key: (e.value! as String).trim(),
    };

    final logo = company['logoUrl'];
    final logoUrl = logo is String ? Uri.tryParse(logo) : null;

    final offered = <Locale>[
      for (final code in _list(json['locales']))
        for (final l in appLocales)
          if (l.languageCode == code) l,
    ];
    final locales = offered.isEmpty ? appLocales : offered.toSet().toList();
    final defaultCode = json['defaultLocale'];
    final defaultLocale = locales
        .where((l) => l.languageCode == defaultCode)
        .firstOrNull;

    return CompanyConfig(
      names: names,
      logoUrl: logoUrl != null && logoUrl.scheme == 'https' ? logoUrl : null,
      primary: parseColour(theme['primary']),
      secondary: parseColour(theme['secondary']),
      roleColours: {
        for (final role in FieldRole.values)
          role: ?parseColour(roles[role.code]),
      },
      locales: locales,
      defaultLocale: defaultLocale,
      modules: {
        for (final e in _map(json['modules']).entries)
          if (e.value is bool) e.key: e.value! as bool,
      },
      visitRadiusM: switch (_map(json['rules'])['visitCheckInRadiusM']) {
        final int m when m > 0 => m,
        _ => defaultVisitRadiusM,
      },
      deliveryRadiusM: switch (_map(json['rules'])['deliveryCheckInRadiusM']) {
        final int m when m > 0 => m,
        _ => defaultDeliveryRadiusM,
      },
    );
  }

  /// `#RRGGBB` (or `RRGGBB`) to an opaque colour; null when malformed.
  static Color? parseColour(Object? value) {
    if (value is! String) return null;
    final hex = value.startsWith('#') ? value.substring(1) : value;
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
    return Color(0xFF000000 | int.parse(hex, radix: 16));
  }

  static Map<String, Object?> _map(Object? value) =>
      value is Map<String, Object?> ? value : const {};

  static List<Object?> _list(Object? value) =>
      value is List<Object?> ? value : const [];
}
