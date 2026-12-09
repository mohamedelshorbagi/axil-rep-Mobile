import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/field_role.dart';
import '../../core/auth/session.dart';
import '../../core/config/branding_cubit.dart';
import '../../core/i18n/generated/app_localizations.dart';
import '../../core/sync/sync_cubit.dart';
import '../../core/theme/field_palette.dart';
import '../../shared/widgets/field_card.dart';
import '../../shared/widgets/initials_avatar.dart';
import '../../shared/widgets/menu_row.dart';
import '../auth/bloc/auth_cubit.dart';
import '../doctors/view/visit_history_screen.dart';
import '../sync/view/sync_centre_screen.dart';
import '../visits/visit_services.dart';
import '../work/view/expenses_screen.dart';
import '../work/view/targets_screen.dart';
import '../work/work_services.dart';
import '../notifications/data/notification_repository.dart';
import 'shell_tab.dart';

/// Account, sync centre, role switch (only for users holding both roles) and
/// sign out.
class MoreTab extends StatelessWidget {
  const MoreTab({
    super.key,
    required this.session,
    this.demoTools = false,
    this.visits,
    this.work,
    this.notifications,
    this.onOpenNotifications,
  });

  final Session session;
  final bool demoTools;

  /// Medical rep visits; with My doctors it adds Visit history (MR-14).
  final VisitServices? visits;

  /// My targets and expenses (AXILR-115), for both roles.
  final WorkServices? work;

  /// The notification inbox (AXILR-121); null hides its row.
  final NotificationRepository? notifications;
  final VoidCallback? onOpenNotifications;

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
    final p = context.palette;
    final roles = session.profile.fieldRoles;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        FieldCard(
          child: Row(
            children: [
              InitialsAvatar(session.profile.name, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.profile.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    Text(
                      roleLabel(l10n, session.activeRole),
                      style: TextStyle(fontSize: 12, color: p.ink6),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        BlocBuilder<SyncCubit, SyncStatus>(
          builder: (context, status) => MenuList(
            children: [
              if ((notifications, onOpenNotifications) case (
                final repo?,
                final open?,
              ))
                _NotificationsRow(
                  repository: repo,
                  roleCode: session.activeRole.code,
                  onTap: open,
                ),
              if (visits?.doctors != null &&
                  session.activeRole == FieldRole.medical)
                MenuRow(
                  key: const Key('more.visitHistory'),
                  icon: Icons.history,
                  title: l10n.historyTitle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => VisitHistoryScreen(services: visits!),
                    ),
                  ),
                ),
              if (work case final work?) ...[
                MenuRow(
                  key: const Key('more.targets'),
                  icon: Icons.track_changes_outlined,
                  title: l10n.targetsTitle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TargetsScreen(
                        services: work,
                        roleCode: session.activeRole.code,
                      ),
                    ),
                  ),
                ),
                MenuRow(
                  key: const Key('more.expenses'),
                  icon: Icons.receipt_long_outlined,
                  title: l10n.expensesTitle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ExpensesScreen(services: work),
                    ),
                  ),
                ),
              ],
              MenuRow(
                key: const Key('more.syncCentre'),
                icon: Icons.sync,
                title: l10n.syncCentre,
                subtitle: status.needsReviewCount > 0
                    ? l10n.syncNeedsReview(status.needsReviewCount)
                    : status.pendingCount > 0
                    ? l10n.syncPendingCount(status.pendingCount)
                    : l10n.syncAllDone,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SyncCentreScreen(demoTools: demoTools),
                  ),
                ),
              ),
              MenuRow(
                key: const Key('more.signOut'),
                icon: Icons.logout,
                mutedIcon: true,
                title: l10n.signOut,
                trailing: const SizedBox.shrink(),
                onTap: () => _confirmSignOut(context),
              ),
            ],
          ),
        ),
        if (roles.length > 1) ...[
          const SizedBox(height: 8),
          SectionHeader(l10n.workingAs),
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
      ],
    );
  }
}

/// The inbox row with the unread count (F-03).
class _NotificationsRow extends StatefulWidget {
  const _NotificationsRow({
    required this.repository,
    required this.roleCode,
    required this.onTap,
  });

  final NotificationRepository repository;
  final String roleCode;
  final VoidCallback onTap;

  @override
  State<_NotificationsRow> createState() => _NotificationsRowState();
}

class _NotificationsRowState extends State<_NotificationsRow> {
  late Stream<int> _unread = widget.repository.watchUnread(widget.roleCode);

  @override
  void didUpdateWidget(_NotificationsRow old) {
    super.didUpdateWidget(old);
    if (old.roleCode != widget.roleCode) {
      _unread = widget.repository.watchUnread(widget.roleCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<int>(
      stream: _unread,
      builder: (context, snap) {
        final count = snap.data ?? 0;
        return MenuRow(
          key: const Key('more.notifications'),
          icon: Icons.notifications_none,
          title: l10n.notificationsTitle,
          subtitle: count > 0 ? l10n.notificationsUnread(count) : null,
          subtitleKey: const Key('more.notifications.unread'),
          onTap: widget.onTap,
        );
      },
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
          SectionHeader(l10n.language),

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
