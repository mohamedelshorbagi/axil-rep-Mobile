import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/field_role.dart';
import '../../core/auth/session.dart';
import '../../core/i18n/generated/app_localizations.dart';
import '../auth/bloc/auth_cubit.dart';
import 'shell_tab.dart';

/// Account, role switch (only for users holding both roles) and sign out.
class MoreTab extends StatelessWidget {
  const MoreTab({super.key, required this.session});

  final Session session;

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AuthCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOutConfirmTitle),
        content: Text(l10n.signOutConfirmBody),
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
