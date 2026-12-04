import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../bloc/sales_day_cubit.dart';
import '../data/delivery_models.dart';
import '../sales_services.dart';
import 'sales_widgets.dart';

/// A pharmacy (SR-02): contact, stock, and the visit. Ordering on behalf
/// and returns come with AXILR-133.
class PharmacyScreen extends StatelessWidget {
  const PharmacyScreen({
    super.key,
    required this.services,
    required this.pharmacyId,
  });

  final SalesServices services;
  final String pharmacyId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    return BlocBuilder<SalesDayCubit, SalesDayState>(
      builder: (context, state) {
        final p = state.pharmacies[pharmacyId];
        if (p == null) return Scaffold(appBar: AppBar());
        final visit = state.visitFor(p.id);
        final date = DateFormat.MMMd(locale.toLanguageTag());
        final best = p.bestTime.of(locale);
        return Scaffold(
          appBar: AppBar(title: Text(p.name.of(locale))),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Column(
                  children: [
                    if (p.address.of(locale).isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.place_outlined),
                        title: Text(p.address.of(locale)),
                        subtitle: Text(p.area.of(locale)),
                      ),
                    if (p.contact != null)
                      ListTile(
                        leading: const Icon(Icons.person_outline),
                        title: Text(p.contact!),
                        subtitle: Text(l10n.pharmacyContact),
                      ),
                    if (p.phone != null)
                      ListTile(
                        leading: const Icon(Icons.phone_outlined),
                        // Phone numbers read left to right in Arabic too.
                        title: Text(
                          p.phone!,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.start,
                        ),
                        subtitle: Text(l10n.pharmacyPhone),
                      ),
                    if (best.isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.schedule),
                        title: Text(best),
                        subtitle: Text(l10n.pharmacyBestTime),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.pharmacyStock, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (p.stock.isEmpty)
                Text(l10n.pharmacyNoStock)
              else
                Card(
                  child: Column(
                    children: [
                      for (final s in p.stock)
                        ListTile(
                          key: Key('pharmacy.stock.${s.productId}'),
                          title: Text(
                            state.products[s.productId]?.name(locale) ??
                                s.productId,
                          ),
                          subtitle: Text(
                            l10n.pharmacyStockUpdated(date.format(s.updated)),
                          ),
                          trailing: Text(
                            '${s.qty}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: s.qty < StockLine.low
                                  ? theme.colorScheme.error
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: visit != null && visit.done
                  ? Text(
                      l10n.pharmacyVisited(hhmm(visit.finishedAt!)),
                      key: const Key('pharmacy.visited'),
                      textAlign: TextAlign.center,
                    )
                  : FilledButton.icon(
                      key: const Key('pharmacy.visit'),
                      onPressed: () => openPharmacyVisit(context, services, p),
                      icon: const Icon(Icons.place_outlined),
                      label: Text(
                        visit == null ? l10n.checkInTitle : l10n.visitContinue,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
