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
import 'three_week_screen.dart';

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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.planWeekOf(range),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      TextButton.icon(
                        key: const Key('plan.threeWeeks'),
                        onPressed: () =>
                            PlanScreen.open(context, const ThreeWeekScreen()),
                        icon: const Icon(Icons.calendar_view_week_outlined),
                        label: Text(l10n.planThreeWeeks),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (plan == null)
                    _NoPlan(range: range, canCopy: state.thisWeek != null)
                  else ...[
                    if (state.edit case final edit?) ...[
                      _ManagerEditCard(edit: edit, accounts: state.accounts),
                      const SizedBox(height: 12),
                    ],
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
                  if (demoTools &&
                      plan != null &&
                      (state.status == PlanStatus.submitted ||
                          state.status == PlanStatus.approved) &&
                      !state.waitingToSend) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton(
                        key: const Key('plan.demo.edit'),
                        onPressed: () async {
                          try {
                            await context.read<PlanCubit>().demoEdit();
                          } on NetworkException {
                            // Offline demo: nothing to do.
                          } on ApiException {
                            // The plan has not reached the mock yet.
                          }
                        },
                        child: Text(l10n.planDemoEdit),
                      ),
                    ),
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
  const _NoPlan({required this.range, required this.canCopy});

  final String range;

  /// This week has a plan that can be copied.
  final bool canCopy;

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
              if (canCopy)
                ListTile(
                  key: const Key('plan.copyWeek'),
                  leading: const Icon(Icons.copy_all_outlined),
                  title: Text(l10n.planCopyWeek),
                  subtitle: Text(l10n.planCopyWeekSub),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await cubit.copyThisWeek();
                    if (context.mounted) {
                      await PlanScreen.open(context, const PlanEditorScreen());
                    }
                  },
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
            await showPlanDay(context, d, state.accounts);
          }
        },
      ),
    );
  }
}

/// The manager changed the plan (G6): what changed, until the rep
/// dismisses it.
class _ManagerEditCard extends StatelessWidget {
  const _ManagerEditCard({required this.edit, required this.accounts});

  final ManagerEdit edit;
  final Map<String, PlanAccount> accounts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final scheme = Theme.of(context).colorScheme;
    String change(PlanChange c) {
      String t(int? m) => m == null ? '' : formatMinutes(m);
      return switch (c.kind) {
        PlanChangeKind.added => l10n.planChangeAdded(t(c.to)),
        PlanChangeKind.removed => l10n.planChangeRemoved(t(c.from)),
        PlanChangeKind.moved => l10n.planChangeMoved(t(c.from), t(c.to)),
      };
    }

    return Container(
      key: const Key('plan.managerEdit'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.manage_accounts_outlined,
                color: scheme.onTertiaryContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.planManagerEdited,
                  style: TextStyle(
                    color: scheme.onTertiaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (edit.note case final note?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                note,
                key: const Key('plan.managerEdit.note'),
                style: TextStyle(color: scheme.onTertiaryContainer),
              ),
            ),
          for (final (i, c) in edit.changes.indexed)
            Padding(
              key: Key('plan.managerEdit.change.$i'),
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${dayLabel(context, c.date)} · '
                '${accounts[c.accountId]?.name(locale) ?? c.accountId} · '
                '${change(c)}',
                style: TextStyle(color: scheme.onTertiaryContainer),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              key: const Key('plan.managerEdit.dismiss'),
              onPressed: () => context.read<PlanCubit>().dismissEdit(),
              child: Text(l10n.planGotIt),
            ),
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
