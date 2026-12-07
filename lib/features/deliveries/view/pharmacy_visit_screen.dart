import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../shared/widgets/check_in_panel.dart';
import '../../../shared/widgets/qty_stepper.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../visits/data/visit_models.dart' show Product;
import '../bloc/pharmacy_visit_cubit.dart';
import '../data/delivery_models.dart';

/// Sales rep pharmacy visit (SR-03): check-in, then three checks, the packs
/// on the shelf and a shelf photo (AXILR-131), and a note.
class PharmacyVisitScreen extends StatelessWidget {
  const PharmacyVisitScreen({super.key, this.products = const {}});

  /// Products to count on the shelf.
  final Map<String, Product> products;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    return BlocBuilder<PharmacyVisitCubit, PharmacyVisitState>(
      builder: (context, state) {
        final cubit = context.read<PharmacyVisitCubit>();
        return Scaffold(
          appBar: AppBar(title: Text(l10n.pharmacyVisitTitle)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                state.pharmacy.name.of(locale),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              if (state.visit case final visit?) ...[
                CheckedInCard(
                  keyPrefix: 'pharmacyVisit',
                  place: CheckInPlace.pharmacy,
                  checkIn: visit.checkIn,
                ),
                const SizedBox(height: 8),
                for (final c in VisitCheck.values)
                  SwitchListTile(
                    key: Key('pharmacyVisit.check.${c.name}'),
                    value: state.checks.contains(c),
                    onChanged: (_) => cubit.toggle(c),
                    title: Text(switch (c) {
                      VisitCheck.displayed => l10n.visitCheckDisplayed,
                      VisitCheck.stockChecked => l10n.visitCheckStock,
                      VisitCheck.offerExplained => l10n.visitCheckOffer,
                    }),
                  ),
                const SizedBox(height: 8),
                _Shelf(state: state, products: products),
                const SizedBox(height: 16),
                _ShelfPhoto(state: state),
                const SizedBox(height: 16),
                _Note(initial: state.note, onChanged: cubit.setNote),
              ] else
                CheckInPanel(
                  keyPrefix: 'pharmacyVisit',
                  place: CheckInPlace.pharmacy,
                  radiusM: state.radiusM,
                  locating: state.locating,
                  far: state.far,
                  problem: state.problem,
                  hasPin: state.pharmacy.lat != null,
                  onCheckIn: cubit.checkIn,
                  onConfirmFar: cubit.confirmFar,
                  onCancelFar: cubit.cancelFar,
                  onOpenSettings: cubit.openLocationSettings,
                ),
            ],
          ),
          bottomNavigationBar: state.checkedIn
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton.icon(
                      key: const Key('pharmacyVisit.save'),
                      onPressed: () => _save(context),
                      icon: const Icon(Icons.check),
                      label: Text(l10n.pharmacyVisitSave),
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  static Future<void> _save(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (await context.read<PharmacyVisitCubit>().save()) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.pharmacyVisitSaved)));
    }
  }
}

class _Note extends StatefulWidget {
  const _Note({required this.initial, required this.onChanged});

  final String initial;
  final ValueChanged<String> onChanged;

  @override
  State<_Note> createState() => _NoteState();
}

class _NoteState extends State<_Note> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    key: const Key('pharmacyVisit.note'),
    controller: _controller,
    onChanged: widget.onChanged,
    minLines: 3,
    maxLines: 6,
    decoration: InputDecoration(
      labelText: AppLocalizations.of(context).pharmacyVisitNote,
      border: const OutlineInputBorder(),
      filled: true,
    ),
  );
}

/// Packs on the shelf per product (AXILR-131): the pharmacy's stocked
/// products first, then the rest. "–" means not counted.
class _Shelf extends StatelessWidget {
  const _Shelf({required this.state, required this.products});

  final PharmacyVisitState state;
  final Map<String, Product> products;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final cubit = context.read<PharmacyVisitCubit>();
    final last = {for (final s in state.pharmacy.stock) s.productId: s};
    final ids = [
      for (final s in state.pharmacy.stock)
        if (products.containsKey(s.productId)) s.productId,
      ...(products.keys.where((id) => !last.containsKey(id)).toList()..sort(
        (a, b) =>
            products[a]!.name(locale).compareTo(products[b]!.name(locale)),
      )),
    ];
    final date = DateFormat.MMMd(locale.toLanguageTag());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.visitShelfTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.visitShelfHelp, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        if (ids.isEmpty)
          Text(l10n.visitNoProducts)
        else
          Card(
            child: Column(
              children: [
                for (final id in ids)
                  ListTile(
                    key: Key('pharmacyVisit.shelf.$id'),
                    contentPadding: const EdgeInsetsDirectional.only(
                      start: 16,
                      end: 4,
                    ),
                    title: Text(products[id]!.name(locale)),
                    subtitle: Text(
                      [
                        switch (state.counts[id]) {
                          null => l10n.visitNotCounted,
                          0 => l10n.visitNotOnShelf,
                          _ => l10n.visitOnShelf,
                        },
                        if (last[id] case final s?)
                          l10n.visitLastCount(s.qty, date.format(s.updated)),
                      ].join(' · '),
                      style: state.counts[id] == 0
                          ? TextStyle(color: theme.colorScheme.error)
                          : null,
                    ),
                    trailing: QtyStepper(
                      keyPrefix: 'pharmacyVisit',
                      id: id,
                      qty: state.counts[id],
                      onStep: (by) => cubit.step(id, by),
                      onSet: (q) => cubit.setCount(id, q),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ShelfPhoto extends StatelessWidget {
  const _ShelfPhoto({required this.state});

  final PharmacyVisitState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final photo = state.shelfPhoto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.visitShelfPhoto, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        if (photo != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              Uint8List.fromList(photo.bytes),
              key: const Key('pharmacyVisit.photoPreview'),
              height: 160,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => ListTile(
                leading: const Icon(Icons.check_circle_outline),
                title: Text(l10n.returnPhotoAdded),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(
          key: const Key('pharmacyVisit.photo'),
          onPressed: context.read<PharmacyVisitCubit>().takeShelfPhoto,
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(
            photo == null ? l10n.deliveryTakePhoto : l10n.deliveryRetake,
          ),
        ),
        if (state.cameraDenied) ...[
          const SizedBox(height: 8),
          InfoBanner(
            text: l10n.deliveryCameraDenied,
            textKey: const Key('pharmacyVisit.cameraDenied'),
            tone: BannerTone.error,
          ),
        ],
      ],
    );
  }
}
