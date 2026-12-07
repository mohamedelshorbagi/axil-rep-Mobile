import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/branding_cubit.dart';
import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';
import '../../../shared/widgets/hero_card.dart';
import '../../../shared/widgets/info_banner.dart';
import '../bloc/auth_cubit.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().signIn(_identifier.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AuthCubit>().state;
    final submitting = state is AuthSignedOut && state.submitting;
    final failure = state is AuthSignedOut ? state.failure : null;
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _CompanyHeader(),
                      Text(
                        l10n.signInTitle,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: context.palette.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.signInSubtitle,
                        style: TextStyle(color: context.palette.ink6),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        key: const Key('signIn.identifier'),
                        controller: _identifier,
                        enabled: !submitting,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [
                          AutofillHints.username,
                          AutofillHints.telephoneNumber,
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.identifierLabel,
                        ),
                        validator: required,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const Key('signIn.password'),
                        controller: _password,
                        enabled: !submitting,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        decoration: InputDecoration(
                          labelText: l10n.passwordLabel,
                        ),
                        validator: required,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      if (failure != null) ...[
                        const SizedBox(height: 16),
                        InfoBanner(
                          text: _message(l10n, failure),
                          textKey: const Key('signIn.error'),
                          tone: BannerTone.error,
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton(
                        key: const Key('signIn.submit'),
                        onPressed: submitting ? null : _submit,
                        child: submitting
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l10n.signInButton),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _message(AppLocalizations l10n, AuthFailure failure) =>
      switch (failure) {
        AuthFailure.invalidCredentials => l10n.errorInvalidCredentials,
        AuthFailure.tooManyAttempts => l10n.errorTooManyAttempts,
        AuthFailure.network => l10n.errorNetwork,
        AuthFailure.notFieldUser => l10n.errorNotFieldUser,
        AuthFailure.unexpected => l10n.errorUnexpected,
      };
}

/// Company logo and name from the company config; nothing before the first
/// config arrives.
class _CompanyHeader extends StatelessWidget {
  const _CompanyHeader();

  @override
  Widget build(BuildContext context) {
    final config = context.watch<BrandingCubit>().state.config;
    final name = config.nameFor(Localizations.localeOf(context));
    final logo = config.logoUrl;
    if (name == null && logo == null) return const SizedBox.shrink();
    final p = context.palette;
    // The prototype's sign-in hero: company mark on the dark brand surface.
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: HeroSurface(
        borderRadius: BorderRadius.circular(28),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: p.pri,
                borderRadius: BorderRadius.circular(22),
              ),
              child: logo != null
                  ? Image.network(
                      logo.toString(),
                      fit: BoxFit.contain,
                      // Offline or broken logo: the name alone is enough.
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    )
                  : Text(
                      name!.characters.first,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: p.on,
                      ),
                    ),
            ),
            if (name != null) ...[
              const SizedBox(height: 14),
              Text(
                name,
                key: const Key('signIn.companyName'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
