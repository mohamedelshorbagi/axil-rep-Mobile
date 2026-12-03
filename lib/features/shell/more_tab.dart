import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/field_role.dart';
import '../../core/auth/session.dart';
import '../../core/config/branding_cubit.dart';
import '../../core/i18n/generated/app_localizations.dart';
import '../../core/sync/sync_cubit.dart';
import '../auth/bloc/auth_cubit.dart';
import '../sync/view/sync_centre_screen.dart';
import 'shell_tab.dart';

/// Account, sync centre, role switch (only for users holding both roles) and
/// sign out.
class MoreTab extends StatelessWidget {
  const MoreTab({super.key, required this.session, this.demoTools = false});

  final Session session;
  final bool demoTools;

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AuthCubit>();
    // Signing out deletes this rep's data from the phone, unsent work too.
    final unsynced = context.read<SyncCubit>().state.operations.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOutConfirmTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.signOutConfirmBody),
            if (unsynced > 0) ...[
              const SizedBox(height: 12),
              Text(
                l10n.signOutUnsyncedWarning(unsynced),
                key: const Key('more.signOut.unsyncedWarning'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('more.signOut.confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (ok ?? false) await cubit.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final roles = session.profile.fieldRoles;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(session.profile.name),
          subtitle: Text(roleLabel(l10n, session.activeRole)),
        ),
        BlocBuilder<SyncCubit, SyncStatus>(
          builder: (context, status) => ListTile(
            key: const Key('more.syncCentre'),
            leading: const Icon(Icons.sync),
            title: Text(l10n.syncCentre),
            subtitle: Text(
              status.needsReviewCount > 0
                  ? l10n.syncNeedsReview(status.needsReviewCount)
                  : status.pendingCount > 0
                  ? l10n.syncPendingCount(status.pendingCount)
                  : l10n.syncAllDone,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SyncCentreScreen(demoTools: demoTools),
              ),
            ),
          ),
        ),
        if (roles.length > 1) ...[
          const SizedBox(height: 16),
          Text(l10n.workingAs, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<FieldRole>(
            key: const Key('more.roleSwitch'),
            segments: [
              for (final r in roles)
                ButtonSegment(value: r, label: Text(roleLabel(l10n, r))),
            ],
            selected: {session.activeRole},
            onSelectionChanged: (s) =>
                context.read<AuthCubit>().switchRole(s.single),
          ),
        ],
        const _LanguagePicker(),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          key: const Key('more.signOut'),
          onPressed: () => _confirmSignOut(context),
          icon: const Icon(Icons.logout),
          label: Text(l10n.signOut),
        ),
      ],
    );
  }
}

/// App language: the phone's, or one the company offers. Hidden when the
/// company offers a single language.
class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker();

  static const _system = 'system';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final branding = context.watch<BrandingCubit>().state;
    final offered = branding.config.locales;
    if (offered.length < 2) return const SizedBox.shrink();
    String name(Locale l) => switch (l.languageCode) {
      'ar' => l10n.languageArabic,
      _ => l10n.languageEnglish,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.language, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            key: const Key('more.language'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: _system, label: Text(l10n.languageSystem)),
              for (final l in offered)
                ButtonSegment(value: l.languageCode, label: Text(name(l))),
            ],
            selected: {branding.effectiveLanguage?.languageCode ?? _system},
            onSelectionChanged: (s) => context
                .read<BrandingCubit>()
                .setLanguage(s.single == _system ? null : Locale(s.single)),
          ),
        ],
      ),
    );
  }
}
