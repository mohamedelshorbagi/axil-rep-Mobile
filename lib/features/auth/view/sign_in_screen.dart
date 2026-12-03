import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/branding_cubit.dart';
import '../../../core/i18n/generated/app_localizations.dart';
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
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(l10n.signInSubtitle),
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
                        Text(
                          _message(l10n, failure),
                          key: const Key('signIn.error'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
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
    final colours = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        children: [
          if (logo != null)
            Image.network(
              logo.toString(),
              height: 72,
              // Offline or broken logo: the name alone is enough.
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            )
          else
            CircleAvatar(
              radius: 36,
              backgroundColor: colours.primary,
              foregroundColor: colours.onPrimary,
              child: Text(
                name!.characters.first,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(color: colours.onPrimary),
              ),
            ),
          if (name != null) ...[
            const SizedBox(height: 12),
            Text(
              name,
              key: const Key('signIn.companyName'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ],
      ),
    );
  }
}
