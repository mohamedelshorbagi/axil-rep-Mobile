import 'package:material_ui/material_ui.dart';

import 'core/i18n/generated/app_localizations.dart';
import 'core/theme/app_theme.dart';

/// Root widget of the field app.
///
/// Branding, locales and module flags will come from the BE company config
/// (AXILR-99); until then the app uses a neutral fallback theme and the
/// device locale, limited to the supported English and Arabic.
class FieldApp extends StatelessWidget {
  const FieldApp({super.key, this.locale});

  /// Forces a locale (used by tests); null follows the device.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.fallback(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        // Material, Cupertino and widget localisations (incl. RTL for ar).
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: const _StartupScreen(),
    );
  }
}

/// Placeholder shown until the sign-in flow (AXILR-44) replaces it.
class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text(AppLocalizations.of(context).loading)),
    );
  }
}
