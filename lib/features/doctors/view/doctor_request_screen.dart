import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';
import '../bloc/doctors_cubit.dart';
import '../data/doctor_models.dart';
import 'doctor_labels.dart';

/// The three kinds of doctor request (MR-10).
enum RequestKind { normal, manager, marketing }

/// Opens the doctor request screen; the profile shows what was sent.
Future<void> openDoctorRequest(BuildContext context, String doctorId) async {
  final cubit = context.read<DoctorsCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final sent = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: DoctorRequestScreen(doctorId: doctorId),
      ),
    ),
  );
  if (sent != null) {
    messenger.showSnackBar(SnackBar(content: Text(sent)));
  }
}

/// Doctor request (MR-10): what the doctor asked for, kept for the next
/// visit (Normal); a joint visit asked of the manager (My manager); or a
/// marketing activity for the manager to approve (Marketing). Everything
/// is queued, so it works offline.
class DoctorRequestScreen extends StatefulWidget {
  const DoctorRequestScreen({
    super.key,
    required this.doctorId,
    this.clock = DateTime.now,
  });

  final String doctorId;
  final DateTime Function() clock;

  @override
  State<DoctorRequestScreen> createState() => _DoctorRequestScreenState();
}

class _DoctorRequestScreenState extends State<DoctorRequestScreen> {
  final _form = GlobalKey<FormState>();
  final _note = TextEditingController();
  final _estimate = TextEditingController();
  final _purpose = TextEditingController();
  RequestKind _kind = RequestKind.normal;
  late DateTime _date;
  TimeOfDay _time = const TimeOfDay(hour: 13, minute: 0);
  MarketingType _type = MarketingType.conf;
  final Set<String> _products = {};
  bool _productsError = false;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    final now = widget.clock();
    _date = DateTime(now.year, now.month, now.day + 1);
  }

  @override
  void dispose() {
    _note.dispose();
    _estimate.dispose();
    _purpose.dispose();
    super.dispose();
  }

  String get _hhmm =>
      '${_time.hour.toString().padLeft(2, '0')}:'
      '${_time.minute.toString().padLeft(2, '0')}';

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final marketing = _kind == RequestKind.marketing;
    setState(() => _productsError = marketing && _products.isEmpty);
    final valid = _form.currentState!.validate();
    if (!valid || _productsError || _sending) return;
    setState(() => _sending = true);
    final cubit = context.read<DoctorsCubit>();
    final id = widget.doctorId;
    final String message;
    switch (_kind) {
      case RequestKind.normal:
        await cubit.addRequest(id, _note.text);
        message = l10n.requestSavedNormal;
      case RequestKind.manager:
        await cubit.askJointVisit(
          accountId: id,
          note: _note.text,
          date: _date,
          time: _hhmm,
        );
        message = l10n.requestSentJoint;
      case RequestKind.marketing:
        await cubit.askMarketing(
          accountId: id,
          type: _type,
          productIds: _products.toList()..sort(),
          estimateEgp: int.parse(_estimate.text.trim()),
          date: _date,
          purpose: _purpose.text,
        );
        message = l10n.requestSentMarketing;
    }
    if (mounted) Navigator.of(context).pop(message);
  }

  Future<void> _pickDate() async {
    final now = widget.clock();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: today,
      lastDate: DateTime(today.year + 1, today.month, today.day),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final state = context.watch<DoctorsCubit>().state;
    final doctor = state.doctor(widget.doctorId);
    final p = context.palette;
    String? required(String? v) =>
        (v ?? '').trim().isEmpty ? l10n.fieldRequired : null;
    final marketing = _kind == RequestKind.marketing;
    final manager = _kind == RequestKind.manager;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.requestTitle),
            if (doctor != null)
              Text(
                doctor.account.name(locale),
                style: TextStyle(fontSize: 12.5, color: p.ink6),
              ),
          ],
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _KindTiles(
              value: _kind,
              onChanged: (k) => setState(() {
                _kind = k;
                _productsError = false;
              }),
            ),
            const SizedBox(height: 16),
            if (!marketing) ...[
              TextFormField(
                key: const Key('request.note'),
                controller: _note,
                minLines: 3,
                maxLines: 6,
                validator: required,
                decoration: InputDecoration(
                  labelText: l10n.requestWhat,
                  hintText: l10n.requestWhatHint,
                  alignLabelWithHint: true,
                ),
              ),
              if (manager) ...[
                const SizedBox(height: 12),
                _DateTimeRow(
                  date: _date,
                  time: _hhmm,
                  onDate: _pickDate,
                  onTime: _pickTime,
                ),
              ],
            ] else ...[
              _Label(l10n.requestMarketingType),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in MarketingType.values)
                    ChoiceChip(
                      key: Key('request.mkType.${t.name}'),
                      label: Text(marketingTypeLabel(l10n, t)),
                      selected: _type == t,
                      onSelected: (_) => setState(() => _type = t),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              _Label(l10n.requestProducts),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final pr in state.products)
                    FilterChip(
                      key: Key('request.product.${pr.id}'),
                      label: Text(pr.name(locale)),
                      selected: _products.contains(pr.id),
                      onSelected: (on) => setState(() {
                        on ? _products.add(pr.id) : _products.remove(pr.id);
                        if (_products.isNotEmpty) _productsError = false;
                      }),
                    ),
                ],
              ),
              if (_productsError)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    l10n.requestPickProduct,
                    key: const Key('request.productsError'),
                    style: TextStyle(color: p.red, fontSize: 12.5),
                  ),
                ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('request.estimate'),
                controller: _estimate,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) => (int.tryParse((v ?? '').trim()) ?? 0) < 1
                    ? l10n.fieldRequired
                    : null,
                decoration: InputDecoration(labelText: l10n.requestEstimate),
              ),
              const SizedBox(height: 12),
              _DateTimeRow(date: _date, onDate: _pickDate),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('request.purpose'),
                controller: _purpose,
                minLines: 2,
                maxLines: 5,
                validator: required,
                decoration: InputDecoration(
                  labelText: l10n.requestPurpose,
                  hintText: l10n.requestPurposeHint,
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.requestActualLater,
                style: TextStyle(fontSize: 12.5, color: p.ink6),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(
          key: const Key('request.send'),
          icon: const Icon(Icons.send_rounded),
          label: Text(
            _kind == RequestKind.normal
                ? l10n.requestSave
                : l10n.requestSendManager,
          ),
          onPressed: _sending ? null : _send,
        ),
      ),
    );
  }
}

/// Normal / My manager / Marketing as three tiles with a hint each
/// (`.segm` with a sub-line).
class _KindTiles extends StatelessWidget {
  const _KindTiles({required this.value, required this.onChanged});

  final RequestKind value;
  final ValueChanged<RequestKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final tiles = [
      (RequestKind.normal, l10n.requestNormal, l10n.requestNormalHint),
      (RequestKind.manager, l10n.requestManager, l10n.requestManagerHint),
      (RequestKind.marketing, l10n.requestMarketing, l10n.requestMarketingHint),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.surf2,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (final (kind, title, hint) in tiles)
            Expanded(
              child: Semantics(
                selected: kind == value,
                button: true,
                child: Material(
                  color: kind == value ? p.surf : Colors.transparent,
                  elevation: kind == value ? 1 : 0,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    key: Key('request.kind.${kind.name}'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onChanged(kind),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 4,
                      ),
                      child: Column(
                        children: [
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: kind == value ? p.txt : p.ink7,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            hint,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11, color: p.ink6),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A day, and a time when [time] is given, each opening its picker.
class _DateTimeRow extends StatelessWidget {
  const _DateTimeRow({
    required this.date,
    required this.onDate,
    this.time,
    this.onTime,
  });

  final DateTime date;
  final VoidCallback onDate;
  final String? time;
  final VoidCallback? onTime;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    Widget field(String label, String value, VoidCallback onTap, Key key) =>
        InkWell(
          key: key,
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: InputDecoration(labelText: label),
            child: Text(value),
          ),
        );
    return Row(
      children: [
        Expanded(
          child: field(
            l10n.requestDay,
            DateFormat.yMMMEd(tag).format(date),
            onDate,
            const Key('request.date'),
          ),
        ),
        if (time != null && onTime != null) ...[
          const SizedBox(width: 12),
          Expanded(
            child: field(
              l10n.requestTime,
              ltrIsolate(time!),
              onTime!,
              const Key('request.time'),
            ),
          ),
        ],
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 13,
        color: context.palette.ink7,
      ),
    ),
  );
}
