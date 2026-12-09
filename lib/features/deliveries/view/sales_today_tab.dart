import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/sync/sync_cubit.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/field_card.dart';
import '../../../shared/widgets/greeting_header.dart';
import '../../../shared/widgets/hero_card.dart';
import '../../../shared/widgets/menu_row.dart';
import '../../work/view/targets_screen.dart';
import '../../work/work_services.dart';
import '../bloc/sales_day_cubit.dart';
import '../data/delivery_models.dart';
import '../sales_services.dart';
import 'deliveries_tab.dart';
import 'sales_widgets.dart';

/// Today tab of the sales rep: today's deliveries and the pharmacies worth
/// a visit, with the month's sales target (AXILR-115).
class SalesTodayTab extends StatelessWidget {
  const SalesTodayTab({
    super.key,
    required this.services,
    this.userName = '',
    this.work,
  });

  final SalesServices services;

  /// The month's sales target; null hides it.
  final WorkServices? work;

  /// The signed-in rep, for the greeting.
  final String userName;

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
        final deliveries = state.deliveries;
        final suggestions = state.suggestions;
        final total = deliveries.length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            GreetingHeader(
              name: userName,
              subtitle: DateFormat.MMMMEEEEd(locale.toLanguageTag())
                  .format(state.day),
            ),
            HeroCard(
              leading: ProgressRing(
                value: total == 0 ? 0 : state.deliveredCount / total,
                label: '${state.deliveredCount}/$total',
              ),
              title: l10n.deliveriesDone(state.deliveredCount, total),
              titleKey: const Key('salesToday.progress'),
              subtitle: l10n.salesDeliveriesToday,
            ),
            if (work case final work?)
              TargetSummaryCard(services: work, roleCode: 'sales_rep'),
            const SizedBox(height: 8),
            SectionHeader(l10n.salesDeliveriesToday),
            if (deliveries.isEmpty)
              EmptyState(
                icon: Icons.local_shipping_outlined,
                title: l10n.deliveriesNone,
              )
            else
              for (final d in deliveries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    key: Key('salesToday.delivery.${d.id}'),
                    borderRadius: BorderRadius.circular(24),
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
                ),
            const SizedBox(height: 8),
            SectionHeader(l10n.salesSuggested),
            if (suggestions.isEmpty)
              EmptyState(
                key: const Key('salesToday.noSuggestions'),
                icon: Icons.storefront_outlined,
                title: l10n.salesNoSuggestions,
              )
            else
              MenuList(
                children: [
                  for (final s in suggestions)
                    MenuRow(
                      key: Key('salesToday.suggest.${s.pharmacy.id}'),
                      icon: Icons.storefront_outlined,
                      mutedIcon: true,
                      title: s.pharmacy.name.of(locale),
                      subtitle: switch (s) {
                        StaleStock() => l10n.suggestStaleStock(s.days),
                        LongSinceVisit() => l10n.suggestNoVisit(s.days),
                      },
                      onTap: () =>
                          openPharmacy(context, services, s.pharmacy.id),
                    ),
                ],
              ),
          ],
        );
      },
    ),
  );
}
