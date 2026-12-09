import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/auth/field_role.dart';
import 'core/config/branding_cubit.dart';
import 'core/config/company_config.dart';
import 'core/i18n/generated/app_localizations.dart';
import 'core/sync/sync_cubit.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_cubit.dart';
import 'features/auth/view/sign_in_screen.dart';
import 'features/plan/data/plan_repository.dart';
import 'features/deliveries/sales_services.dart';
import 'features/visits/visit_services.dart';
import 'features/work/work_services.dart';
import 'features/notifications/data/notification_repository.dart';
import 'features/shell/app_shell.dart';

/// Root widget of the field app.
///
/// Branding, languages and module switches come from the BE company config
/// ([BrandingCubit], AXILR-99); the colours follow the active role. Before
/// the first config arrives the app is unbranded.
class FieldApp extends StatefulWidget {
  const FieldApp({
    super.key,
    required this.authCubit,
    required this.syncCubit,
    this.brandingCubit,
    this.planRepository,
    this.visits,
    this.sales,
    this.work,
    this.notifications,
    this.locale,
    this.showMockBanner = false,
  });

  final AuthCubit authCubit;
  final SyncCubit syncCubit;

  /// Company branding and the rep's language; null uses the neutral look.
  final BrandingCubit? brandingCubit;

  /// Weekly plan storage; null keeps the Plan tab as a placeholder.
  final PlanRepository? planRepository;

  /// Medical rep visits (AXILR-82); null keeps Today as a placeholder.
  final VisitServices? visits;

  /// Sales rep day (AXILR-107); null keeps its tabs as placeholders.
  final SalesServices? sales;

  /// My targets and expenses (AXILR-115), both roles; null hides them.
  final WorkServices? work;

  /// Notification inbox and push registration (AXILR-121); null hides them.
  final NotificationRepository? notifications;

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
  late final BrandingCubit _branding;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _branding = widget.brandingCubit ?? BrandingCubit();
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
    // Close only a cubit this widget created.
    if (widget.brandingCubit == null) unawaited(_branding.close());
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
      // Push is asked for after sign-in, never on the sign-in screen.
      unawaited(widget.notifications?.registerDevice(DateTime.now));
    } else if (current is AuthSignedOut && previous is! AuthSignedOut) {
      widget.syncCubit.stop(clearData: current.wipeDevice);
      unawaited(widget.notifications?.stop());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: widget.authCubit),
        BlocProvider.value(value: widget.syncCubit),
        BlocProvider.value(value: _branding),
      ],
      child: Builder(builder: _buildApp),
    );
  }

  Widget _buildApp(BuildContext context) {
    final branding = context.watch<BrandingCubit>().state;
    final config = branding.config;
    // The colours follow the active role; before sign-in, the company's.
    final role = context.select<AuthCubit, FieldRole?>(
      (c) => switch (c.state) {
        AuthSignedIn(:final session) => session.activeRole,
        _ => null,
      },
    );
    return MaterialApp(
      onGenerateTitle: (context) =>
          config.nameFor(Localizations.localeOf(context)) ??
          AppLocalizations.of(context).appTitle,
      // In mock mode the "Demo data" ribbon takes the corner instead.
      debugShowCheckedModeBanner: !widget.showMockBanner,
      theme: AppTheme.forCompany(config, role: role),
      locale: widget.locale ?? branding.effectiveLanguage,
      supportedLocales: config.locales,
      localeResolutionCallback: (device, supported) =>
          resolveLocale(device, config),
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
            planRepository: widget.planRepository,
            visits: widget.visits,
            sales: widget.sales,
            work: widget.work,
            notifications: widget.notifications,
          ),
        },
      ),
    );
  }
}

/// The device language when the company offers it, otherwise the company's
/// default language, otherwise its first one.
@visibleForTesting
Locale resolveLocale(Locale? device, CompanyConfig config) {
  for (final l in config.locales) {
    if (l.languageCode == device?.languageCode) return l;
  }
  return config.defaultLocale ?? config.locales.first;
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
