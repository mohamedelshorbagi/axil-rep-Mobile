import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/voice_recorder.dart';
import '../../../core/config/branding_cubit.dart';
import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/location/location_service.dart';
import '../../plan/data/plan_models.dart';
import '../../plan/view/plan_widgets.dart';
import '../../../core/sync/sync_cubit.dart';
import '../bloc/follow_ups_cubit.dart';
import '../bloc/today_cubit.dart';
import '../bloc/visit_cubit.dart';
import '../data/visit_models.dart';
import '../data/visit_repository.dart';
import 'follow_ups_screen.dart';
import 'visit_screen.dart';

/// Today tab of the medical rep (F-02): the day's visits and what is done.
class TodayTab extends StatelessWidget {
  const TodayTab({
    super.key,
    required this.repository,
    required this.location,
    required this.recorder,
  });

  final VisitRepository repository;
  final LocationService location;

  /// A new recorder for each visit screen.
  final VoiceRecorder Function() recorder;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => TodayCubit(repo: repository)),
      BlocProvider(
        create: (context) =>
            FollowUpsCubit(repo: repository, sync: context.read<SyncCubit>()),
      ),
    ],
    child: BlocBuilder<TodayCubit, TodayState>(
      builder: (context, state) {
        if (!state.loaded) return const SizedBox.shrink();
        return _TodayBody(state: state, openVisit: _openVisit);
      },
    ),
  );

  Future<void> _openVisit(
    BuildContext context,
    VisitRecord visit,
    PlanAccount? account,
  ) {
    final radius = context.read<BrandingCubit>().state.config.visitRadiusM;
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => VisitCubit(
            repo: repository,
            location: location,
            recorder: recorder(),
            visit: visit,
            account: account,
            radiusM: radius,
          ),
          child: const VisitScreen(),
        ),
      ),
    );
  }
}

typedef _OpenVisit = Future<void> Function(
  BuildContext,
  VisitRecord,
  PlanAccount?,
);

class _TodayBody extends StatelessWidget {
  const _TodayBody({required this.state, required this.openVisit});

  final TodayState state;
  final _OpenVisit openVisit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final cubit = context.read<TodayCubit>();
    final stops = state.stops;
    final next = state.next;
    final date = DateFormat.MMMMEEEEd(locale.toLanguageTag()).format(state.day);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(date, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        BlocBuilder<FollowUpsCubit, FollowUpsState>(
          builder: (context, follow) => Card(
            child: ListTile(
              key: const Key('today.followUps'),
              leading: Badge(
                isLabelVisible: follow.dueCount > 0,
                label: Text('${follow.dueCount}'),
                child: const Icon(Icons.checklist_outlined),
              ),
              title: Text(l10n.followUps),
              subtitle: Text(
                l10n.followUpsDue(follow.dueCount),
                key: const Key('today.followUps.due'),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                final cubit = context.read<FollowUpsCubit>();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BlocProvider.value(
                      value: cubit,
                      child: const FollowUpsScreen(),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (stops.isEmpty)
          Card(
            key: const Key('today.empty'),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(Icons.event_available, size: 40),
                  const SizedBox(height: 8),
                  Text(
                    l10n.todayNoVisits,
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.todayNoVisitsHelp, textAlign: TextAlign.center),
                ],
              ),
            ),
          )
        else ...[
          Card(
            child: ListTile(
              leading: CircularProgressIndicator(
                value: state.doneCount / stops.length,
              ),
              title: Text(
                l10n.todayProgress(state.doneCount, stops.length),
                key: const Key('today.progress'),
              ),
            ),
          ),
          if (next != null) ...[
            const SizedBox(height: 16),
            Text(l10n.todayNext, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            _NextCard(
              stop: next,
              account: state.accounts[next.accountId],
              onStart: () => openVisit(
                context,
                cubit.open(next),
                state.accounts[next.accountId],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(l10n.todayStops, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final (i, s) in stops.indexed)
                  ListTile(
                    key: Key('today.stop.$i'),
                    leading: _StatusIcon(status: s.status),
                    title: Text(
                      state.accounts[s.accountId]?.name(locale) ?? s.accountId,
                    ),
                    subtitle: Text(_stopLabel(l10n, s, state, locale)),
                    trailing: s.minutes == null ? null : TimeText(s.minutes!),
                    onTap: s.status == StopStatus.done
                        ? null
                        : () => openVisit(
                            context,
                            cubit.open(s),
                            state.accounts[s.accountId],
                          ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: const Key('today.addUnplanned'),
          onPressed: () => _pickAccount(context),
          icon: const Icon(Icons.add),
          label: Text(l10n.visitAddUnplanned),
        ),
      ],
    );
  }

  static String _stopLabel(
    AppLocalizations l10n,
    TodayStop s,
    TodayState state,
    Locale locale,
  ) {
    final status = switch (s.status) {
      StopStatus.done => l10n.visitStatusDone,
      StopStatus.inProgress => l10n.visitStatusInProgress,
      StopStatus.planned =>
        state.accounts[s.accountId]?.specialty(locale) ?? '',
    };
    return s.scheduled == null ? '${l10n.visitUnplanned} · $status' : status;
  }

  Future<void> _pickAccount(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final accounts = state.accounts.values.toList()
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
            children: [
              ListTile(
                title: Text(
                  l10n.visitPickAccount,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final a in accounts)
                ListTile(
                  key: Key('today.pick.${a.id}'),
                  leading: Icon(
                    a.isPharmacy
                        ? Icons.storefront_outlined
                        : Icons.person_outline,
                  ),
                  title: Text(a.name(locale)),
                  subtitle: Text(a.specialty(locale)),
                  onTap: () => Navigator.of(context).pop(a.id),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    await openVisit(
      context,
      context.read<TodayCubit>().unplanned(picked),
      state.accounts[picked],
    );
  }
}

class _NextCard extends StatelessWidget {
  const _NextCard({
    required this.stop,
    required this.account,
    required this.onStart,
  });

  final TodayStop stop;
  final PlanAccount? account;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final window = account?.windowLabel;
    final address = account?.address(locale) ?? '';
    return Card(
      key: const Key('today.next'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        account?.name(locale) ?? stop.accountId,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(account?.specialty(locale) ?? ''),
                    ],
                  ),
                ),
                if (stop.minutes != null)
                  TimeText(stop.minutes!, style: theme.textTheme.titleLarge),
              ],
            ),
            if (address.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.place_outlined, size: 18),
                  const SizedBox(width: 6),
                  Expanded(child: Text(address)),
                ],
              ),
            ],
            if (window != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.schedule, size: 18),
                  const SizedBox(width: 6),
                  Text(l10n.planAllowed(window)),
                ],
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('today.start'),
                onPressed: onStart,
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  stop.status == StopStatus.inProgress
                      ? l10n.visitContinue
                      : l10n.visitStart,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status});

  final StopStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return switch (status) {
      StopStatus.done => Icon(Icons.check_circle, color: scheme.primary),
      StopStatus.inProgress => Icon(Icons.timelapse, color: scheme.tertiary),
      StopStatus.planned => Icon(
        Icons.radio_button_unchecked,
        color: scheme.outline,
      ),
    };
  }
}
