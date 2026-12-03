import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../../core/sync/sync_engine.dart';
import 'sync_centre_screen.dart';

/// App-bar indicator of the sync state; opens the sync centre.
class SyncStatusButton extends StatelessWidget {
  const SyncStatusButton({super.key, this.demoTools = false});

  final bool demoTools;

  /// Icon name exposed for tests and accessibility.
  static (IconData, String) iconFor(SyncStatus s) {
    if (s.syncing) return (Icons.sync, 'syncing');
    if (s.lastOutcome == SyncOutcome.sessionExpired) {
      return (Icons.lock_clock, 'sessionExpired');
    }
    if (s.needsReviewCount > 0) return (Icons.sync_problem, 'needsReview');
    if (s.pendingCount > 0) {
      return s.lastOutcome == SyncOutcome.offline ||
              s.lastOutcome == SyncOutcome.serverError
          ? (Icons.cloud_off, 'offline')
          : (Icons.cloud_upload_outlined, 'pending');
    }
    return (Icons.cloud_done_outlined, 'synced');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<SyncCubit, SyncStatus>(
      builder: (context, status) {
        final (icon, state) = iconFor(status);
        final count = status.operations.length;
        final tooltip = switch (state) {
          'syncing' => l10n.syncSyncing,
          'sessionExpired' => l10n.syncSessionExpired,
          'needsReview' => l10n.syncNeedsReview(status.needsReviewCount),
          'synced' => l10n.syncAllDone,
          _ => l10n.syncPendingCount(status.pendingCount),
        };
        return IconButton(
          key: Key('sync.status.$state'),
          tooltip: tooltip,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SyncCentreScreen(demoTools: demoTools),
            ),
          ),
          icon: Badge(
            isLabelVisible: count > 0,
            label: Text('$count'),
            child: Icon(icon),
          ),
        );
      },
    );
  }
}
