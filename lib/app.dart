import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/i18n/generated/app_localizations.dart';
import 'core/sync/sync_cubit.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_cubit.dart';
import 'features/auth/view/sign_in_screen.dart';
import 'features/shell/app_shell.dart';

/// Root widget of the field app.
///
/// Branding, locales and module flags will come from the BE company config
/// (AXILR-99); until then the app uses a neutral fallback theme and the
/// device locale, limited to the supported English and Arabic.
class FieldApp extends StatefulWidget {
  const FieldApp({
    super.key,
    required this.authCubit,
    required this.syncCubit,
    this.locale,
    this.showMockBanner = false,
  });

  final AuthCubit authCubit;
  final SyncCubit syncCubit;

  /// Forces a locale (used by tests); null follows the device.
  final Locale? locale;

  /// Marks every screen as demo data when the mock BE is in use; also shows
  /// the demo tools in the sync centre.
  final bool showMockBanner;

  @override
  State<FieldApp> createState() => _FieldAppState();
}

class _FieldAppState extends State<FieldApp> with WidgetsBindingObserver {
  late AuthState _authState;
  late final StreamSubscription<AuthState> _authSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The session may already be restored before the first frame.
    _authState = widget.authCubit.state;
    _onAuth(null, _authState);
    _authSub = widget.authCubit.stream.listen((state) {
      final previous = _authState;
      _authState = state;
      _onAuth(previous, state);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_authSub.cancel());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) widget.syncCubit.onResumed();
  }

  /// Sync runs only while a rep is signed in. Signing out on purpose wipes
  /// the device; a session that merely ended keeps unsynced work.
  void _onAuth(AuthState? previous, AuthState current) {
    if (current is AuthSignedIn &&
        (previous is! AuthSignedIn ||
            previous.session.profile.id != current.session.profile.id)) {
      widget.syncCubit.start(current.session.profile.id);
    } else if (current is AuthSignedOut && previous is! AuthSignedOut) {
      widget.syncCubit.stop(clearData: current.wipeDevice);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: widget.authCubit),
        BlocProvider.value(value: widget.syncCubit),
      ],
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        // In mock mode the "Demo data" ribbon takes the corner instead.
        debugShowCheckedModeBanner: !widget.showMockBanner,
        theme: AppTheme.fallback(),
        locale: widget.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          // Material, Cupertino and widget localisations (incl. RTL for ar).
          ...GlobalMaterialLocalizations.delegates,
        ],
        builder: widget.showMockBanner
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
            AuthSignedIn(:final session) => AppShell(
              session: session,
              demoTools: widget.showMockBanner,
            ),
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
