import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../bloc/plan_cubit.dart';
import '../data/plan_models.dart';
import 'plan_widgets.dart';

/// Last week, this week and next week side by side (G6), read-only. Next
/// week shows what the Plan tab shows: the draft, or the plan as sent.
class ThreeWeekScreen extends StatelessWidget {
  const ThreeWeekScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.planThreeWeeks)),
      body: BlocBuilder<PlanCubit, PlanState>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Week(
              id: 'last',
              title: l10n.planLastWeek,
              start: state.lastWeekStart,
              plan: state.lastWeek?.plan,
              status: state.lastWeek?.status ?? PlanStatus.none,
              accounts: state.accounts,
            ),
            _Week(
              id: 'this',
              title: l10n.planThisWeek,
              start: state.thisWeekStart,
              plan: state.thisWeek?.plan,
              status: state.thisWeek?.status ?? PlanStatus.none,
              accounts: state.accounts,
            ),
            _Week(
              id: 'next',
              title: l10n.planNextWeek,
              start: state.weekStart,
              plan: state.plan,
              status: state.status,
              accounts: state.accounts,
            ),
          ],
        ),
      ),
    );
  }
}

class _Week extends StatelessWidget {
  const _Week({
    required this.id,
    required this.title,
    required this.start,
    required this.plan,
    required this.status,
    required this.accounts,
  });

  final String id;
  final String title;
  final DateTime start;
  final WeekPlan? plan;
  final PlanStatus status;
  final Map<String, PlanAccount> accounts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final plan = this.plan;
    return Card(
      key: Key('plan.week.$id'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(title, style: theme.textTheme.titleMedium),
              subtitle: Text(weekRange(context, start)),
              trailing: Chip(
                key: Key('plan.week.$id.status'),
                label: Text(planStatusLabel(l10n, status)),
              ),
            ),
            if (plan != null)
              for (final (i, d) in plan.days.indexed)
                ListTile(
                  key: Key('plan.week.$id.day.$i'),
                  dense: true,
                  title: Text(dayLabel(context, d.date)),
                  trailing: Text(
                    d.type == DayType.field
                        ? l10n.planVisitCount(d.visits.length)
                        : dayTypeLabel(l10n, d.type),
                  ),
                  onTap: () => showPlanDay(context, d, accounts),
                ),
          ],
        ),
      ),
    );
  }
}
