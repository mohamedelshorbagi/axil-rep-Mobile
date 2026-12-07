import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/menu_row.dart';
import '../bloc/sales_day_cubit.dart';
import '../data/delivery_models.dart';
import '../sales_services.dart';
import 'sales_widgets.dart';

/// Returns tab (SR-08): the expired-stock returns the rep raised, with
/// their approval status, and New return.
class ReturnsTab extends StatelessWidget {
  const ReturnsTab({super.key, required this.services});

  final SalesServices services;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => SalesDayCubit(
      repo: services.repository,
      sync: context.read<SyncCubit>(),
    ),
    child: BlocBuilder<SalesDayCubit, SalesDayState>(
      builder: (context, state) {
        if (!state.loaded) return const SizedBox.shrink();
        final l10n = AppLocalizations.of(context);
        final locale = Localizations.localeOf(context);
        final returns = state.returns;
        return Column(
          children: [
            Expanded(
              child: returns.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        EmptyState(
                          key: const Key('returns.empty'),
                          icon: Icons.assignment_return_outlined,
                          title: l10n.returnsEmpty,
                        ),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        MenuList(
                          children: [
                            for (final r in returns)
                              ReturnTile(
                                item: r,
                                productName:
                                    state.products[r.productId]?.name(locale) ??
                                    r.productId,
                                pharmacyName: state
                                    .pharmacies[r.pharmacyId]
                                    ?.name
                                    .of(locale),
                              ),
                          ],
                        ),
                      ],
                    ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('returns.new'),
                    onPressed: state.pharmacies.isEmpty
                        ? null
                        : () => _newReturn(context, state),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.returnNew),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  Future<void> _newReturn(BuildContext context, SalesDayState state) async {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final list = state.pharmacies.values.toList()
      ..sort((a, b) => a.name.of(locale).compareTo(b.name.of(locale)));
    final picked = await showModalBottomSheet<Pharmacy>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                l10n.returnPickPharmacy,
                style: Theme.of(sheet).textTheme.titleMedium,
              ),
            ),
            for (final p in list)
              ListTile(
                key: Key('returns.pick.${p.id}'),
                leading: const Icon(Icons.local_pharmacy_outlined),
                title: Text(p.name.of(locale)),
                subtitle: Text(p.area.of(locale)),
                onTap: () => Navigator.of(sheet).pop(p),
              ),
          ],
        ),
      ),
    );
    if (picked != null && context.mounted) {
      await openReturn(context, services, picked);
    }
  }
}
