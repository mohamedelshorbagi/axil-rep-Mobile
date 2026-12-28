import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';
import '../../../shared/widgets/field_card.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/menu_row.dart';
import '../../../shared/widgets/status_chip.dart';
import '../data/plan_models.dart';

/// "6–10 Dec", or "Nov 29 – Dec 3" across months, in the current language.
String weekRange(BuildContext context, DateTime weekStart) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final end = weekStart.add(const Duration(days: WeekPlan.workDays - 1));
  if (weekStart.month == end.month) {
    return '${DateFormat.d(locale).format(weekStart)}–'
        '${DateFormat.d(locale).format(end)} '
        '${DateFormat.MMM(locale).format(end)}';
  }
  return '${DateFormat.MMMd(locale).format(weekStart)} – '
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

/// One day of a week in a bottom sheet (MR-01 day sheet): each visit with
/// its time, specialty and what happened to it. [onEdit] adds Edit day.
Future<void> showPlanDay(
  BuildContext context,
  PlanDay day,
  Map<String, PlanAccount> accounts, {
  DateTime? today,
  VoidCallback? onEdit,
}) {
  final locale = Localizations.localeOf(context);
  final l10n = AppLocalizations.of(context);
  final p = context.palette;
  final isToday = today != null && dateOnly(today) == day.date;
  // Today, the first visit not done yet is the next one.
  final next = isToday
      ? day.countedVisits.indexWhere((v) => v.outcome == VisitOutcome.planned)
      : -1;
  final week = weekNumber(
    day.date.subtract(Duration(days: day.date.weekday % 7)),
  );
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheet).height * 0.75,
      ),
      child: ListView(
        key: const Key('plan.sheet'),
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.planDaySheetTitle(dayLabel(context, day.date), week),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
              ),
              if (onEdit != null)
                OutlinedButton.icon(
                  key: const Key('plan.sheet.edit'),
                  onPressed: () {
                    Navigator.of(sheet).pop();
                    onEdit();
                  },
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(l10n.planEditDay),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (day.type != DayType.field)
            InfoBanner(
              tone: BannerTone.info,
              icon: Icons.info_outline,
              text: dayTypeLabel(l10n, day.type),
            )
          else if (day.countedVisits.isEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                l10n.planNoVisitsThisDay,
                style: TextStyle(color: p.ink6),
              ),
            )
          else
            MenuList(
              children: [
                for (final (i, v) in day.countedVisits.indexed)
                  MenuRow(
                    key: Key('plan.sheet.visit.$i'),
                    leading: VisitMarker(
                      n: i + 1,
                      offHours:
                          accounts[v.accountId]?.isOffHours(v.minutes) ?? false,
                      pharmacy: accounts[v.accountId]?.isPharmacy ?? false,
                    ),
                    title: accounts[v.accountId]?.name(locale) ?? v.accountId,
                    subtitle: [
                      formatMinutes(v.minutes),
                      if (accounts[v.accountId]?.specialty(locale)
                          case final sp? when sp.isNotEmpty)
                        sp,
                      if (v.outcome == VisitOutcome.missed) ?v.missedReason,
                      switch (v.visitType) {
                        1 => l10n.planVisitSingle,
                        2 => l10n.planVisitDouble,
                        _ => l10n.planVisitTriple,
                      },
                      if (v.participants.isNotEmpty)
                        l10n.planVisitWith(v.participants.join(', ')),
                    ].join(' · '),
                    trailing: switch (v.outcome) {
                      VisitOutcome.done => StatusChip(
                        key: Key('plan.sheet.visit.$i.done'),
                        text: l10n.planVisitDone,
                        tone: ChipTone.green,
                        icon: Icons.check,
                      ),
                      VisitOutcome.missed => StatusChip(
                        key: Key('plan.sheet.visit.$i.missed'),
                        text: l10n.planVisitMissed,
                        tone: ChipTone.amber,
                      ),
                      _ when i == next => StatusChip(
                        key: Key('plan.sheet.visit.$i.next'),
                        text: l10n.planVisitNext,
                        tone: ChipTone.brand,
                      ),
                      _ => const SizedBox.shrink(),
                    },
                  ),
              ],
            ),
        ],
      ),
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

/// Visits, kilometres and off-hours of the week (`.mstat`).
class PlanStats extends StatelessWidget {
  const PlanStats({super.key, required this.plan, required this.accounts});

  final WeekPlan plan;
  final Map<String, PlanAccount> accounts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final off = plan.offHours(accounts).length;
    Widget stat(String key, String value, String label, {bool warn = false}) =>
        Expanded(
          child: Column(
            children: [
              Text(
                value,
                key: Key('plan.stat.$key'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: warn ? p.red : p.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: 12.5, color: p.ink6)),
            ],
          ),
        );
    return FieldCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          stat('visits', '${plan.visits.length}', l10n.planStatVisits),
          stat('km', '${plan.km(accounts).round()}', l10n.planKm),
          stat('offHours', '$off', l10n.planStatOffHours, warn: off > 0),
        ],
      ),
    );
  }
}

/// The date of a day as a box (`.daybox`): day of the month over the
/// short weekday; filled on today.
class DayBox extends StatelessWidget {
  const DayBox({super.key, required this.date, this.today = false});

  final DateTime date;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tag = Localizations.localeOf(context).toLanguageTag();
    final fg = today ? p.on : p.txt;
    return Container(
      width: 46,
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: today ? p.pri : p.soft,
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat.d(tag).format(date),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: fg,
              height: 1.1,
            ),
          ),
          Text(
            DateFormat.E(tag).format(date),
            style: TextStyle(fontSize: 11, color: fg),
          ),
        ],
      ),
    );
  }
}

/// Numbered marker of a visit; amber when outside the allowed hours.
class VisitMarker extends StatelessWidget {
  const VisitMarker({
    super.key,
    required this.n,
    required this.offHours,
    this.pharmacy = false,
  });

  final int n;
  final bool offHours;

  /// A linked pharmacy stop (`.pinno.ph`).
  final bool pharmacy;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return CircleAvatar(
      radius: 16,
      backgroundColor: offHours
          ? p.redBg
          : pharmacy
          ? p.violetBg
          : p.soft,
      foregroundColor: offHours
          ? p.red
          : pharmacy
          ? p.violet
          : p.txt,
      child: Text('$n'),
    );
  }
}
