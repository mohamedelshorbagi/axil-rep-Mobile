import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/sync/sync_queue.dart';
import '../../auth/bloc/auth_cubit.dart';

/// Every change not yet accepted by the server: what waits to be sent, what
/// the server changed meanwhile (both versions side by side), and what it
/// refused.
class SyncCentreScreen extends StatelessWidget {
  const SyncCentreScreen({super.key, this.demoTools = false});

  /// Buttons that queue demo changes; mock backend only.
  final bool demoTools;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncCentre)),
      body: BlocBuilder<SyncCubit, SyncStatus>(
        builder: (context, status) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Summary(status: status),
            const SizedBox(height: 8),
            if (status.operations.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  key: const Key('sync.allDone'),
                  child: Text(l10n.syncAllDone),
                ),
              )
            else
              for (final op in status.operations) _OperationTile(op: op),
            if (demoTools) const _DemoTools(),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final last = status.lastSyncedAt;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final problem = switch (status.lastOutcome) {
      SyncOutcome.offline => l10n.syncOffline,
      SyncOutcome.serverError => l10n.syncServerError,
      SyncOutcome.sessionExpired => l10n.syncSessionExpired,
      _ => null,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (status.pendingCount > 0)
              Text(
                l10n.syncPendingCount(status.pendingCount),
                key: const Key('sync.pendingCount'),
                style: theme.textTheme.titleMedium,
              ),
            if (status.needsReviewCount > 0)
              Text(
                l10n.syncNeedsReview(status.needsReviewCount),
                key: const Key('sync.needsReview'),
                style: theme.textTheme.titleMedium,
              ),
            Text(
              last == null
                  ? l10n.syncNeverSynced
                  : l10n.syncLastSynced(
                      DateFormat.yMMMd(locale).add_jm().format(last),
                    ),
              key: const Key('sync.lastSynced'),
            ),
            if (problem != null) ...[
              const SizedBox(height: 8),
              Text(
                problem,
                key: const Key('sync.problem'),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 12),
            if (status.lastOutcome == SyncOutcome.sessionExpired)
              FilledButton(
                key: const Key('sync.signInAgain'),
                onPressed: () {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  context.read<AuthCubit>().signInAgain();
                },
                child: Text(l10n.syncSignInAgain),
              )
            else
              FilledButton.icon(
                key: const Key('sync.now'),
                onPressed: status.syncing
                    ? null
                    : () => context.read<SyncCubit>().syncNow(),
                icon: const Icon(Icons.sync),
                label: Text(status.syncing ? l10n.syncSyncing : l10n.syncNow),
              ),
          ],
        ),
      ),
    );
  }
}

class _OperationTile extends StatelessWidget {
  const _OperationTile({required this.op});

  final SyncOperation op;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cubit = context.read<SyncCubit>();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final (icon, label) = switch (op.status) {
      OperationStatus.pending => (
        Icons.cloud_upload_outlined,
        l10n.syncStatusPending,
      ),
      OperationStatus.conflict => (
        Icons.compare_arrows,
        l10n.syncStatusConflict,
      ),
      OperationStatus.rejected => (Icons.block, l10n.syncStatusRejected),
    };
    final when = DateFormat.yMMMd(locale)
        .add_jm()
        .format(op.createdAt.toLocal());
    return Card(
      key: Key('sync.op.${op.clientId}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Feature tasks give each kind a translated name.
                      Text(op.kind, style: theme.textTheme.titleSmall),
                      Text('$label · $when'),
                      if (op.status == OperationStatus.pending &&
                          op.attempts > 0)
                        Text(l10n.syncAttempts(op.attempts)),
                    ],
                  ),
                ),
              ],
            ),
            if (op.status == OperationStatus.conflict) ...[
              const SizedBox(height: 12),
              _Version(title: l10n.syncYourVersion, json: op.payload),
              const SizedBox(height: 8),
              _Version(
                title: l10n.syncServerVersion,
                json: op.serverVersion ?? 'null',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    key: Key('sync.keepMine.${op.clientId}'),
                    onPressed: () => cubit.keepMine(op.clientId),
                    child: Text(l10n.syncKeepMine),
                  ),
                  OutlinedButton(
                    key: Key('sync.useServer.${op.clientId}'),
                    onPressed: () => cubit.discard(op.clientId),
                    child: Text(l10n.syncUseServer),
                  ),
                ],
              ),
            ],
            if (op.status == OperationStatus.rejected) ...[
              const SizedBox(height: 8),
              if (op.lastError != null)
                Text(
                  l10n.syncReason(op.lastError!),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              const SizedBox(height: 8),
              _Version(title: l10n.syncYourVersion, json: op.payload),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: OutlinedButton(
                  key: Key('sync.discard.${op.clientId}'),
                  onPressed: () => cubit.discard(op.clientId),
                  child: Text(l10n.syncDiscard),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Field-by-field view of one version of a record.
class _Version extends StatelessWidget {
  const _Version({required this.title, required this.json});

  final String title;
  final String json;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final decoded = jsonDecode(json);
    // Voice note audio is not readable text; leave it out.
    final fields = decoded is Map<String, Object?>
        ? decoded.entries.where((e) => e.key != 'simulate' && e.key != 'audio')
        : <MapEntry<String, Object?>>[MapEntry('', decoded)];
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.labelLarge),
            for (final f in fields)
              Text(f.key.isEmpty ? '${f.value}' : '${f.key}: ${f.value}'),
          ],
        ),
      ),
    );
  }
}

class _DemoTools extends StatelessWidget {
  const _DemoTools();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SyncCubit>();
    final now = DateTime.now().toUtc().toIso8601String();
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.syncDemoTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const Key('sync.demo.add'),
            onPressed: () =>
                cubit.enqueue('demo.note', {'text': 'Demo', 'at': now}),
            child: Text(l10n.syncDemoAdd),
          ),
          OutlinedButton(
            key: const Key('sync.demo.conflict'),
            onPressed: () => cubit.enqueue('demo.note', {
              'text': 'Demo',
              'at': now,
              'simulate': 'conflict',
            }),
            child: Text(l10n.syncDemoConflict),
          ),
          OutlinedButton(
            key: const Key('sync.demo.reject'),
            onPressed: () => cubit.enqueue('demo.note', {
              'text': 'Demo',
              'at': now,
              'simulate': 'reject',
            }),
            child: Text(l10n.syncDemoReject),
          ),
        ],
      ),
    );
  }
}
