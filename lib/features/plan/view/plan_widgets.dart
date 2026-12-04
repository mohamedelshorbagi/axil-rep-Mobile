import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../data/plan_models.dart';

/// "6–10 Dec" in the current language.
String weekRange(BuildContext context, DateTime weekStart) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final end = weekStart.add(const Duration(days: WeekPlan.workDays - 1));
  return '${DateFormat.d(locale).format(weekStart)}–'
      '${DateFormat.MMMd(locale).format(end)}';
}

/// "Sun 6" in the current language.
String dayLabel(BuildContext context, DateTime date) => DateFormat(
  'EEE d',
  Localizations.localeOf(context).toLanguageTag(),
).format(date);

String dayTypeLabel(AppLocalizations l10n, DayType type) => switch (type) {
  DayType.field => l10n.dayTypeField,
  DayType.training => l10n.dayTypeTraining,
  DayType.leave => l10n.dayTypeLeave,
  DayType.meeting => l10n.dayTypeMeeting,
};

/// Short status label for the three-week view.
String planStatusLabel(AppLocalizations l10n, PlanStatus status) =>
    switch (status) {
      PlanStatus.none => l10n.planNoPlanShort,
      PlanStatus.draft => l10n.planChipDraft,
      PlanStatus.submitted => l10n.planChipSubmitted,
      PlanStatus.approved => l10n.planChipApproved,
      PlanStatus.rejected => l10n.planChipRejected,
    };

/// The visits of one day, read-only, in a bottom sheet.
Future<void> showPlanDay(
  BuildContext context,
  PlanDay day,
  Map<String, PlanAccount> accounts,
) {
  final locale = Localizations.localeOf(context);
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    builder: (_) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          dayLabel(context, day.date),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (day.type != DayType.field)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(dayTypeLabel(l10n, day.type)),
          ),
        for (final (i, v) in day.countedVisits.indexed)
          ListTile(
            leading: VisitMarker(
              n: i + 1,
              offHours: accounts[v.accountId]?.isOffHours(v.minutes) ?? false,
            ),
            title: Text(accounts[v.accountId]?.name(locale) ?? v.accountId),
            trailing: TimeText(v.minutes),
          ),
      ],
    ),
  );
}

/// A time such as 18:30, always left-to-right.
class TimeText extends StatelessWidget {
  const TimeText(this.minutes, {super.key, this.style});

  final int minutes;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    formatMinutes(minutes),
    textDirection: TextDirection.ltr,
    style: style,
  );
}

/// Visits, doctors and off-hours of the week.
class PlanStats extends StatelessWidget {
  const PlanStats({super.key, required this.plan, required this.accounts});

  final WeekPlan plan;
  final Map<String, PlanAccount> accounts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final visits = plan.visits;
    final doctors = {
      for (final v in visits)
        if (!(accounts[v.accountId]?.isPharmacy ?? false)) v.accountId,
    };
    final off = plan.offHours(accounts).length;
    Widget stat(String key, int n, String label, {bool warn = false}) =>
        Expanded(
          child: Column(
            children: [
              Text(
                '$n',
                key: Key('plan.stat.$key'),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: warn && n > 0 ? theme.colorScheme.error : null,
                ),
              ),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            stat('visits', visits.length, l10n.planStatVisits),
            stat('doctors', doctors.length, l10n.planStatDoctors),
            stat('offHours', off, l10n.planStatOffHours, warn: true),
          ],
        ),
      ),
    );
  }
}

/// Numbered marker of a visit; amber when outside the allowed hours.
class VisitMarker extends StatelessWidget {
  const VisitMarker({super.key, required this.n, required this.offHours});

  final int n;
  final bool offHours;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: 16,
      backgroundColor: offHours
          ? scheme.errorContainer
          : scheme.secondaryContainer,
      foregroundColor: offHours
          ? scheme.onErrorContainer
          : scheme.onSecondaryContainer,
      child: Text('$n'),
    );
  }
}
