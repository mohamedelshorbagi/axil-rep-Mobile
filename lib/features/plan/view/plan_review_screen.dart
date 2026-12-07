import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../shared/widgets/info_banner.dart';
import '../bloc/plan_cubit.dart';
import 'plan_widgets.dart';

/// MR-04: check the week, explain off-hours visits, submit.
class PlanReviewScreen extends StatelessWidget {
  const PlanReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    return BlocBuilder<PlanCubit, PlanState>(
      builder: (context, state) {
        final plan = state.plan;
        final cubit = context.read<PlanCubit>();
        if (plan == null) return const Scaffold();
        final missing = plan.missingReasons(state.accounts);
        final empty = plan.visits.isEmpty;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.planReviewTitle)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.planWeekOf(weekRange(context, state.weekStart)),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              PlanStats(plan: plan, accounts: state.accounts),
              if (empty) ...[
                const SizedBox(height: 12),
                InfoBanner(
                  text: l10n.planReviewEmpty,
                  textKey: const Key('plan.review.empty'),
                  tone: BannerTone.error,
                ),
              ],
              for (final (d, day) in plan.days.indexed)
                for (final (i, v) in day.countedVisits.indexed)
                  if (state.accounts[v.accountId]?.isOffHours(v.minutes) ??
                      false) ...[
                    if (_firstOff(state, d, i)) ...[
                      const SizedBox(height: 16),
                      Text(
                        l10n.planReviewOffHours,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(l10n.planReviewOffHoursHelp),
                    ],
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                VisitMarker(n: i + 1, offHours: true),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        state.accounts[v.accountId]!.name(
                                          locale,
                                        ),
                                      ),
                                      Text(
                                        '${dayLabel(context, day.date)} · '
                                        '${l10n.planAllowed(state.accounts[v.accountId]!.windowLabel ?? '')}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                TimeText(v.minutes),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              key: Key('plan.reason.$d.$i'),
                              initialValue: v.offHoursReason,
                              decoration: InputDecoration(
                                labelText: l10n.planReasonLabel,
                                border: const OutlineInputBorder(),
                              ),
                              onChanged: (text) => cubit.setReason(d, i, text),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                key: const Key('plan.review.submit'),
                onPressed: empty || missing.isNotEmpty
                    ? null
                    : () async {
                        final navigator = Navigator.of(context);
                        final messenger = ScaffoldMessenger.of(context);
                        if (await cubit.submit()) {
                          navigator.popUntil((r) => r.isFirst);
                          messenger.showSnackBar(
                            SnackBar(content: Text(l10n.planSent)),
                          );
                        }
                      },
                icon: const Icon(Icons.send),
                label: Text(
                  state.sentBefore ? l10n.planResubmit : l10n.planSubmit,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// True for the first off-hours visit of the week (heading goes above it).
  static bool _firstOff(PlanState state, int day, int index) {
    final plan = state.plan!;
    for (final (d, dd) in plan.days.indexed) {
      for (final (i, v) in dd.countedVisits.indexed) {
        if (state.accounts[v.accountId]?.isOffHours(v.minutes) ?? false) {
          return d == day && i == index;
        }
      }
    }
    return false;
  }
}
