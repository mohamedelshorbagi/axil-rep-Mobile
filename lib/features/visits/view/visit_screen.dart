import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';
import '../../../shared/widgets/check_in_panel.dart';
import '../../../shared/widgets/field_card.dart';
import '../../../shared/widgets/slide_time_bars.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../decks/data/deck_models.dart';
import '../../decks/view/deck_player_screen.dart';
import '../../samples/view/signature_pad.dart';
import '../../../shared/widgets/qty_stepper.dart';
import 'visit_summary_screen.dart';
import '../../plan/data/plan_models.dart';
import '../bloc/visit_cubit.dart';
import '../data/visit_models.dart';

/// One visit: check-in (MR-07), then the report (MR-08).
class VisitScreen extends StatelessWidget {
  const VisitScreen({super.key, this.subtitle});

  /// Under the name, e.g. the doctors a pharmacy is linked to (MR-13).
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return BlocBuilder<VisitCubit, VisitState>(
      builder: (context, state) {
        final account = state.account;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(account?.name(locale) ?? state.visit.accountId),
                if (subtitle case final String s when s.isNotEmpty)
                  Text(
                    s,
                    key: const Key('visit.subtitle'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          body: state.checkedIn
              ? _Report(state: state)
              : _CheckIn(state: state),
          bottomNavigationBar: state.checkedIn
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (state.finishProblem case final problem?)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              switch (problem) {
                                FinishProblem.noProduct => AppLocalizations.of(
                                  context,
                                ).finishNoProduct,
                                FinishProblem.unrated => AppLocalizations.of(
                                  context,
                                ).finishUnrated,
                                FinishProblem.unsigned => AppLocalizations.of(
                                  context,
                                ).finishUnsigned,
                              },
                              key: const Key('visit.finishProblem'),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        FilledButton.icon(
                          key: const Key('visit.finish'),
                          onPressed: () => _finish(context),
                          icon: const Icon(Icons.check),
                          label: Text(AppLocalizations.of(context).visitFinish),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  /// Saves and queues the visit, then shows its summary (MR-11).
  static Future<void> _finish(BuildContext context) async {
    final navigator = Navigator.of(context);
    final locale = Localizations.localeOf(context);
    final cubit = context.read<VisitCubit>();
    final before = cubit.state;
    if (!await cubit.finish()) return;
    final visit = before.visit, checkIn = visit.checkIn!;
    final at = checkIn.at.toLocal();
    final names = {for (final p in before.products) p.id: p.name(locale)};
    final products = visit.products.toList()..sort();
    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => VisitSummaryScreen(
          summary: VisitSummary(
            name: before.account?.name(locale) ?? '',
            minutes: DateTime.now()
                .difference(checkIn.at)
                .inMinutes
                .clamp(0, 24 * 60),
            checkInTime:
                '${at.hour.toString().padLeft(2, '0')}:'
                '${at.minute.toString().padLeft(2, '0')}',
            distanceM: checkIn.distanceM?.round(),
            products: [for (final p in products) names[p] ?? p],
            sampleUnits: visit.sampleUnits,
            signed: visit.signature != null,
            voiceNotes: visit.voiceNotes.length,
            pharmacy: before.account?.isPharmacy ?? false,
          ),
        ),
      ),
    );
  }
}

class _CheckIn extends StatelessWidget {
  const _CheckIn({required this.state});

  final VisitState state;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final cubit = context.read<VisitCubit>();
    final account = state.account;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _AccountCard(account: account, locale: locale),
        const SizedBox(height: 16),
        CheckInPanel(
          keyPrefix: 'visit',
          place: (account?.isPharmacy ?? false)
              ? CheckInPlace.pharmacy
              : CheckInPlace.clinic,
          radiusM: state.radiusM,
          locating: state.locating,
          far: state.far,
          problem: state.problem,
          hasPin: account == null || account.lat != null,
          onCheckIn: cubit.checkIn,
          onConfirmFar: cubit.confirmFar,
          onCancelFar: cubit.cancelFar,
          onOpenSettings: cubit.openLocationSettings,
        ),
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

/// Products on the pharmacy's shelf (MR-13): a count per product, 0 when
/// it is not on the shelf.
class _Availability extends StatelessWidget {
  const _Availability({required this.state});

  final VisitState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final p = context.palette;
    final cubit = context.read<VisitCubit>();
    final counted = state.visit.availability;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.visitAvailability, icon: Icons.inventory_outlined),
        FieldCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: [
              for (final prod in state.products)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prod.name(locale),
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(
                              switch (counted[prod.id]) {
                                null => l10n.visitNotCounted,
                                0 => l10n.visitNotOnShelf,
                                _ => l10n.visitOnShelf,
                              },
                              key: Key('visit.avail.${prod.id}.status'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: counted[prod.id] == 0
                                    ? p.amberInk
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                      QtyStepper(
                        keyPrefix: 'visit.avail',
                        id: prod.id,
                        qty: counted[prod.id],
                        onStep: (d) => cubit.stepAvailability(prod.id, d),
                        onSet: (q) => cubit.setAvailability(prod.id, q),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Samples handed out in the visit, within the bag, and the doctor's
/// signature for them (MR-08).
class _SamplesGiven extends StatelessWidget {
  const _SamplesGiven({required this.state});

  final VisitState state;

  Future<void> _add(BuildContext context) async {
    final cubit = context.read<VisitCubit>();
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final names = {for (final p in state.products) p.id: p.name(locale)};
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final line in state.bag.lines)
              if (!state.visit.samples.containsKey(line.productId))
                ListTile(
                  key: Key('visit.samples.pick.${line.productId}'),
                  enabled: line.left > 0,
                  title: Text(names[line.productId] ?? line.productId),
                  subtitle: Text(l10n.samplesLeftInBag(line.left)),
                  onTap: () => Navigator.of(context).pop(line.productId),
                ),
          ],
        ),
      ),
    );
    if (picked != null) await cubit.addSampleProduct(picked);
  }

  Future<void> _sign(BuildContext context) async {
    final cubit = context.read<VisitCubit>();
    final locale = Localizations.localeOf(context);
    final strokes = await openSignaturePad(
      context,
      doctorName: state.account?.name(locale) ?? '',
      units: state.visit.sampleUnits,
    );
    if (strokes != null) await cubit.sign(strokes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final p = context.palette;
    final cubit = context.read<VisitCubit>();
    final visit = state.visit;
    final names = {for (final x in state.products) x.id: x.name(locale)};
    final canAdd = state.bag.lines.any(
      (l) => !visit.samples.containsKey(l.productId),
    );
    final signature = visit.signature;
    final units = visit.sampleUnits;
    String hhmm(DateTime t) {
      final l = t.toLocal();
      return '${l.hour.toString().padLeft(2, '0')}:'
          '${l.minute.toString().padLeft(2, '0')}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l10n.visitSamples,
          icon: Icons.inventory_2_outlined,
          action: canAdd ? l10n.visitSamplesAdd : null,
          onAction: canAdd ? () => _add(context) : null,
          actionKey: const Key('visit.samples.add'),
        ),
        FieldCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.bag.lines.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    l10n.visitSamplesNoBag,
                    key: const Key('visit.samples.noBag'),
                    style: theme.textTheme.bodySmall,
                  ),
                )
              else if (visit.samples.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    l10n.visitSamplesNone,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              for (final e in visit.samples.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              names[e.key] ?? e.key,
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(
                              l10n.samplesLeftInBag(
                                state.leftAfterVisit(e.key),
                              ),
                              key: Key('visit.sample.${e.key}.left'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: state.leftAfterVisit(e.key) < 10
                                    ? p.amberInk
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                      QtyStepper(
                        keyPrefix: 'visit.sample',
                        id: e.key,
                        qty: e.value,
                        max: state.bag.left(e.key),
                        onStep: (d) => cubit.stepSample(e.key, d),
                        onSet: (q) => cubit.setSample(e.key, q),
                      ),
                    ],
                  ),
                ),
              if (state.bag.lines.isNotEmpty) ...[
                const Divider(height: 12),
                Row(
                  children: [
                    Icon(
                      signature != null
                          ? Icons.check_circle
                          : Icons.draw_outlined,
                      color: signature != null ? p.green : p.ink6,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.visitSignature,
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            signature != null
                                ? l10n.visitSignedAt(
                                    state.account?.name(locale) ?? '',
                                    hhmm(signature.at),
                                  )
                                : l10n.visitSignatureNeeded,
                            key: const Key('visit.signature.status'),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (signature == null)
                      OutlinedButton(
                        key: const Key('visit.signature.collect'),
                        onPressed: units > 0 ? () => _sign(context) : null,
                        child: Text(l10n.visitSignatureCollect),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// A deck on the phone with its Present button (MR-08), and the time
/// shown once it was presented in this visit.
class _DeckCard extends StatelessWidget {
  const _DeckCard({
    required this.deck,
    required this.seconds,
    required this.onPresent,
  });

  final Deck deck;
  final List<int>? seconds;
  final VoidCallback onPresent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final p = context.palette;
    final total = seconds?.fold(0, (a, b) => a + b) ?? 0;
    return FieldCard(
      key: Key('visit.deck.${deck.id}'),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: p.soft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(Icons.slideshow_outlined, color: p.txt),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(deck.name(locale), style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  l10n.visitDeckInfo(deck.slides.length),
                  style: theme.textTheme.bodySmall,
                ),
                if (total > 0) ...[
                  const SizedBox(height: 4),
                  StatusChip(
                    text: l10n.visitPresented(SlideTimeBars.mmss(total)),
                    tone: ChipTone.green,
                    icon: Icons.check,
                    textKey: Key('visit.deck.${deck.id}.presented'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonalIcon(
            key: Key('visit.deck.${deck.id}.present'),
            onPressed: onPresent,
            icon: const Icon(Icons.play_arrow),
            label: Text(l10n.visitPresent),
          ),
        ],
      ),
    );
  }
}

class _ReportState extends State<_Report> {
  late final _notes = TextEditingController(text: widget.state.visit.notes);

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _addRequest(BuildContext context) async {
    final cubit = context.read<VisitCubit>();
    final result = await showModalBottomSheet<(RequestType, String)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _RequestSheet(),
    );
    if (result != null) await cubit.addRequest(result.$1, result.$2);
  }

  Future<void> _present(BuildContext context, Deck deck) async {
    final cubit = context.read<VisitCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final saved = AppLocalizations.of(context).deckSaved;
    final seconds = await openDeckPlayer(context, deck);
    if (seconds == null || seconds.every((s) => s <= 0)) return;
    await cubit.savePresentation(deck.productId, seconds);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(saved)));
  }

  Future<void> _addReminder(BuildContext context) async {
    final cubit = context.read<VisitCubit>();
    final result = await showModalBottomSheet<(int, String)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _ReminderSheet(),
    );
    if (result != null) await cubit.addReminder(result.$1, result.$2);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final state = widget.state;
    final visit = state.visit;
    final pharmacy = state.account?.isPharmacy ?? false;
    final cubit = context.read<VisitCubit>();
    String mmss(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CheckedInCard(
          keyPrefix: 'visit',
          place: pharmacy ? CheckInPlace.pharmacy : CheckInPlace.clinic,
          checkIn: visit.checkIn!,
        ),
        const SizedBox(height: 16),
        if (pharmacy) ...[
          _Availability(state: state),
        ] else ...[
          SectionHeader(
            l10n.visitPresentations,
            icon: Icons.slideshow_outlined,
          ),
          if (state.decks.isEmpty)
            Text(
              l10n.visitNoDecks,
              key: const Key('visit.noDecks'),
              style: theme.textTheme.bodySmall,
            ),
          for (final d in state.decks) ...[
            _DeckCard(
              deck: d,
              seconds: visit.slideSeconds[d.productId],
              onPresent: () => _present(context, d),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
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
          if (visit.products.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(l10n.visitRatingHelp, style: theme.textTheme.bodySmall),
            for (final p in state.products)
              if (visit.products.contains(p.id))
                _RatingRow(
                  productId: p.id,
                  name: p.name(locale),
                  stars: visit.ratings[p.id] ?? 0,
                  onRate: (n) => cubit.rate(p.id, n),
                ),
          ],
          const SizedBox(height: 16),
          _SamplesGiven(state: state),
        ],
        if (!pharmacy) ...[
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
        ],
        const SizedBox(height: 16),
        TextField(
          key: const Key('visit.notes'),
          controller: _notes,
          minLines: 3,
          maxLines: 6,
          onChanged: cubit.setNotes,
          decoration: InputDecoration(
            labelText: pharmacy
                ? l10n.visitPharmacistFeedback
                : l10n.visitNotes,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          key: const Key('visit.joint'),
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.group_outlined),
          title: Text(l10n.visitJoint),
          value: visit.joint,
          onChanged: cubit.setJoint,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.visitRequests,
                style: theme.textTheme.titleSmall,
              ),
            ),
            TextButton.icon(
              key: const Key('visit.addRequest'),
              onPressed: () => _addRequest(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.visitAddRequest),
            ),
          ],
        ),
        for (final (i, r) in visit.requests.indexed)
          ListTile(
            key: Key('visit.request.$i'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.assignment_outlined),
            title: Text(requestTypeLabel(l10n, r.type)),
            subtitle: r.note.isEmpty ? null : Text(r.note),
            trailing: IconButton(
              key: Key('visit.request.$i.remove'),
              tooltip: l10n.planRemove,
              onPressed: () => cubit.removeRequest(r.id),
              icon: const Icon(Icons.delete_outline),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.visitReminders,
                style: theme.textTheme.titleSmall,
              ),
            ),
            TextButton.icon(
              key: const Key('visit.addReminder'),
              onPressed: () => _addReminder(context),
              icon: const Icon(Icons.alarm_add_outlined),
              label: Text(l10n.visitAddReminder),
            ),
          ],
        ),
        for (final (i, r) in visit.reminders.indexed)
          ListTile(
            key: Key('visit.reminder.$i'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.alarm_outlined),
            title: Text(r.note.isEmpty ? l10n.visitReminders : r.note),
            subtitle: Text(l10n.reminderDue(dueLabel(context, r.due))),
            trailing: IconButton(
              key: Key('visit.reminder.$i.remove'),
              tooltip: l10n.planRemove,
              onPressed: () => cubit.removeReminder(r.id),
              icon: const Icon(Icons.delete_outline),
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
            child: InfoBanner(
              text: l10n.visitMicDenied,
              textKey: const Key('visit.micDenied'),
              tone: BannerTone.error,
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

String requestTypeLabel(AppLocalizations l10n, RequestType type) =>
    switch (type) {
      RequestType.samples => l10n.requestSamples,
      RequestType.literature => l10n.requestLiterature,
      RequestType.medicalInfo => l10n.requestMedicalInfo,
      RequestType.meeting => l10n.requestMeeting,
      RequestType.other => l10n.requestOther,
    };

/// "Tue 8 Dec" in the current language.
String dueLabel(BuildContext context, DateTime due) =>
    DateFormat.MMMEd(Localizations.localeOf(context).toLanguageTag())
        .format(due);

/// 1 to 5 stars for one product presented (G7).
class _RatingRow extends StatelessWidget {
  const _RatingRow({
    required this.productId,
    required this.name,
    required this.stars,
    required this.onRate,
  });

  final String productId;
  final String name;
  final int stars;
  final ValueChanged<int> onRate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Row(
      key: Key('visit.rating.$productId'),
      children: [
        Expanded(child: Text(name)),
        for (var n = 1; n <= 5; n++)
          IconButton(
            key: Key('visit.rating.$productId.$n'),
            visualDensity: VisualDensity.compact,
            tooltip: l10n.visitStars(n),
            onPressed: () => onRate(n),
            icon: Icon(
              n <= stars ? Icons.star : Icons.star_border,
              color: n <= stars ? scheme.primary : scheme.outline,
            ),
          ),
      ],
    );
  }
}

/// What the doctor asked for: a type and optional details.
class _RequestSheet extends StatefulWidget {
  const _RequestSheet();

  @override
  State<_RequestSheet> createState() => _RequestSheetState();
}

class _RequestSheetState extends State<_RequestSheet> {
  final _note = TextEditingController();
  RequestType? _type;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = _type;
    return _Sheet(
      title: l10n.visitAddRequest,
      saveKey: 'visit.requestSave',
      onSave: type == null
          ? null
          : () => Navigator.of(context).pop((type, _note.text)),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in RequestType.values)
              ChoiceChip(
                key: Key('visit.requestType.${t.name}'),
                label: Text(requestTypeLabel(l10n, t)),
                selected: t == type,
                onSelected: (_) => setState(() => _type = t),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('visit.requestNote'),
          controller: _note,
          decoration: InputDecoration(
            labelText: l10n.requestNote,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}

/// A follow-up for this doctor: when, and what.
class _ReminderSheet extends StatefulWidget {
  const _ReminderSheet();

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet> {
  final _note = TextEditingController();
  int _days = 7;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Sheet(
      title: l10n.visitAddReminder,
      saveKey: 'visit.reminderSave',
      onSave: _note.text.trim().isEmpty
          ? null
          : () => Navigator.of(context).pop((_days, _note.text)),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final (days, label) in [
              (1, l10n.reminderTomorrow),
              (7, l10n.reminderNextWeek),
              (14, l10n.reminderTwoWeeks),
            ])
              ChoiceChip(
                key: Key('visit.reminderIn.$days'),
                label: Text(label),
                selected: _days == days,
                onSelected: (_) => setState(() => _days = days),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('visit.reminderNote'),
          controller: _note,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.reminderNote,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.title,
    required this.saveKey,
    required this.onSave,
    required this.children,
  });

  final String title;
  final String saveKey;
  final VoidCallback? onSave;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          ...children,
          const SizedBox(height: 16),
          FilledButton(
            key: Key(saveKey),
            onPressed: onSave,
            child: Text(AppLocalizations.of(context).visitSaveItem),
          ),
        ],
      ),
    ),
  );
}
