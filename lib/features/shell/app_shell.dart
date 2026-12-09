import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/field_role.dart';
import '../../core/auth/session.dart';
import '../../core/config/branding_cubit.dart';
import '../../core/i18n/generated/app_localizations.dart';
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

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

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
        actions: [SyncStatusButton(demoTools: widget.demoTools)],
      ),
      body: switch (tab) {
        ShellTab.more => MoreTab(
          session: widget.session,
          demoTools: widget.demoTools,
          visits: widget.visits,
          work: widget.work,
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
