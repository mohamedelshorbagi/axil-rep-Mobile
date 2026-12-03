import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/i18n/generated/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_cubit.dart';
import 'features/auth/view/sign_in_screen.dart';
import 'features/shell/app_shell.dart';

/// Root widget of the field app.
///
/// Branding, locales and module flags will come from the BE company config
/// (AXILR-99); until then the app uses a neutral fallback theme and the
/// device locale, limited to the supported English and Arabic.
class FieldApp extends StatelessWidget {
  const FieldApp({
    super.key,
    required this.authCubit,
    this.locale,
    this.showMockBanner = false,
  });

  final AuthCubit authCubit;

  /// Forces a locale (used by tests); null follows the device.
  final Locale? locale;

  /// Marks every screen as demo data when the mock BE is in use.
  final bool showMockBanner;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: authCubit,
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        theme: AppTheme.fallback(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          // Material, Cupertino and widget localisations (incl. RTL for ar).
          ...GlobalMaterialLocalizations.delegates,
        ],
        builder: showMockBanner
            ? (context, child) => Banner(
                key: const Key('app.mockBanner'),
                message: AppLocalizations.of(context).mockBanner,
                location: BannerLocation.topEnd,
                child: child ?? const SizedBox.shrink(),
              )
            : null,
        home: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) => switch (state) {
            AuthRestoring() => const _StartupScreen(),
            AuthSignedOut() => const SignInScreen(),
            AuthSignedIn(:final session) => AppShell(session: session),
          },
        ),
      ),
    );
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text(AppLocalizations.of(context).loading)),
    );
  }
}
