import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../../core/theme/field_palette.dart';
import '../../../shared/widgets/chip_filter_bar.dart';
import '../../../shared/widgets/field_card.dart';
import '../../../shared/widgets/initials_avatar.dart';
import '../../../shared/widgets/menu_row.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../visits/visit_services.dart';
import '../bloc/doctors_cubit.dart';
import '../data/doctor_models.dart';
import 'past_visit_screen.dart';

/// How far back the history goes.
enum HistoryPeriod { week, month }

/// Visit history (MR-14): every doctor visit, pulled or still on the
/// phone, by day, with a period filter and a search by doctor. A visit
/// opens its details (MR-17). Works offline.
class VisitHistoryScreen extends StatelessWidget {
  const VisitHistoryScreen({super.key, required this.services, this.clock});

  final VisitServices services;

  /// Injected in tests; defaults to [DateTime.now].
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => DoctorsCubit(
      repo: services.doctors!,
      sync: context.read<SyncCubit>(),
      clock: clock,
    ),
    child: _HistoryView(clock: clock ?? DateTime.now),
  );
}

class _HistoryView extends StatefulWidget {
  const _HistoryView({required this.clock});

  final DateTime Function() clock;

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  HistoryPeriod? _period;
  String _query = '';

  bool _inPeriod(DateTime date) {
    final now = widget.clock();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    return switch (_period) {
      null => true,
      HistoryPeriod.week => !day.isBefore(
        today.subtract(const Duration(days: 6)),
      ),
      HistoryPeriod.month => !day.isBefore(
        today.subtract(const Duration(days: 29)),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final p = context.palette;
    final tag = locale.toLanguageTag();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyTitle)),
      body: BlocBuilder<DoctorsCubit, DoctorsState>(
        builder: (context, state) {
          if (!state.loaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final q = _query.trim().toLowerCase();
          String name(String id) =>
              state.doctor(id)?.account.name(locale) ?? id;
          final visits = [
            for (final v in state.allHistory)
              if (_inPeriod(v.date) &&
                  (q.isEmpty ||
                      (state.doctor(v.accountId)?.account.names.values ??
                              const <String>[])
                          .any((n) => n.toLowerCase().contains(q))))
                v,
          ];
          final days = <DateTime, List<PastVisit>>{};
          for (final v in visits) {
            final d = DateTime(v.date.year, v.date.month, v.date.day);
            (days[d] ??= []).add(v);
          }
          return ListView(
            key: const Key('history.list'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              TextField(
                key: const Key('history.search'),
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.historySearch,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ChipFilterBar<HistoryPeriod>(
                keyPrefix: 'history.period',
                options: [
                  (null, l10n.historyAll),
                  (HistoryPeriod.week, l10n.historyWeek),
                  (HistoryPeriod.month, l10n.historyMonth),
                ],
                selected: _period,
                onSelected: (v) => setState(() => _period = v),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.historyCount(visits.length),
                key: const Key('history.count'),
                style: theme.textTheme.bodySmall,
              ),
              if (visits.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Text(
                    l10n.historyEmpty,
                    key: const Key('history.empty'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: p.ink6),
                  ),
                ),
              for (final e in days.entries) ...[
                SectionHeader(DateFormat.yMMMEd(tag).format(e.key)),
                MenuList(
                  children: [
                    for (final v in e.value)
                      MenuRow(
                        key: Key('history.visit.${v.id}'),
                        leading: InitialsAvatar(name(v.accountId)),
                        title: name(v.accountId),
                        subtitle: [
                          ?v.time,
                          v.productIds
                              .map((id) => state.productName(id, locale))
                              .join(', '),
                        ].where((s) => s.isNotEmpty).join(' · '),
                        trailing: v.waiting
                            ? StatusChip(
                                text: l10n.doctorVisitWaiting,
                                tone: ChipTone.amber,
                                icon: Icons.cloud_upload_outlined,
                              )
                            : StatusChip(
                                text: l10n.historySynced,
                                tone: ChipTone.green,
                                icon: Icons.verified_user_outlined,
                              ),
                        onTap: () {
                          final cubit = context.read<DoctorsCubit>();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => BlocProvider.value(
                                value: cubit,
                                child: PastVisitScreen(
                                  doctorId: v.accountId,
                                  visitId: v.id,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 4),
              ],
            ],
          );
        },
      ),
    );
  }
}
