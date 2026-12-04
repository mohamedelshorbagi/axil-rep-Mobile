import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../bloc/follow_ups_cubit.dart';
import '../data/visit_models.dart';
import 'visit_screen.dart';

/// Reminders the rep set and the doctors' requests with their status (G5).
class FollowUpsScreen extends StatelessWidget {
  const FollowUpsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.followUps)),
      body: BlocBuilder<FollowUpsCubit, FollowUpsState>(
        builder: (context, state) {
          String name(String id) => state.accounts[id]?.name(locale) ?? id;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.visitReminders, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (state.reminders.isEmpty)
                Text(
                  l10n.followUpsNoReminders,
                  key: const Key('followUps.noReminders'),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (final r in state.reminders)
                        CheckboxListTile(
                          key: Key('followUps.reminder.${r.id}'),
                          value: false,
                          onChanged: (_) =>
                              context.read<FollowUpsCubit>().complete(r),
                          title: Text(name(r.accountId)),
                          subtitle: Text(
                            [
                              if (r.note.isNotEmpty) r.note,
                              l10n.reminderDue(dueLabel(context, r.due)),
                            ].join('\n'),
                            style: !r.due.isAfter(state.today)
                                ? TextStyle(color: theme.colorScheme.error)
                                : null,
                          ),
                          secondary: Tooltip(
                            message: l10n.reminderMarkDone,
                            child: const Icon(Icons.alarm_outlined),
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              Text(l10n.visitRequests, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (state.requests.isEmpty)
                Text(
                  l10n.followUpsNoRequests,
                  key: const Key('followUps.noRequests'),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (final r in state.requests)
                        ListTile(
                          key: Key('followUps.request.${r.request.id}'),
                          leading: const Icon(Icons.assignment_outlined),
                          title: Text(
                            '${name(r.accountId)} · '
                            '${requestTypeLabel(l10n, r.request.type)}',
                          ),
                          subtitle: r.request.note.isEmpty
                              ? null
                              : Text(r.request.note),
                          trailing: Chip(
                            key: Key(
                              'followUps.request.${r.request.id}.status',
                            ),
                            label: Text(switch (r.status) {
                              RequestState.sending => l10n.requestSending,
                              RequestState.open => l10n.requestOpen,
                              RequestState.done => l10n.requestDone,
                            }),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
