import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/sync/sync_cubit.dart';
import '../bloc/sales_day_cubit.dart';
import '../data/delivery_models.dart';
import '../sales_services.dart';
import 'sales_widgets.dart';

/// Deliveries tab (SR-06): today's orders to deliver. Start one when the
/// rep leaves with it, then check in and deliver.
class DeliveriesTab extends StatelessWidget {
  const DeliveriesTab({super.key, required this.services});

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
        final deliveries = state.deliveries;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.deliveriesDone(state.deliveredCount, deliveries.length),
              key: const Key('deliveries.progress'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (deliveries.isEmpty)
              Text(l10n.deliveriesNone, key: const Key('deliveries.empty'))
            else
              for (final d in deliveries)
                DeliveryCard(delivery: d, services: services),
          ],
        );
      },
    ),
  );
}

class DeliveryCard extends StatelessWidget {
  const DeliveryCard({
    super.key,
    required this.delivery,
    required this.services,
    this.actions = true,
  });

  final Delivery delivery;
  final SalesServices services;

  /// Shows Start / Check in and deliver; Today shows the card only.
  final bool actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final state = context.watch<SalesDayCubit>().state;
    final d = delivery;
    final pharmacy = state.pharmacies[d.pharmacyId];
    final details = [
      if (pharmacy != null) pharmacy.area.of(locale),
      l10n.deliveryProducts(d.lines.length),
      egp(context, d.total),
      d.pay == PayMethod.cash ? l10n.payCash : l10n.payCredit,
    ].where((s) => s.isNotEmpty).join(' · ');
    return Card(
      key: Key('deliveries.item.${d.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '#${d.id} · ${pharmacy?.name.of(locale) ?? d.pharmacyId}',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (d.pending)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: Tooltip(
                      message: l10n.deliveryNotSent,
                      child: Icon(
                        Icons.cloud_upload_outlined,
                        key: Key('deliveries.item.${d.id}.pending'),
                        size: 20,
                      ),
                    ),
                  ),
                DeliveryStatusChip(
                  key: Key('deliveries.item.${d.id}.status'),
                  status: d.status,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(details),
            if (actions) ...[
              const SizedBox(height: 12),
              switch (d.status) {
                DeliveryStatus.preparing => OutlinedButton.icon(
                  key: Key('deliveries.start.${d.id}'),
                  onPressed: () => _start(context),
                  icon: const Icon(Icons.local_shipping_outlined),
                  label: Text(l10n.deliveryStart),
                ),
                DeliveryStatus.onTheWay => FilledButton.icon(
                  key: Key('deliveries.deliver.${d.id}'),
                  onPressed: () => openDelivery(context, services, d),
                  icon: const Icon(Icons.place_outlined),
                  label: Text(l10n.deliveryCheckInDeliver),
                ),
                DeliveryStatus.delivered => Text(
                  d.deliveredAt == null
                      ? l10n.deliveryDelivered
                      : l10n.deliveryDeliveredAt(hhmm(d.deliveredAt!)),
                  key: Key('deliveries.done.${d.id}'),
                  style: theme.textTheme.bodySmall,
                ),
              },
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _start(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    await context.read<SalesDayCubit>().start(delivery);
    messenger.showSnackBar(SnackBar(content: Text(l10n.deliveryStarted)));
  }
}
