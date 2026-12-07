import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../../core/theme/field_palette.dart';
import '../../../shared/widgets/chip_filter_bar.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/initials_avatar.dart';
import '../../../shared/widgets/menu_row.dart';
import '../../../shared/widgets/round_icon_button.dart';
import '../../visits/visit_services.dart';
import '../bloc/doctors_cubit.dart';
import 'doctor_screen.dart';
import 'doctor_sheets.dart';

/// Doctors tab (MR-05): the rep's doctors with search and class and
/// specialty filters, and Suggest a doctor.
class DoctorsTab extends StatelessWidget {
  const DoctorsTab({super.key, required this.services});

  /// Needs [VisitServices.doctors]; Start visit uses the rest.
  final VisitServices services;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        DoctorsCubit(repo: services.doctors!, sync: context.read<SyncCubit>()),
    child: BlocBuilder<DoctorsCubit, DoctorsState>(
      builder: (context, state) {
        if (!state.loaded) return const SizedBox.shrink();
        return _DoctorsBody(state: state, services: services);
      },
    ),
  );
}

class _DoctorsBody extends StatelessWidget {
  const _DoctorsBody({required this.state, required this.services});

  final DoctorsState state;
  final VisitServices services;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final p = context.palette;
    final cubit = context.read<DoctorsCubit>();
    final all = state.doctors(locale);
    final list = state.filtered(locale);
    final areas = {for (final d in all) d.area(locale)}
      ..removeWhere((a) => a.isEmpty);
    final classes = {for (final d in all) d.account.accountClass}
      ..removeWhere((c) => c.isEmpty);
    final specialties = state.specialties(locale);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                [
                  l10n.doctorsCount(all.length),
                  if (areas.isNotEmpty)
                    (areas.toList()..sort()).join(
                      locale.languageCode == 'ar' ? '، ' : ', ',
                    ),
                ].join(' · '),
                key: const Key('doctors.count'),
                style: TextStyle(fontSize: 13, color: p.ink6),
              ),
            ),
            RoundIconButton(
              key: const Key('doctors.suggest'),
              icon: Icons.add,
              tooltip: l10n.doctorSuggestNew,
              onPressed: () => showSuggestDoctorSheet(context, cubit),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('doctors.search'),
          onChanged: cubit.search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: l10n.doctorsSearch,
          ),
        ),
        const SizedBox(height: 12),
        if (classes.length > 1) ...[
          ChipFilterBar<String>(
            keyPrefix: 'doctors.class',
            selected: state.visitClass,
            onSelected: cubit.filterClass,
            options: [
              (null, l10n.doctorsAll),
              for (final c in classes.toList()..sort())
                (c, l10n.doctorsClass(c)),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (specialties.length > 1) ...[
          ChipFilterBar<String>(
            keyPrefix: 'doctors.specialty',
            selected: state.specialty,
            onSelected: cubit.filterSpecialty,
            options: [
              (null, l10n.doctorsAllSpecialties),
              for (final e
                  in specialties.entries.toList()
                    ..sort((a, b) => a.value.compareTo(b.value)))
                (e.key, e.value),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (all.isEmpty)
          EmptyState(
            key: const Key('doctors.empty'),
            icon: Icons.medical_services_outlined,
            title: l10n.doctorsEmpty,
          )
        else if (list.isEmpty)
          EmptyState(
            key: const Key('doctors.noMatch'),
            icon: Icons.search_off,
            title: l10n.doctorsNoMatch,
          )
        else
          MenuList(
            children: [
              for (final d in list)
                MenuRow(
                  key: Key('doctors.item.${d.id}'),
                  leading: InitialsAvatar(d.account.name(locale)),
                  title: d.account.name(locale),
                  subtitle: d.account.accountClass.isEmpty
                      ? d.account.specialty(locale)
                      : l10n.doctorSpecClass(
                          d.account.specialty(locale),
                          d.account.accountClass,
                        ),
                  onTap: () => openDoctor(context, services, d.id),
                ),
            ],
          ),
        for (final s in state.suggestedDoctors) ...[
          const SizedBox(height: 10),
          InfoBanner(
            key: Key('doctors.suggested.${s.id}'),
            tone: BannerTone.info,
            icon: Icons.send_outlined,
            text: l10n.doctorSuggestSent(s.name!),
          ),
        ],
      ],
    );
  }
}

/// Opens the doctor profile (MR-06) with the list's cubit, so it stays in
/// step with the list.
Future<void> openDoctor(
  BuildContext context,
  VisitServices services,
  String doctorId,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => BlocProvider.value(
      value: context.read<DoctorsCubit>(),
      child: DoctorScreen(doctorId: doctorId, services: services),
    ),
  ),
);
