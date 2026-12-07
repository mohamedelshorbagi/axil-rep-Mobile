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
import '../../../core/theme/field_palette.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/field_card.dart';
import '../../../shared/widgets/greeting_header.dart';
import '../../../shared/widgets/hero_card.dart';
import '../../../shared/widgets/initials_avatar.dart';
import '../../../shared/widgets/menu_row.dart';
import '../../../shared/widgets/status_chip.dart';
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
    this.userName = '',
  });

  final VisitRepository repository;
  final LocationService location;

  /// A new recorder for each visit screen.
  final VoiceRecorder Function() recorder;

  /// The signed-in rep, for the greeting.
  final String userName;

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
        return _TodayBody(
          state: state,
          openVisit: _openVisit,
          userName: userName,
        );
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
  const _TodayBody({
    required this.state,
    required this.openVisit,
    required this.userName,
  });

  final TodayState state;
  final _OpenVisit openVisit;
  final String userName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final cubit = context.read<TodayCubit>();
    final stops = state.stops;
    final next = state.next;
    final date = DateFormat.MMMMEEEEd(locale.toLanguageTag()).format(state.day);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        GreetingHeader(name: userName, subtitle: date),
        if (stops.isEmpty)
          EmptyState(
            key: const Key('today.empty'),
            icon: Icons.event_available,
            title: l10n.todayNoVisits,
            message: l10n.todayNoVisitsHelp,
          )
        else
          HeroCard(
            leading: ProgressRing(
              value: state.doneCount / stops.length,
              label: '${state.doneCount}/${stops.length}',
            ),
            title: l10n.todayProgress(state.doneCount, stops.length),
            titleKey: const Key('today.progress'),
            subtitle: l10n.todayStopsCount(stops.length),
          ),
        const SizedBox(height: 14),
        BlocBuilder<FollowUpsCubit, FollowUpsState>(
          builder: (context, follow) => MenuList(
            children: [
              MenuRow(
                key: const Key('today.followUps'),
                icon: Icons.checklist_outlined,
                title: l10n.followUps,
                subtitle: l10n.followUpsDue(follow.dueCount),
                subtitleKey: const Key('today.followUps.due'),
                trailing: follow.dueCount > 0
                    ? StatusChip(
                        text: '${follow.dueCount}',
                        tone: ChipTone.amber,
                      )
                    : null,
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
            ],
          ),
        ),
        if (stops.isNotEmpty) ...[
          if (next != null) ...[
            const SizedBox(height: 8),
            SectionHeader(l10n.todayNext),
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
          const SizedBox(height: 8),
          SectionHeader(
            l10n.todayStops,
            trailing: l10n.todayStopsCount(stops.length),
          ),
          FieldCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: [
                for (final (i, s) in stops.indexed)
                  _StopRow(
                    key: Key('today.stop.$i'),
                    stop: s,
                    isNext: s == next,
                    name:
                        state.accounts[s.accountId]?.name(locale) ??
                        s.accountId,
                    label: _stopLabel(l10n, s, state, locale),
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
    final p = context.palette;
    final window = account?.windowLabel;
    final address = account?.address(locale) ?? '';
    final name = account?.name(locale) ?? stop.accountId;
    Widget fact(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 15, color: p.ink6),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 12.5, color: p.ink6)),
          ),
        ],
      ),
    );
    return FieldCard(
      key: const Key('today.next'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialsAvatar(name, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    Text(
                      account?.specialty(locale) ?? '',
                      style: TextStyle(fontSize: 12, color: p.ink6),
                    ),
                  ],
                ),
              ),
              if (stop.minutes != null)
                TimeText(
                  stop.minutes!,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: p.txt,
                  ),
                ),
            ],
          ),
          if (address.isNotEmpty) fact(Icons.place_outlined, address),
          if (window != null) fact(Icons.schedule, l10n.planAllowed(window)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('today.start'),
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                stop.status == StopStatus.inProgress
                    ? l10n.visitContinue
                    : l10n.visitStart,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One stop on the day's timeline: time, status dot, name (`.tli`).
class _StopRow extends StatelessWidget {
  const _StopRow({
    super.key,
    required this.stop,
    required this.isNext,
    required this.name,
    required this.label,
    this.onTap,
  });

  final TodayStop stop;
  final bool isNext;
  final String name;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final done = stop.status == StopStatus.done;
    final now = isNext || stop.status == StopStatus.inProgress;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 46,
              child: stop.minutes == null
                  ? const SizedBox.shrink()
                  : TimeText(
                      stop.minutes!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
            ),
            Container(
              width: 14,
              height: 14,
              margin: const EdgeInsets.only(top: 3, right: 10, left: 10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? p.green : p.surf,
                border: Border.all(
                  width: 2,
                  color: done ? p.green : (now ? p.pri : p.line3),
                ),
                boxShadow: now
                    ? [BoxShadow(color: p.soft, spreadRadius: 4)]
                    : null,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: done ? p.ink6 : p.ink,
                    ),
                  ),
                  Text(label, style: TextStyle(fontSize: 12, color: p.ink6)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
