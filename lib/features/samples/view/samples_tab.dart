import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';
import '../../../shared/widgets/field_card.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/initials_avatar.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../visits/visit_services.dart';
import '../bloc/samples_cubit.dart';
import '../data/sample_models.dart';

/// The medical rep's Samples tab (MR-16).
class SamplesTab extends StatelessWidget {
  const SamplesTab({super.key, required this.services});

  final VisitServices services;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SamplesCubit(visits: services.repository),
    child: const _SamplesView(),
  );
}

class _SamplesView extends StatelessWidget {
  const _SamplesView();

  Future<void> _request(BuildContext context, SamplesState state) async {
    final cubit = context.read<SamplesCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final sent = AppLocalizations.of(context).samplesRequestSent;
    final result = await showModalBottomSheet<(String, int, String)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _RequestSheet(state: state),
    );
    if (result == null) return;
    if (await cubit.requestMore(result.$1, result.$2, result.$3)) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(sent)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final p = context.palette;
    return BlocBuilder<SamplesCubit, SamplesState>(
      builder: (context, state) {
        if (!state.loaded) {
          return const Center(child: CircularProgressIndicator());
        }
        final bag = state.bag;
        String product(String id) => state.products[id]?.name(locale) ?? id;
        final low = bag.lowLines;
        return ListView(
          key: const Key('samples.list'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(l10n.samplesTitle, style: theme.textTheme.headlineSmall),
            Text(l10n.samplesSubtitle, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            FieldCard(
              key: const Key('samples.total'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${bag.leftTotal}',
                        key: const Key('samples.left'),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.samplesUnitsLeftOf(bag.allocated),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      minHeight: 10,
                      value: bag.allocated == 0 ? 0 : bag.given / bag.allocated,
                      backgroundColor: p.neutralBg,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        l10n.samplesGiven(bag.given),
                        key: const Key('samples.given'),
                        style: theme.textTheme.bodySmall,
                      ),
                      const Spacer(),
                      Text(
                        l10n.samplesInBag(bag.leftTotal),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (low.isNotEmpty) ...[
              const SizedBox(height: 12),
              InfoBanner(
                text: l10n.samplesLow(
                  [for (final l in low) product(l.productId)].join(', '),
                ),
                textKey: const Key('samples.low'),
              ),
            ],
            for (final r in state.waiting) ...[
              const SizedBox(height: 12),
              InfoBanner(
                tone: BannerTone.ok,
                icon: Icons.send_outlined,
                text: l10n.samplesRequestWaiting(r.qty, product(r.productId)),
                textKey: Key('samples.request.${r.id}'),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('samples.requestMore'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: bag.lines.isEmpty
                  ? null
                  : () => _request(context, state),
              icon: const Icon(Icons.add),
              label: Text(l10n.samplesRequestMore),
            ),
            const SizedBox(height: 16),
            SectionHeader(l10n.samplesInYourBag),
            if (bag.lines.isEmpty)
              Text(
                l10n.visitSamplesNoBag,
                key: const Key('samples.empty'),
                style: theme.textTheme.bodySmall,
              ),
            for (final line in bag.lines) ...[
              _BagRow(line: line, name: product(line.productId)),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            SectionHeader(l10n.samplesRecent),
            if (state.handouts.isEmpty)
              Text(l10n.samplesNoHandouts, style: theme.textTheme.bodySmall),
            for (final h in state.handouts.take(10)) ...[
              FieldCard(
                key: Key('samples.handout.${h.id}'),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    InitialsAvatar(
                      state.accounts[h.accountId]?.name(locale) ?? '?',
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.accounts[h.accountId]?.name(locale) ??
                                h.accountId,
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            [
                              for (final e in h.items.entries)
                                '${e.value} × ${product(e.key)}',
                            ].join(', '),
                            style: theme.textTheme.bodySmall,
                          ),
                          Text(
                            DateFormat.MMMd(locale.toLanguageTag())
                                .add_jm()
                                .format(h.at.toLocal()),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    StatusChip(
                      text: h.onPhone
                          ? l10n.samplesOnPhone
                          : l10n.samplesSigned,
                      tone: h.onPhone ? ChipTone.amber : ChipTone.green,
                      icon: h.onPhone
                          ? Icons.cloud_upload_outlined
                          : Icons.draw_outlined,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}

class _BagRow extends StatelessWidget {
  const _BagRow({required this.line, required this.name});

  final BagLine line;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = context.palette;
    final item = line.item;
    final details = [
      if (item.batch != null) l10n.samplesBatch(item.batch!),
      if (item.expiry != null) l10n.samplesExpiry(item.expiry!),
    ].join(' · ');
    return FieldCard(
      key: Key('samples.bag.${line.productId}'),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleSmall),
                if (details.isNotEmpty)
                  Text(
                    details,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.bodySmall,
                  ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: line.left / line.allocated,
                    color: line.low ? p.amber : null,
                    backgroundColor: p.neutralBg,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${line.left}',
                key: Key('samples.bag.${line.productId}.left'),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: line.low ? p.amberInk : null,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                l10n.samplesOf(line.allocated),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Asks the manager for more of one product.
class _RequestSheet extends StatefulWidget {
  const _RequestSheet({required this.state});

  final SamplesState state;

  @override
  State<_RequestSheet> createState() => _RequestSheetState();
}

class _RequestSheetState extends State<_RequestSheet> {
  late String _product = widget.state.bag.lines.first.productId;
  final _qty = TextEditingController(text: '20');
  final _note = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _qty.dispose();
    _note.dispose();
    super.dispose();
  }

  void _send() {
    final qty = int.tryParse(_qty.text.trim()) ?? 0;
    if (qty <= 0 || qty > 9999) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop((_product, qty, _note.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final state = widget.state;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.samplesRequestMore, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final line in state.bag.lines)
                ChoiceChip(
                  key: Key('samples.requestProduct.${line.productId}'),
                  label: Text(
                    state.products[line.productId]?.name(locale) ??
                        line.productId,
                  ),
                  selected: _product == line.productId,
                  onSelected: (_) => setState(() => _product = line.productId),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('samples.requestQty'),
            controller: _qty,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.samplesRequestQty,
              errorText: _invalid ? l10n.samplesRequestQtyError : null,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('samples.requestNote'),
            controller: _note,
            decoration: InputDecoration(
              labelText: l10n.samplesRequestNote,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('samples.requestSend'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _send,
            icon: const Icon(Icons.send),
            label: Text(l10n.samplesRequestSend),
          ),
        ],
      ),
    );
  }
}
