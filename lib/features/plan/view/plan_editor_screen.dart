import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../bloc/plan_cubit.dart';
import '../data/plan_models.dart';
import 'plan_screen.dart';
import 'plan_review_screen.dart';
import 'plan_widgets.dart';

/// MR-02: change any day of the draft. Every change is saved on the phone.
class PlanEditorScreen extends StatefulWidget {
  const PlanEditorScreen({super.key, this.initialDay = 0});

  final int initialDay;

  @override
  State<PlanEditorScreen> createState() => _PlanEditorScreenState();
}

class _PlanEditorScreenState extends State<PlanEditorScreen> {
  late int _day = widget.initialDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<PlanCubit, PlanState>(
      builder: (context, state) {
        final plan = state.plan ?? WeekPlan.empty(state.weekStart);
        final day = plan.days[_day];
        final cubit = context.read<PlanCubit>();
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.planEditTitle),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(20),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(l10n.planEditSaved),
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final (i, d) in plan.days.indexed)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          key: Key('plan.editor.day.$i'),
                          label: Text(
                            '${dayLabel(context, d.date)} · '
                            '${d.type == DayType.field ? d.visits.length : '–'}',
                          ),
                          selected: i == _day,
                          onSelected: (_) => setState(() => _day = i),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.planDayType,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              SegmentedButton<DayType>(
                key: const Key('plan.editor.dayType'),
                showSelectedIcon: false,
                segments: [
                  for (final t in DayType.values)
                    ButtonSegment(value: t, label: Text(dayTypeLabel(l10n, t))),
                ],
                selected: {day.type},
                onSelectionChanged: (s) => cubit.setDayType(_day, s.single),
              ),
              const SizedBox(height: 16),
              if (day.type != DayType.field)
                Text(l10n.planNoVisitsDayType)
              else ...[
                if (day.visits.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(l10n.planNoVisitsYet),
                  ),
                for (final (i, v) in day.visits.indexed)
                  _VisitTile(state: state, day: _day, index: i, visit: v),
                Card(
                  child: ListTile(
                    key: const Key('plan.editor.add'),
                    leading: const Icon(Icons.add),
                    title: Text(l10n.planAddVisit),
                    onTap: () => _addVisit(context, state, day),
                  ),
                ),
              ],
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                key: const Key('plan.editor.review'),
                onPressed: () =>
                    PlanScreen.open(context, const PlanReviewScreen()),
                icon: const Icon(Icons.send),
                label: Text(l10n.planReviewTitle),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _addVisit(
    BuildContext context,
    PlanState state,
    PlanDay day,
  ) async {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final cubit = context.read<PlanCubit>();
    final inDay = {for (final v in day.visits) v.accountId};
    final free =
        state.accounts.values.where((a) => !inDay.contains(a.id)).toList()
          ..sort((a, b) => a.name(locale).compareTo(b.name(locale)));
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(8),
            children: [
              if (state.accounts.isEmpty)
                ListTile(title: Text(l10n.planNoAccounts))
              else if (free.isEmpty)
                ListTile(title: Text(l10n.planAllAdded)),
              for (final a in free)
                ListTile(
                  key: Key('plan.pick.${a.id}'),
                  leading: Icon(
                    a.isPharmacy
                        ? Icons.storefront_outlined
                        : Icons.person_outline,
                  ),
                  title: Text(a.name(locale)),
                  subtitle: Text(
                    [
                      a.specialty(locale),
                      if (a.windowLabel case final w?) l10n.planAllowed(w),
                    ].where((s) => s.isNotEmpty).join(' · '),
                  ),
                  trailing: const Icon(Icons.add),
                  onTap: () => Navigator.of(context).pop(a.id),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) await cubit.addVisit(_day, picked);
  }
}

class _VisitTile extends StatelessWidget {
  const _VisitTile({
    required this.state,
    required this.day,
    required this.index,
    required this.visit,
  });

  final PlanState state;
  final int day;
  final int index;
  final PlanVisit visit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final cubit = context.read<PlanCubit>();
    final account = state.accounts[visit.accountId];
    final off = account?.isOffHours(visit.minutes) ?? false;
    final name = account?.name(locale) ?? visit.accountId;
    return Card(
      child: ListTile(
        key: Key('plan.visit.$day.$index'),
        leading: VisitMarker(n: index + 1, offHours: off),
        title: Text(name),
        subtitle: Text(
          [
            if (account?.windowLabel case final w?) l10n.planAllowed(w),
            if (off) l10n.planOutsideHours,
          ].join(' · '),
          style: off
              ? TextStyle(color: Theme.of(context).colorScheme.error)
              : null,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              key: Key('plan.visit.$day.$index.time'),
              onPressed: () async {
                final picked = await showTimePicker(
                  context: context,
                  helpText: l10n.planChangeTime,
                  initialTime: TimeOfDay(
                    hour: visit.minutes ~/ 60,
                    minute: visit.minutes % 60,
                  ),
                );
                if (picked != null) {
                  await cubit.setTime(
                    day,
                    index,
                    picked.hour * 60 + picked.minute,
                  );
                }
              },
              child: TimeText(visit.minutes),
            ),
            IconButton(
              key: Key('plan.visit.$day.$index.remove'),
              tooltip: l10n.planRemove,
              icon: const Icon(Icons.close),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final removed = await cubit.removeVisit(day, index);
                if (removed == null) return;
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(l10n.planRemoved(name)),
                      action: SnackBarAction(
                        label: l10n.planUndo,
                        onPressed: () => cubit.restoreVisit(day, removed),
                      ),
                    ),
                  );
              },
            ),
          ],
        ),
      ),
    );
  }
}
