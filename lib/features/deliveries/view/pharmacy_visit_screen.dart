import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../shared/widgets/check_in_panel.dart';
import '../bloc/pharmacy_visit_cubit.dart';
import '../data/delivery_models.dart';

/// Sales rep pharmacy visit (SR-03): check-in, then three checks and a
/// note.
class PharmacyVisitScreen extends StatelessWidget {
  const PharmacyVisitScreen({super.key});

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
