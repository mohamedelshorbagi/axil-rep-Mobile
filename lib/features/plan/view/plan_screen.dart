import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/networking/api_client.dart';
import '../../../core/sync/sync_cubit.dart';
import '../bloc/plan_cubit.dart';
import '../data/plan_models.dart';
import '../data/plan_repository.dart';
import 'plan_editor_screen.dart';
import 'plan_options_screen.dart';
import 'plan_review_screen.dart';
import 'plan_widgets.dart';

/// Plan tab of the medical rep (MR-01): next week's plan and its status.
class PlanTab extends StatelessWidget {
  const PlanTab({super.key, required this.repository, this.demoTools = false});

  final PlanRepository repository;

  /// Demo decision buttons; mock backend only.
  final bool demoTools;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        PlanCubit(repo: repository, sync: context.read<SyncCubit>()),
    child: PlanScreen(demoTools: demoTools),
  );
}

/// Next week's plan; the cubit comes from the caller.
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key, this.demoTools = false});

  final bool demoTools;

  static Future<void> open(BuildContext context, Widget screen) {
    final cubit = context.read<PlanCubit>();
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(value: cubit, child: screen),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<PlanCubit, PlanState>(
      builder: (context, state) {
        // The local store answers almost at once; show nothing meanwhile.
        if (!state.loaded) return const SizedBox.shrink();
        final plan = state.plan;
        final range = weekRange(context, state.weekStart);
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l10n.planWeekOf(range),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  if (plan == null)
                    _NoPlan(range: range)
                  else ...[
                    _StatusBanner(state: state),
                    const SizedBox(height: 12),
                    PlanStats(plan: plan, accounts: state.accounts),
                    const SizedBox(height: 12),
                    for (var i = 0; i < plan.days.length; i++)
                      _DayTile(state: state, day: i),
                  ],
                  if (demoTools &&
                      state.status == PlanStatus.submitted &&
                      !state.waitingToSend) ...[
                    const SizedBox(height: 16),
                    _DemoDecision(),
                  ],
                ],
              ),
            ),
            if (plan != null && state.editable) _Actions(state: state),
          ],
        );
      },
    );
  }
}

class _NoPlan extends StatelessWidget {
  const _NoPlan({required this.range});

  final String range;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PlanCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.event_note_outlined, size: 40),
                const SizedBox(height: 8),
                Text(
                  l10n.planNoPlanTitle(range),
                  key: const Key('plan.empty'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(l10n.planNoPlanBody, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              ListTile(
                key: const Key('plan.autoOptions'),
                leading: const Icon(Icons.route_outlined),
                title: Text(l10n.planAutoOptions),
                subtitle: Text(l10n.planAutoOptionsSub),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    PlanScreen.open(context, const PlanOptionsScreen()),
              ),
              ListTile(
                key: const Key('plan.fromScratch'),
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.planFromScratch),
                subtitle: Text(l10n.planFromScratchSub),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  await cubit.startBlank();
                  if (context.mounted) {
                    await PlanScreen.open(context, const PlanEditorScreen());
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.state});

  final PlanState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (IconData icon, String text, Color bg, Color fg) = switch (state) {
      PlanState(status: PlanStatus.draft, sentBefore: true) => (
        Icons.edit_note,
        l10n.planStatusDraftResubmit,
        scheme.surfaceContainerHighest,
        scheme.onSurface,
      ),
      PlanState(status: PlanStatus.draft) => (
        Icons.edit_note,
        l10n.planStatusDraft,
        scheme.surfaceContainerHighest,
        scheme.onSurface,
      ),
      PlanState(status: PlanStatus.submitted, waitingToSend: true) => (
        Icons.cloud_upload_outlined,
        l10n.planStatusWaitingToSend,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      PlanState(status: PlanStatus.submitted) => (
        Icons.schedule,
        l10n.planStatusSubmitted,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      PlanState(status: PlanStatus.approved) => (
        Icons.check_circle_outline,
        l10n.planStatusApproved,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      _ => (
        Icons.undo,
        l10n.planStatusRejected,
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
    };
    final reason = state.reason;
    return Container(
      key: Key('plan.status.${state.status.name}'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: TextStyle(color: fg)),
                if (reason != null && reason.isNotEmpty)
                  Text(
                    reason,
                    key: const Key('plan.reason'),
                    style: TextStyle(color: fg, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({required this.state, required this.day});

  final PlanState state;
  final int day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final d = state.plan!.days[day];
    final names = d.countedVisits
        .take(3)
        .map((v) => state.accounts[v.accountId]?.name(locale) ?? v.accountId)
        .join(locale.languageCode == 'ar' ? '، ' : ', ');
    final offHours = d.countedVisits
        .where(
          (v) => state.accounts[v.accountId]?.isOffHours(v.minutes) ?? false,
        )
        .length;
    return Card(
      child: ListTile(
        key: Key('plan.day.$day'),
        title: Text(dayLabel(context, d.date)),
        subtitle: Text(
          d.type == DayType.field
              ? [
                  l10n.planVisitCount(d.visits.length),
                  if (names.isNotEmpty) names,
                ].join(' · ')
              : dayTypeLabel(l10n, d.type),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: offHours > 0
            ? Icon(
                Icons.schedule,
                color: Theme.of(context).colorScheme.error,
                semanticLabel: l10n.planOutsideHours,
              )
            : null,
        onTap: () async {
          if (state.editable) {
            await context.read<PlanCubit>().beginEdit();
            if (context.mounted) {
              await PlanScreen.open(context, PlanEditorScreen(initialDay: day));
            }
          } else {
            await _showDay(context, d);
          }
        },
      ),
    );
  }

  Future<void> _showDay(BuildContext context, PlanDay d) {
    final locale = Localizations.localeOf(context);
    return showModalBottomSheet<void>(
      context: context,
      builder: (_) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            dayLabel(context, d.date),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final (i, v) in d.countedVisits.indexed)
            ListTile(
              leading: VisitMarker(
                n: i + 1,
                offHours:
                    state.accounts[v.accountId]?.isOffHours(v.minutes) ?? false,
              ),
              title: Text(
                state.accounts[v.accountId]?.name(locale) ?? v.accountId,
              ),
              trailing: TimeText(v.minutes),
            ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.state});

  final PlanState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PlanCubit>();
    final canSubmit = state.status == PlanStatus.draft;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('plan.edit'),
                onPressed: () async {
                  await cubit.beginEdit();
                  if (context.mounted) {
                    await PlanScreen.open(context, const PlanEditorScreen());
                  }
                },
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.planEdit),
              ),
            ),
            if (canSubmit) ...[
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  key: const Key('plan.submit'),
                  onPressed: () =>
                      PlanScreen.open(context, const PlanReviewScreen()),
                  icon: const Icon(Icons.send),
                  label: Text(
                    state.sentBefore ? l10n.planResubmit : l10n.planSubmit,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Mock backend only: lets a demo play the manager's part.
class _DemoDecision extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PlanCubit>();
    Future<void> decide({required bool approve}) async {
      try {
        await cubit.demoDecide(
          approve: approve,
          reason: approve ? null : l10n.planDemoRejectReason,
        );
      } on NetworkException {
        // Offline demo: nothing to do.
      } on ApiException {
        // The plan has not reached the mock yet.
      }
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton(
          key: const Key('plan.demo.approve'),
          onPressed: () => decide(approve: true),
          child: Text(l10n.planDemoApprove),
        ),
        OutlinedButton(
          key: const Key('plan.demo.reject'),
          onPressed: () => decide(approve: false),
          child: Text(l10n.planDemoReject),
        ),
      ],
    );
  }
}
