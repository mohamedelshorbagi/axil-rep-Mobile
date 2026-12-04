import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/sync/sync_cubit.dart';
import '../bloc/sales_day_cubit.dart';
import '../data/delivery_models.dart';
import '../sales_services.dart';
import 'deliveries_tab.dart';
import 'sales_widgets.dart';

/// Today tab of the sales rep: today's deliveries and the pharmacies worth
/// a visit. The sales target summary comes with AXILR-115.
class SalesTodayTab extends StatelessWidget {
  const SalesTodayTab({super.key, required this.services});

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
        final theme = Theme.of(context);
        final deliveries = state.deliveries;
        final suggestions = state.suggestions;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              DateFormat.MMMMEEEEd(locale.toLanguageTag()).format(state.day),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(l10n.salesDeliveriesToday, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              l10n.deliveriesDone(state.deliveredCount, deliveries.length),
              key: const Key('salesToday.progress'),
            ),
            const SizedBox(height: 8),
            if (deliveries.isEmpty)
              Text(l10n.deliveriesNone)
            else
              for (final d in deliveries)
                InkWell(
                  key: Key('salesToday.delivery.${d.id}'),
                  // On the way: straight to check-in and proof.
                  onTap: () => d.status == DeliveryStatus.onTheWay
                      ? openDelivery(context, services, d)
                      : openPharmacy(context, services, d.pharmacyId),
                  child: DeliveryCard(
                    delivery: d,
                    services: services,
                    actions: false,
                  ),
                ),
            const SizedBox(height: 16),
            Text(l10n.salesSuggested, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            if (suggestions.isEmpty)
              Text(
                l10n.salesNoSuggestions,
                key: const Key('salesToday.noSuggestions'),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (final s in suggestions)
                      ListTile(
                        key: Key('salesToday.suggest.${s.pharmacy.id}'),
                        leading: const Icon(Icons.storefront_outlined),
                        title: Text(s.pharmacy.name.of(locale)),
                        subtitle: Text(switch (s) {
                          StaleStock() => l10n.suggestStaleStock(s.days),
                          LongSinceVisit() => l10n.suggestNoVisit(s.days),
                        }),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            openPharmacy(context, services, s.pharmacy.id),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}
