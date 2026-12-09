import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';
import '../../../shared/widgets/fact_grid.dart';
import '../../../shared/widgets/field_card.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/initials_avatar.dart';
import '../../../shared/widgets/menu_row.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../plan/data/plan_models.dart';
import '../../visits/view/open_visit.dart';
import '../../visits/view/visit_screen.dart' show requestTypeLabel;
import '../../visits/visit_services.dart';
import '../bloc/doctors_cubit.dart';
import '../data/doctor_models.dart';
import 'doctor_labels.dart';
import 'doctor_request_screen.dart';
import 'doctor_sheets.dart';
import 'past_visit_screen.dart';

/// Doctor profile (MR-06): where and when to visit, the profile facts,
/// linked pharmacies, last visits (each opens its details, MR-17), open
/// requests and what waits for the manager, Suggest a change, Request
/// (MR-10) and Start visit. Reads the pulled records, so it works offline.
class DoctorScreen extends StatelessWidget {
  const DoctorScreen({
    super.key,
    required this.doctorId,
    required this.services,
  });

  final String doctorId;
  final VisitServices services;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final state = context.watch<DoctorsCubit>().state;
    final doctor = state.doctor(doctorId);
    if (doctor == null) {
      return Scaffold(appBar: AppBar());
    }
    final a = doctor.account;
    return Scaffold(
      appBar: AppBar(
        title: Text(a.name(locale)),
        actions: [
          IconButton(
            key: const Key('doctor.suggestChange'),
            tooltip: l10n.doctorSuggestChange,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => showSuggestChangeSheet(
              context,
              context.read<DoctorsCubit>(),
              doctor,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _HeaderCard(doctor: doctor),
          if (state.changePending(doctorId)) ...[
            const SizedBox(height: 10),
            InfoBanner(
              tone: BannerTone.info,
              icon: Icons.schedule,
              textKey: const Key('doctor.changePending'),
              text: l10n.doctorChangePending,
            ),
          ],
          for (final r in state.openRequestsOf(doctorId)) ...[
            const SizedBox(height: 10),
            InfoBanner(
              key: Key('doctor.request.${r.request.id}'),
              icon: Icons.assignment_outlined,
              text: l10n.doctorOpenRequest(
                r.request.note.trim().isEmpty
                    ? requestTypeLabel(l10n, r.request.type)
                    : r.request.note.trim(),
              ),
            ),
          ],
          for (final ask in state.asksOf(doctorId)) ...[
            const SizedBox(height: 10),
            InfoBanner(
              key: Key('doctor.ask.${ask.id}'),
              tone: BannerTone.info,
              icon: ask.joint ? Icons.groups_outlined : Icons.campaign_outlined,
              text: _askText(context, ask),
            ),
          ],
          const SizedBox(height: 8),
          SectionHeader(l10n.doctorProfile),
          FactGrid(facts: _facts(l10n, locale, doctor)),
          const SizedBox(height: 8),
          SectionHeader(l10n.doctorLinkedPharmacies),
          _Pharmacies(
            state: state,
            doctor: doctor,
            onOpen: (ph) => openVisitScreen(
              context,
              repository: services.repository,
              location: services.location,
              recorder: services.recorder,
              visit: context.read<DoctorsCubit>().visitFor(ph.id),
              account: ph,
              subtitle: l10n.pharmacyLinkedTo(
                [
                  for (final d in state.linkedTo(ph.id, locale))
                    d.account.name(locale),
                ].join(', '),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SectionHeader(l10n.doctorLastVisits),
          _LastVisits(state: state, doctorId: doctorId),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('doctor.request'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.assignment_outlined),
                label: Text(l10n.requestButton),
                onPressed: () => openDoctorRequest(context, doctorId),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                key: const Key('doctor.start'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(l10n.visitStart),
                onPressed: () => openVisitScreen(
                  context,
                  repository: services.repository,
                  location: services.location,
                  recorder: services.recorder,
                  visit: context.read<DoctorsCubit>().visitFor(doctorId),
                  account: a,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _askText(BuildContext context, DoctorAsk ask) {
    final l10n = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    final day = ask.date == null ? '' : DateFormat.MMMEd(tag).format(ask.date!);
    if (ask.joint) {
      return l10n.doctorJointPending(
        [day, if (ask.time != null) ltrIsolate(ask.time!)].join(' '),
      );
    }
    return l10n.doctorMarketingPending(
      ask.marketingType == null
          ? l10n.requestMarketing
          : marketingTypeLabel(l10n, ask.marketingType!),
    );
  }

  static List<Fact> _facts(
    AppLocalizations l10n,
    Locale locale,
    DoctorProfile d,
  ) {
    Fact f(String label, String? value, [String? key]) => (
      label: label,
      value: value == null || value.isEmpty ? '—' : value,
      muted: value == null || value.isEmpty,
      key: key == null ? null : Key('doctor.fact.$key'),
    );
    return [
      f(
        l10n.doctorFactTitle,
        d.title == null ? null : doctorTitleLabel(l10n, d.title!),
        'title',
      ),
      f(
        l10n.doctorFactStaff,
        d.universityStaff == null ? null : yesNo(l10n, d.universityStaff!),
      ),
      f(
        l10n.doctorFactPatients,
        d.patients == null ? null : patientLoadLabel(l10n, d.patients!),
      ),
      f(l10n.doctorFactPatientClass, d.patientClasses.join(' · ')),
      f(
        l10n.doctorFactPrescriber,
        d.prescriber == null ? null : yesNo(l10n, d.prescriber!),
      ),
      f(l10n.doctorFactVisitClass, d.account.accountClass, 'class'),
      f(l10n.doctorFactArea, d.area(locale)),
      f(l10n.doctorFactGovernorate, d.governorate(locale)),
      (
        label: l10n.doctorFactPhone,
        // Phone numbers read left to right in Arabic too.
        value: d.phone == null ? l10n.doctorNotAdded : ltrIsolate(d.phone!),
        muted: d.phone == null,
        key: const Key('doctor.fact.phone'),
      ),
    ];
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.doctor});

  final DoctorProfile doctor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final p = context.palette;
    final a = doctor.account;
    final line = [
      if (doctor.title != null) doctorTitleLabel(l10n, doctor.title!),
      a.specialty(locale),
      if (a.accountClass.isNotEmpty) l10n.doctorsClass(a.accountClass),
    ].where((s) => s.isNotEmpty).join(' · ');
    final style = TextStyle(fontSize: 12.5, color: p.ink6);
    // [ltr] (a time range) is its own left-to-right text, so it never
    // reads backwards in Arabic.
    Widget fact(IconData icon, String text, {String? ltr, Key? key}) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 15, color: p.ink6),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: style)),
          if (ltr != null) ...[
            const SizedBox(width: 4),
            Text(ltr, key: key, textDirection: TextDirection.ltr, style: style),
          ],
        ],
      ),
    );
    return FieldCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InitialsAvatar(a.name(locale), size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line,
                  key: const Key('doctor.line'),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                    fontSize: 14,
                  ),
                ),
                if (a.address(locale).isNotEmpty)
                  fact(Icons.place_outlined, a.address(locale)),
                if (a.windowLabel case final w?)
                  fact(
                    Icons.schedule,
                    l10n.doctorVisitsAllowed,
                    ltr: w,
                    key: const Key('doctor.window'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pharmacies extends StatelessWidget {
  const _Pharmacies({
    required this.state,
    required this.doctor,
    required this.onOpen,
  });

  final DoctorsState state;
  final DoctorProfile doctor;

  /// Starts a visit to the linked pharmacy (MR-13).
  final ValueChanged<PlanAccount> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final linked = [for (final id in doctor.pharmacyIds) ?state.pharmacy(id)];
    if (linked.isEmpty) {
      return FieldCard(
        child: Text(
          l10n.doctorNoPharmacies,
          key: const Key('doctor.noPharmacies'),
          style: TextStyle(color: context.palette.ink6),
        ),
      );
    }
    return MenuList(
      children: [
        for (final ph in linked)
          MenuRow(
            key: Key('doctor.pharmacy.${ph.id}'),
            icon: Icons.storefront_outlined,
            mutedIcon: true,
            title: ph.name(locale),
            subtitle: ph.address(locale),
            onTap: () => onOpen(ph),
          ),
      ],
    );
  }
}

class _LastVisits extends StatelessWidget {
  const _LastVisits({required this.state, required this.doctorId});

  final DoctorsState state;
  final String doctorId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final p = context.palette;
    final visits = state.historyOf(doctorId).take(5).toList();
    if (visits.isEmpty) {
      return FieldCard(
        child: Text(
          l10n.doctorNoVisits,
          key: const Key('doctor.noVisits'),
          style: TextStyle(color: p.ink6),
        ),
      );
    }
    final tag = locale.toLanguageTag();
    return MenuList(
      children: [
        for (final v in visits)
          MenuRow(
            key: Key('doctor.visit.${v.id}'),
            onTap: () {
              final cubit = context.read<DoctorsCubit>();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BlocProvider.value(
                    value: cubit,
                    child: PastVisitScreen(doctorId: doctorId, visitId: v.id),
                  ),
                ),
              );
            },
            leading: _DateBox(date: v.date),
            title: DateFormat.yMMMEd(tag).format(v.date),
            subtitle: [
              v.productIds
                  .map((id) => state.productName(id, locale))
                  .join(', '),
              l10n.doctorVisitSamples(v.samples),
            ].where((s) => s.isNotEmpty).join(' · '),
            trailing: v.waiting
                ? StatusChip(
                    text: l10n.doctorVisitWaiting,
                    tone: ChipTone.amber,
                    icon: Icons.cloud_upload_outlined,
                  )
                : null,
          ),
      ],
    );
  }
}

/// Day number over the short month (`.daybox`).
class _DateBox extends StatelessWidget {
  const _DateBox({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tag = Localizations.localeOf(context).toLanguageTag();
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: p.soft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            DateFormat.d(tag).format(date),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              height: 1.1,
              color: p.txt,
            ),
          ),
          Text(
            DateFormat.MMM(tag).format(date),
            style: TextStyle(fontSize: 9.5, height: 1.1, color: p.txt),
          ),
        ],
      ),
    );
  }
}
