import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/field_role.dart';
import '../../core/auth/session.dart';
import '../../core/config/branding_cubit.dart';
import '../../core/i18n/generated/app_localizations.dart';
import '../../core/push/push_service.dart';
import '../../core/sync/sync_cubit.dart';
import '../../shared/widgets/field_tab_bar.dart';
import '../plan/data/plan_repository.dart';
import '../plan/view/plan_screen.dart';
import '../deliveries/sales_services.dart';
import '../doctors/view/doctors_tab.dart';
import '../deliveries/view/deliveries_tab.dart';
import '../deliveries/view/pharmacies_tab.dart';
import '../deliveries/view/returns_tab.dart';
import '../deliveries/view/sales_today_tab.dart';
import '../samples/view/samples_tab.dart';
import '../visits/view/today_tab.dart';
import '../visits/visit_services.dart';
import '../work/work_services.dart';
import '../work/view/expenses_screen.dart';
import '../work/view/targets_screen.dart';
import '../doctors/bloc/doctors_cubit.dart';
import '../doctors/view/past_visit_screen.dart';
import '../notifications/data/notification_models.dart';
import '../notifications/data/notification_repository.dart';
import '../notifications/view/notifications_screen.dart';
import '../sync/view/sync_status_button.dart';
import 'more_tab.dart';
import 'shell_tab.dart';

/// Signed-in frame: the active role decides the bottom tabs.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.session,
    this.demoTools = false,
    this.planRepository,
    this.visits,
    this.sales,
    this.work,
    this.notifications,
  });

  final Session session;

  /// Demo buttons in the sync centre; mock backend only.
  final bool demoTools;

  /// Weekly plan storage (AXILR-109); null shows the placeholder.
  final PlanRepository? planRepository;

  /// Medical rep visits (AXILR-82); null keeps Today as a placeholder.
  final VisitServices? visits;

  /// Sales rep day (AXILR-107); null keeps its tabs as placeholders.
  final SalesServices? sales;

  /// My targets and expenses (AXILR-115); null hides them.
  final WorkServices? work;

  /// Notification inbox, bell and push (AXILR-121); null hides them.
  final NotificationRepository? notifications;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  StreamSubscription<PushEvent>? _push;

  @override
  void initState() {
    super.initState();
    // A notification brings new data: pull it now. A tapped one opens the
    // inbox.
    _push = widget.notifications?.push.events.listen((event) {
      if (!mounted) return;
      unawaited(context.read<SyncCubit>().syncNow());
      if (event is PushOpened) _openInbox();
    });
  }

  @override
  void dispose() {
    unawaited(_push?.cancel());
    super.dispose();
  }

  String get _roleCode => widget.session.activeRole.code;

  void _openInbox() {
    final repo = widget.notifications;
    if (repo == null) return;
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => NotificationsScreen(
            repository: repo,
            roleCode: _roleCode,
            onOpen: _openLink,
          ),
        ),
      ),
    );
  }

  /// Opens what a notification is about: a tab, or a screen over the inbox.
  void _openLink(BuildContext context, NotificationLink link) {
    final navigator = Navigator.of(context);
    void push(Widget screen) => unawaited(
      navigator.push(MaterialPageRoute<void>(builder: (_) => screen)),
    );
    void showTab(ShellTab tab) {
      final config = this.context.read<BrandingCubit>().state.config;
      final tabs = ShellTab.forRole(widget.session.activeRole, config: config);
      final i = tabs.indexOf(tab);
      if (i < 0) return;
      navigator.popUntil((r) => r.isFirst);
      setState(() => _index = i);
    }

    switch (link.target) {
      case NotificationTarget.plan:
        showTab(ShellTab.plan);
      case NotificationTarget.deliveries:
        showTab(ShellTab.deliveries);
      case NotificationTarget.returns:
        showTab(ShellTab.returns);
      case NotificationTarget.expenses:
        if (widget.work case final work?) {
          push(ExpensesScreen(services: work));
        }
      case NotificationTarget.targets:
        if (widget.work case final work?) {
          push(TargetsScreen(services: work, roleCode: _roleCode));
        }
      case NotificationTarget.visit:
        if (widget.visits?.doctors case final doctors?) {
          final sync = context.read<SyncCubit>();
          push(
            BlocProvider(
              create: (_) => DoctorsCubit(repo: doctors, sync: sync),
              child: PastVisitScreen(
                doctorId: link.doctorId!,
                visitId: link.id!,
              ),
            ),
          );
        }
    }
  }

  @override
  void didUpdateWidget(AppShell old) {
    super.didUpdateWidget(old);
    // A role switch replaces the tab set; start again on Today.
    if (old.session.activeRole != widget.session.activeRole) _index = 0;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = context.select((BrandingCubit c) => c.state.config);
    final tabs = ShellTab.forRole(widget.session.activeRole, config: config);
    // A config change can remove tabs; never point past the end.
    if (_index >= tabs.length) _index = 0;
    final tab = tabs[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text(tab.label(l10n)),
        actions: [
          if (widget.notifications case final repo?)
            NotificationsBell(
              repository: repo,
              roleCode: _roleCode,
              onPressed: _openInbox,
            ),
          SyncStatusButton(demoTools: widget.demoTools),
        ],
      ),
      body: switch (tab) {
        ShellTab.more => MoreTab(
          session: widget.session,
          demoTools: widget.demoTools,
          visits: widget.visits,
          work: widget.work,
          notifications: widget.notifications,
          onOpenNotifications: _openInbox,
        ),
        ShellTab.today
            when widget.visits != null &&
                widget.session.activeRole == FieldRole.medical =>
          TodayTab(
            userName: widget.session.profile.name,
            repository: widget.visits!.repository,
            location: widget.visits!.location,
            recorder: widget.visits!.recorder,
          ),
        ShellTab.today
            when widget.sales != null &&
                widget.session.activeRole == FieldRole.sales =>
          SalesTodayTab(
            services: widget.sales!,
            userName: widget.session.profile.name,
            work: widget.work,
          ),
        ShellTab.doctors when widget.visits?.doctors != null => DoctorsTab(
          services: widget.visits!,
        ),
        ShellTab.samples
            when widget.visits != null &&
                widget.session.activeRole == FieldRole.medical =>
          SamplesTab(services: widget.visits!),
        ShellTab.pharmacies when widget.sales != null => PharmaciesTab(
          services: widget.sales!,
        ),
        ShellTab.deliveries when widget.sales != null => DeliveriesTab(
          services: widget.sales!,
        ),
        ShellTab.returns when widget.sales != null => ReturnsTab(
          services: widget.sales!,
        ),
        ShellTab.plan when widget.planRepository != null => PlanTab(
          repository: widget.planRepository!,
          demoTools: widget.demoTools,
        ),
        _ => _UpcomingTab(tab: tab),
      },
      bottomNavigationBar: FieldTabBar(
        key: const Key('shell.tabs'),
        selected: _index,
        onSelected: (i) => setState(() => _index = i),
        tabs: [
          for (final t in tabs)
            FieldTab(
              key: Key('shell.tab.${t.name}'),
              icon: t.icon,
              label: t.label(l10n),
            ),
        ],
      ),
    );
  }
}

/// Placeholder until the feature task for the tab is merged.
class _UpcomingTab extends StatelessWidget {
  const _UpcomingTab({required this.tab});

  final ShellTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(tab.icon, size: 48),
            const SizedBox(height: 12),
            Text(l10n.comingSoon, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
