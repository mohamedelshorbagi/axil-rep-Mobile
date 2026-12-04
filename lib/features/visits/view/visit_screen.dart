import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/location/location_service.dart';
import '../../plan/data/plan_models.dart';
import '../bloc/visit_cubit.dart';
import '../data/visit_models.dart';

/// One visit: check-in (MR-07), then the report (MR-08).
class VisitScreen extends StatelessWidget {
  const VisitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return BlocBuilder<VisitCubit, VisitState>(
      builder: (context, state) {
        final account = state.account;
        return Scaffold(
          appBar: AppBar(
            title: Text(account?.name(locale) ?? state.visit.accountId),
          ),
          body: state.checkedIn
              ? _Report(state: state)
              : _CheckIn(state: state),
          bottomNavigationBar: state.checkedIn
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton.icon(
                      key: const Key('visit.finish'),
                      onPressed: () => _finish(context),
                      icon: const Icon(Icons.check),
                      label: Text(AppLocalizations.of(context).visitFinish),
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  static Future<void> _finish(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (await context.read<VisitCubit>().finish()) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.visitSaved)));
    }
  }
}

class _CheckIn extends StatefulWidget {
  const _CheckIn({required this.state});

  final VisitState state;

  @override
  State<_CheckIn> createState() => _CheckInState();
}

class _CheckInState extends State<_CheckIn> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final state = widget.state;
    final cubit = context.read<VisitCubit>();
    final account = state.account;
    final far = state.far;
    final problem = state.problem;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _AccountCard(account: account, locale: locale),
        const SizedBox(height: 16),
        Text(l10n.checkInTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.checkInHelp),
        if (account != null && account.lat == null) ...[
          const SizedBox(height: 8),
          Text(l10n.checkInNoPin, style: theme.textTheme.bodySmall),
        ],
        const SizedBox(height: 16),
        if (state.locating)
          Row(
            key: const Key('visit.locating'),
            children: [
              const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Text(l10n.checkInLocating),
            ],
          )
        else if (far != null)
          Card(
            key: const Key('visit.far'),
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.checkInFar(far.distanceM.round(), state.radiusM),
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.checkInFarHelp),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('visit.farReason'),
                    controller: _reason,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.checkInFarReason,
                      border: const OutlineInputBorder(),
                      filled: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      TextButton(
                        onPressed: cubit.cancelFar,
                        child: Text(l10n.checkInTryAgain),
                      ),
                      const Spacer(),
                      FilledButton(
                        key: const Key('visit.farConfirm'),
                        onPressed: _reason.text.trim().isEmpty
                            ? null
                            : () => cubit.confirmFar(_reason.text),
                        child: Text(l10n.checkInAnyway),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        else ...[
          if (problem != null) ...[
            Card(
              key: const Key('visit.problem'),
              child: ListTile(
                leading: const Icon(Icons.location_off),
                title: Text(switch (problem) {
                  LocationDenied(permanently: true) =>
                    l10n.checkInDeniedForever,
                  LocationDenied() => l10n.checkInDenied,
                  LocationOff() => l10n.checkInOff,
                  _ => l10n.checkInUnavailable,
                }),
              ),
            ),
            if (problem is LocationDenied && problem.permanently)
              TextButton(
                key: const Key('visit.openSettings'),
                onPressed: cubit.openLocationSettings,
                child: Text(l10n.checkInOpenSettings),
              ),
            const SizedBox(height: 8),
          ],
          FilledButton.icon(
            key: const Key('visit.checkIn'),
            onPressed: cubit.checkIn,
            icon: const Icon(Icons.my_location),
            label: Text(
              problem == null ? l10n.checkInButton : l10n.checkInTryAgain,
            ),
          ),
        ],
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.account, required this.locale});

  final PlanAccount? account;
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final a = account;
    if (a == null) return const SizedBox.shrink();
    final address = a.address(locale);
    return Card(
      child: ListTile(
        leading: Icon(
          a.isPharmacy ? Icons.storefront_outlined : Icons.person_outline,
        ),
        title: Text(a.specialty(locale)),
        subtitle: Text(
          [
            if (address.isNotEmpty) address,
            if (a.windowLabel != null) l10n.planAllowed(a.windowLabel!),
          ].join('\n'),
        ),
      ),
    );
  }
}

class _Report extends StatefulWidget {
  const _Report({required this.state});

  final VisitState state;

  @override
  State<_Report> createState() => _ReportState();
}

class _ReportState extends State<_Report> {
  late final _notes = TextEditingController(text: widget.state.visit.notes);

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final state = widget.state;
    final visit = state.visit;
    final cubit = context.read<VisitCubit>();
    final checkIn = visit.checkIn!;
    final at = checkIn.at.toLocal();
    final time = formatMinutes(at.hour * 60 + at.minute);
    final distance = checkIn.distanceM;
    String mmss(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          key: const Key('visit.checkedIn'),
          color: checkIn.farReason != null || checkIn.mocked
              ? theme.colorScheme.errorContainer
              : theme.colorScheme.secondaryContainer,
          child: ListTile(
            leading: const Icon(Icons.verified_user_outlined),
            title: Text(
              distance == null
                  ? l10n.checkInDoneNoPin(time)
                  : l10n.checkInDone(time, distance.round()),
            ),
            subtitle: checkIn.farReason == null && !checkIn.mocked
                ? null
                : Text(
                    [
                      if (checkIn.farReason != null) l10n.checkInFlagged,
                      if (checkIn.mocked) l10n.checkInMocked,
                    ].join('\n'),
                    key: const Key('visit.flagged'),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.visitProducts, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in state.products)
              FilterChip(
                key: Key('visit.product.${p.id}'),
                label: Text(p.name(locale)),
                selected: visit.products.contains(p.id),
                onSelected: (_) => cubit.toggleProduct(p.id),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.visitFeedback, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<DoctorFeedback>(
          key: const Key('visit.feedback'),
          emptySelectionAllowed: true,
          segments: [
            for (final f in DoctorFeedback.values)
              ButtonSegment(
                value: f,
                label: Text(switch (f) {
                  DoctorFeedback.positive => l10n.feedbackPositive,
                  DoctorFeedback.neutral => l10n.feedbackNeutral,
                  DoctorFeedback.concerned => l10n.feedbackConcerned,
                }, key: Key('visit.feedback.${f.name}')),
              ),
          ],
          selected: {?visit.feedback},
          onSelectionChanged: (s) {
            if (s.isNotEmpty) cubit.setFeedback(s.first);
          },
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('visit.notes'),
          controller: _notes,
          minLines: 3,
          maxLines: 6,
          onChanged: cubit.setNotes,
          decoration: InputDecoration(
            labelText: l10n.visitNotes,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.visitVoiceNotes, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: IconButton.filled(
              key: const Key('visit.record'),
              tooltip: state.recording
                  ? l10n.visitStopRecording
                  : l10n.visitRecord,
              onPressed: state.recording
                  ? cubit.stopRecording
                  : cubit.startRecording,
              icon: Icon(state.recording ? Icons.stop : Icons.mic),
            ),
            title: state.recording
                ? Text(
                    '${l10n.visitRecording} ${mmss(state.recordSeconds)}',
                    key: const Key('visit.recording'),
                  )
                : Text(l10n.visitRecord),
            subtitle: Text(l10n.visitVoiceLimit),
          ),
        ),
        if (state.micDenied)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.visitMicDenied,
              key: const Key('visit.micDenied'),
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        for (final (i, n) in visit.voiceNotes.indexed)
          ListTile(
            key: Key('visit.voice.$i'),
            leading: const Icon(Icons.graphic_eq),
            title: Text(l10n.visitVoiceNote(i + 1)),
            subtitle: Text(mmss(n.seconds), textDirection: TextDirection.ltr),
            trailing: IconButton(
              key: Key('visit.voice.$i.remove'),
              tooltip: l10n.visitDeleteNote,
              onPressed: () => cubit.removeVoiceNote(n.id),
              icon: const Icon(Icons.delete_outline),
            ),
          ),
      ],
    );
  }
}
