import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../networking/api_client.dart';
import 'company_config.dart';
import 'settings_store.dart';

/// What the app looks like and which language it speaks.
@immutable
class BrandingState {
  const BrandingState({this.config = CompanyConfig.neutral, this.language});

  final CompanyConfig config;

  /// Language the rep picked in More; null follows the device.
  final Locale? language;

  /// The rep's language if the company still offers it.
  Locale? get effectiveLanguage =>
      language != null && config.locales.contains(language) ? language : null;
}

/// Loads the company config at launch: the cached copy first (works
/// offline), then a fresh one from the BE, which is cached for next time.
/// A failed download keeps the cached or neutral look; it never blocks
/// sign-in.
class BrandingCubit extends Cubit<BrandingState> {
  BrandingCubit({this._api, SettingsStore? store})
    : _store = store ?? InMemorySettingsStore(),
      super(const BrandingState());

  static const configKey = 'company_config';
  static const languageKey = 'language';

  final ApiClient? _api;
  final SettingsStore _store;

  Future<void> load() async {
    final language = await _store.read(languageKey);
    final cached = _decode(await _store.read(configKey));
    if (isClosed) return;
    emit(
      BrandingState(
        config: cached ?? state.config,
        language: language == null ? null : Locale(language),
      ),
    );

    final api = _api;
    if (api == null) return;
    try {
      final body = await api.get('config');
      if (body is! Map<String, Object?>) return;
      final fresh = CompanyConfig.fromJson(body);
      await _store.write(configKey, jsonEncode(body));
      if (!isClosed) {
        emit(BrandingState(config: fresh, language: state.language));
      }
    } on NetworkException {
      // Offline: keep the cached look.
    } on ApiException {
      // BE problem: keep the cached look; the next launch retries.
    } on FormatException {
      // Malformed answer: ignore it.
    }
  }

  /// Picks the app language; null follows the device again.
  Future<void> setLanguage(Locale? language) async {
    emit(BrandingState(config: state.config, language: language));
    await _store.write(languageKey, language?.languageCode);
  }

  static CompanyConfig? _decode(String? raw) {
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      return json is Map<String, Object?> ? CompanyConfig.fromJson(json) : null;
    } on FormatException {
      return null;
    }
  }
}
