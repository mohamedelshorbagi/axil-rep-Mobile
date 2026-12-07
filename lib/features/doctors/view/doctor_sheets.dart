import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';
import '../bloc/doctors_cubit.dart';
import '../data/doctor_models.dart';
import 'doctor_labels.dart';

/// Suggest a change to [doctor] (MR-06). The manager approves it before
/// the profile changes; until then the profile shows it as waiting.
Future<void> showSuggestChangeSheet(
  BuildContext context,
  DoctorsCubit cubit,
  DoctorProfile doctor,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => _ChangeSheet(cubit: cubit, doctor: doctor),
);

/// Suggest a doctor who is not in the list (MR-05).
Future<void> showSuggestDoctorSheet(BuildContext context, DoctorsCubit cubit) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SuggestSheet(cubit: cubit),
    );

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.help,
    required this.children,
  });

  final String title;
  final String help;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(help, style: TextStyle(fontSize: 12.5, color: p.ink6)),
              const SizedBox(height: 14),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: context.palette.ink7,
      ),
    ),
  );
}

class _ChangeSheet extends StatefulWidget {
  const _ChangeSheet({required this.cubit, required this.doctor});

  final DoctorsCubit cubit;
  final DoctorProfile doctor;

  @override
  State<_ChangeSheet> createState() => _ChangeSheetState();
}

class _ChangeSheetState extends State<_ChangeSheet> {
  late DoctorProfile _draft = widget.doctor;
  late final _phone = TextEditingController(text: widget.doctor.phone ?? '');
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _set(DoctorProfile d) => setState(() {
    _draft = d;
    _error = null;
  });

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final after = _draft.copyWith(phone: _phone.text);
    final sent = await widget.cubit.suggestChange(widget.doctor, after);
    if (!mounted) return;
    if (!sent) {
      setState(() => _error = l10n.doctorChangeNothing);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final state = widget.cubit.state;
    // The doctor's own pharmacies first, then the rest of the rep's.
    final pharmacies = [
      for (final id in widget.doctor.pharmacyIds) ?state.pharmacy(id),
      for (final e in state.accounts.entries)
        if (e.value['type'] == 'pharmacy' &&
            !widget.doctor.pharmacyIds.contains(e.key))
          ?state.pharmacy(e.key),
    ];
    Widget yesNoSeg(String key, bool? value, ValueChanged<bool> onChanged) =>
        SegmentedButton<bool>(
          key: Key('doctorChange.$key'),
          emptySelectionAllowed: true,
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: true, label: Text(l10n.doctorYes)),
            ButtonSegment(value: false, label: Text(l10n.doctorNo)),
          ],
          selected: {?value},
          onSelectionChanged: (s) {
            if (s.isNotEmpty) onChanged(s.first);
          },
        );
    return _SheetFrame(
      title: l10n.doctorSuggestChange,
      help: '${widget.doctor.account.name(locale)} · ${l10n.doctorChangeHelp}',
      children: [
        _Label(l10n.doctorFactTitle),
        DropdownButtonFormField<DoctorTitle>(
          key: const Key('doctorChange.title'),
          initialValue: _draft.title,
          items: [
            for (final t in DoctorTitle.values)
              DropdownMenuItem(
                value: t,
                child: Text(doctorTitleLabel(l10n, t)),
              ),
          ],
          onChanged: (t) => _set(_draft.copyWith(title: t)),
        ),
        _Label(l10n.doctorFactStaff),
        yesNoSeg(
          'staff',
          _draft.universityStaff,
          (v) => _set(_draft.copyWith(universityStaff: v)),
        ),
        _Label(l10n.doctorFactPatients),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in PatientLoad.values)
              ChoiceChip(
                key: Key('doctorChange.patients.${p.name}'),
                label: Text(patientLoadLabel(l10n, p)),
                selected: _draft.patients == p,
                onSelected: (_) => _set(_draft.copyWith(patients: p)),
              ),
          ],
        ),
        _Label(l10n.doctorFactPatientClass),
        Wrap(
          spacing: 8,
          children: [
            for (final c in const ['A', 'B', 'C'])
              FilterChip(
                key: Key('doctorChange.class.$c'),
                label: Text(l10n.doctorsClass(c)),
                selected: _draft.patientClasses.contains(c),
                onSelected: (on) => _set(
                  _draft.copyWith(
                    patientClasses: on
                        ? ([..._draft.patientClasses, c]..sort())
                        : [
                            for (final x in _draft.patientClasses)
                              if (x != c) x,
                          ],
                  ),
                ),
              ),
          ],
        ),
        _Label(l10n.doctorFactPrescriber),
        yesNoSeg(
          'prescriber',
          _draft.prescriber,
          (v) => _set(_draft.copyWith(prescriber: v)),
        ),
        _Label(l10n.doctorPhoneOptional),
        TextField(
          key: const Key('doctorChange.phone'),
          controller: _phone,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          onChanged: (_) => setState(() => _error = null),
        ),
        if (pharmacies.isNotEmpty) ...[
          _Label(l10n.doctorLinkedPharmacies),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final ph in pharmacies)
                FilterChip(
                  key: Key('doctorChange.pharmacy.${ph.id}'),
                  label: Text(ph.name(locale)),
                  selected: _draft.pharmacyIds.contains(ph.id),
                  onSelected: (on) => _set(
                    _draft.copyWith(
                      pharmacyIds: on
                          ? [..._draft.pharmacyIds, ph.id]
                          : [
                              for (final x in _draft.pharmacyIds)
                                if (x != ph.id) x,
                            ],
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            key: const Key('doctorChange.error'),
            style: TextStyle(color: context.palette.red),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton.icon(
          key: const Key('doctorChange.send'),
          icon: const Icon(Icons.send_outlined),
          label: Text(l10n.doctorSendToManager),
          onPressed: _send,
        ),
      ],
    );
  }
}

class _SuggestSheet extends StatefulWidget {
  const _SuggestSheet({required this.cubit});

  final DoctorsCubit cubit;

  @override
  State<_SuggestSheet> createState() => _SuggestSheetState();
}

class _SuggestSheetState extends State<_SuggestSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _specialty = TextEditingController();
  final _place = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _specialty, _place, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    await widget.cubit.suggestDoctor(
      name: _name.text,
      specialty: _specialty.text,
      place: _place.text,
      phone: _phone.text,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null;
    Widget field(
      String key,
      String label,
      TextEditingController c, {
      bool needed = true,
      TextInputType? type,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: Key('doctorSuggest.$key'),
        controller: c,
        keyboardType: type,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(labelText: label),
        validator: needed ? required : null,
      ),
    );
    return _SheetFrame(
      title: l10n.doctorSuggestTitle,
      help: l10n.doctorChangeHelp,
      children: [
        Form(
          key: _form,
          child: Column(
            children: [
              field('name', l10n.doctorSuggestName, _name),
              field('specialty', l10n.doctorSuggestSpecialty, _specialty),
              field('place', l10n.doctorSuggestPlace, _place),
              field(
                'phone',
                l10n.doctorPhoneOptional,
                _phone,
                needed: false,
                type: TextInputType.phone,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        FilledButton.icon(
          key: const Key('doctorSuggest.send'),
          icon: const Icon(Icons.send_outlined),
          label: Text(l10n.doctorSendToManager),
          onPressed: _send,
        ),
      ],
    );
  }
}
