import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';
import '../../../core/networking/api_client.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/menu_row.dart';
import '../../../shared/widgets/status_chip.dart';
import '../bloc/plan_cubit.dart';
import '../data/plan_models.dart';
import '../data/plan_repository.dart';
import 'plan_editor_screen.dart';
import 'plan_options_screen.dart';
import 'plan_review_screen.dart';
import 'plan_widgets.dart';

/// Plan tab of the medical rep (MR-01): last, this and next week.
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

/// The three weeks of the plan (MR-01): last week, this week and next
/// week as tabs. The cubit comes from the caller.
class PlanScreen extends StatefulWidget {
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
  State<PlanScreen> createState() => _PlanScreenState();
}

/// Which of the three weeks the tab shows.
enum PlanWeek { last, current, next }

class _PlanScreenState extends State<PlanScreen> {
  // Planning next week is what the tab is for, so it opens there.
  PlanWeek _week = PlanWeek.next;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return BlocBuilder<PlanCubit, PlanState>(
      builder: (context, state) {
        // The local store answers almost at once; show nothing meanwhile.
        if (!state.loaded) return const SizedBox.shrink();
        final start = switch (_week) {
          PlanWeek.last => state.lastWeekStart,
          PlanWeek.current => state.thisWeekStart,
          PlanWeek.next => state.weekStart,
        };
        final next = _week == PlanWeek.next;
        return Column(
          children: [
            Expanded(
              child: ListView(
                key: const Key('plan.list'),
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l10n.planWeekTitle(weekNumber(start)),
                    key: const Key('plan.title'),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _WeekTabs(
                    state: state,
                    selected: _week,
                    onSelect: (w) => setState(() => _week = w),
                  ),
                  const SizedBox(height: 14),
                  if (next)
                    ..._nextWeek(context, state)
                  else
                    ..._pastWeek(
                      context,
                      state,
                      _week == PlanWeek.last ? state.lastWeek : state.thisWeek,
                    ),
                ],
              ),
            ),
            if (next && state.plan != null && state.editable)
              _Actions(state: state),
          ],
        );
      },
    );
  }

  /// Last week or this week, as the server has them; read-only.
  List<Widget> _pastWeek(
    BuildContext context,
    PlanState state,
    ServerPlan? week,
  ) {
    final l10n = AppLocalizations.of(context);
    final id = _week == PlanWeek.last ? 'last' : 'this';
    if (week == null) {
      return [
        EmptyState(
          key: Key('plan.week.$id.none'),
          icon: Icons.event_busy_outlined,
          title: l10n.planWeekNone,
          message: l10n.planWeekNoneHelp,
        ),
      ];
    }
    final plan = week.plan;
    final visits = plan.visits;
    final done = visits.where((v) => v.outcome == VisitOutcome.done).length;
    final missed = visits.where((v) => v.outcome == VisitOutcome.missed).length;
    final banner = switch ((_week, week.status)) {
      (PlanWeek.last, _) => InfoBanner(
        key: const Key('plan.week.last.banner'),
        tone: BannerTone.ok,
        icon: Icons.check_circle_outline,
        text: [
          l10n.planWeekClosed(done, visits.length),
          if (missed > 0) l10n.planWeekMissed(missed),
        ].join(', '),
      ),
      (_, PlanStatus.approved) => InfoBanner(
        key: const Key('plan.week.this.banner'),
        tone: BannerTone.ok,
        icon: Icons.lock_outline,
        text: l10n.planWeekRunning,
      ),
      (_, final status) => InfoBanner(
        key: const Key('plan.week.this.banner'),
        tone: BannerTone.info,
        text: planStatusLabel(l10n, status),
      ),
    };
    return [
      banner,
      const SizedBox(height: 12),
      if (_week == PlanWeek.current)
        if (state.coreRate case final rate?) ...[
          InfoBanner(
            key: const Key('plan.coreRate'),
            tone: BannerTone.info,
            icon: Icons.track_changes,
            text: l10n.planCoreRate(
              rate.actual,
              rate.target,
              rate.achievement == null ? '—' : '${rate.achievement}%',
            ),
          ),
          const SizedBox(height: 12),
        ],
      PlanStats(plan: plan, accounts: state.accounts),
      const SizedBox(height: 12),
      MenuList(
        children: [
          for (final (i, d) in plan.days.indexed)
            _DayRow(
              key: Key('plan.week.$id.day.$i'),
              day: d,
              state: state,
              past: true,
            ),
        ],
      ),
    ];
  }

  /// Next week: the plan being made and its status with the manager.
  List<Widget> _nextWeek(BuildContext context, PlanState state) {
    final l10n = AppLocalizations.of(context);
    final plan = state.plan;
    final range = weekRange(context, state.weekStart);
    return [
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
        MenuList(
          children: [
            for (final (i, d) in plan.days.indexed)
              _DayRow(
                key: Key('plan.day.$i'),
                day: d,
                state: state,
                past: false,
                onEdit: state.editable
                    ? () async {
                        await context.read<PlanCubit>().beginEdit();
                        if (context.mounted) {
                          await PlanScreen.open(
                            context,
                            PlanEditorScreen(initialDay: i),
                          );
                        }
                      }
                    : null,
              ),
          ],
        ),
      ],
      if (widget.demoTools &&
          state.status == PlanStatus.submitted &&
          !state.waitingToSend) ...[
        const SizedBox(height: 16),
        _DemoDecision(),
      ],
      if (widget.demoTools &&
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
    ];
  }
}

/// Last week, This week, Next week, each with its dates (`.segm`).
class _WeekTabs extends StatelessWidget {
  const _WeekTabs({
    required this.state,
    required this.selected,
    required this.onSelect,
  });

  final PlanState state;
  final PlanWeek selected;
  final ValueChanged<PlanWeek> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    Widget tab(PlanWeek w, String id, String label, DateTime start) {
      final on = w == selected;
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          child: InkWell(
            key: Key('plan.tab.$id'),
            borderRadius: BorderRadius.circular(12),
            onTap: () => onSelect(w),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              decoration: BoxDecoration(
                color: on ? p.surf : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: on
                    ? [
                        BoxShadow(
                          color: p.ink.withValues(alpha: 0.08),
                          blurRadius: 6,
                          offset: const Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                      color: on ? p.txt : p.ink7,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    weekRange(context, start),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: p.ink6),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      key: const Key('plan.tabs'),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.surf2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          tab(PlanWeek.last, 'last', l10n.planLastWeek, state.lastWeekStart),
          tab(PlanWeek.current, 'this', l10n.planThisWeek, state.thisWeekStart),
          tab(PlanWeek.next, 'next', l10n.planNextWeek, state.weekStart),
        ],
      ),
    );
  }
}

/// One day of a week (MR-01 day row): date box, visits and the first
/// doctors; opens the day sheet.
class _DayRow extends StatelessWidget {
  const _DayRow({
    super.key,
    required this.day,
    required this.state,
    required this.past,
    this.onEdit,
  });

  final PlanDay day;
  final PlanState state;

  /// This week or last week: counts visits done instead of kilometres.
  final bool past;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final p = context.palette;
    final visits = day.countedVisits;
    final names = visits
        .take(3)
        .map((v) => state.accounts[v.accountId]?.name(locale) ?? v.accountId)
        .map((n) => n.replaceFirst(RegExp(r'^(Dr\.|د\.)\s*'), ''))
        .join(locale.languageCode == 'ar' ? '، ' : ', ');
    final offHours = visits
        .where(
          (v) => state.accounts[v.accountId]?.isOffHours(v.minutes) ?? false,
        )
        .length;
    final isToday = state.today == day.date;
    final done = visits.where((v) => v.outcome == VisitOutcome.done).length;
    final km = day.km(state.accounts);
    return MenuRow(
      leading: DayBox(date: day.date, today: isToday),
      title: day.type == DayType.field
          ? [
              l10n.planVisitCount(visits.length),
              if (past && visits.isNotEmpty) l10n.planDayDone(done),
              if (!past && km > 0) l10n.planDayKm(km.round().toString()),
            ].join(' · ')
          : dayTypeLabel(l10n, day.type),
      titleColor: day.type == DayType.field ? null : p.violet,
      subtitle: day.type == DayType.field && names.isNotEmpty ? names : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isToday)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: StatusChip(text: l10n.planToday, tone: ChipTone.brand),
            ),
          if (offHours > 0)
            Icon(
              Icons.schedule,
              size: 18,
              color: p.red,
              semanticLabel: l10n.planOutsideHours,
            ),
          Icon(Icons.chevron_right, color: p.ink4),
        ],
      ),
      onTap: () => showPlanDay(
        context,
        day,
        state.accounts,
        today: state.today,
        onEdit: onEdit,
      ),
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
    final p = context.palette;
    final (IconData icon, String text, Color bg, Color fg) = switch (state) {
      PlanState(status: PlanStatus.draft, sentBefore: true) => (
        Icons.edit_note,
        l10n.planStatusDraftResubmit,
        p.neutralBg,
        p.ink7,
      ),
      PlanState(status: PlanStatus.draft) => (
        Icons.edit_note,
        l10n.planStatusDraft,
        p.neutralBg,
        p.ink7,
      ),
      PlanState(status: PlanStatus.submitted, waitingToSend: true) => (
        Icons.cloud_upload_outlined,
        l10n.planStatusWaitingToSend,
        p.amberBg,
        p.amberInk,
      ),
      PlanState(status: PlanStatus.submitted) => (
        Icons.schedule,
        l10n.planStatusSubmitted,
        p.amberBg,
        p.amberInk,
      ),
      PlanState(status: PlanStatus.approved) => (
        Icons.check_circle_outline,
        l10n.planStatusApproved,
        p.greenBg,
        p.green,
      ),
      _ => (Icons.undo, l10n.planStatusRejected, p.redBg, p.red),
    };
    final reason = state.reason;
    return Container(
      key: Key('plan.status.${state.status.name}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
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
        color: context.palette.blueBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.manage_accounts_outlined, color: context.palette.blue),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.planManagerEdited,
                  style: TextStyle(
                    color: context.palette.blue,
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
                style: TextStyle(color: context.palette.blue),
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
                style: TextStyle(color: context.palette.blue),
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
