import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/sync/sync_cubit.dart';
import '../bloc/sales_day_cubit.dart';
import '../sales_services.dart';
import 'sales_widgets.dart';

/// Pharmacies tab (SR-01): the rep's customer pharmacies, searchable.
class PharmaciesTab extends StatefulWidget {
  const PharmaciesTab({super.key, required this.services});

  final SalesServices services;

  @override
  State<PharmaciesTab> createState() => _PharmaciesTabState();
}

class _PharmaciesTabState extends State<PharmaciesTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => SalesDayCubit(
      repo: widget.services.repository,
      sync: context.read<SyncCubit>(),
    ),
    child: BlocBuilder<SalesDayCubit, SalesDayState>(
      builder: (context, state) {
        if (!state.loaded) return const SizedBox.shrink();
        final l10n = AppLocalizations.of(context);
        final locale = Localizations.localeOf(context);
        final q = _query.trim().toLowerCase();
        final list =
            state.pharmacies.values
                .where(
                  (p) =>
                      q.isEmpty ||
                      p.name.values.values.any(
                        (n) => n.toLowerCase().contains(q),
                      ) ||
                      p.area.values.values.any(
                        (n) => n.toLowerCase().contains(q),
                      ),
                )
                .toList()
              ..sort((a, b) => a.name.of(locale).compareTo(b.name.of(locale)));
        final date = DateFormat.MMMd(locale.toLanguageTag());
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              key: const Key('pharmacies.search'),
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.pharmaciesSearch,
                border: const OutlineInputBorder(),
                filled: true,
              ),
            ),
            const SizedBox(height: 12),
            if (state.pharmacies.isEmpty)
              Text(l10n.pharmaciesEmpty, key: const Key('pharmacies.empty'))
            else if (list.isEmpty)
              Text(l10n.pharmaciesNoMatch, key: const Key('pharmacies.noMatch'))
            else
              Card(
                child: Column(
                  children: [
                    for (final p in list)
                      ListTile(
                        key: Key('pharmacies.item.${p.id}'),
                        leading: const Icon(Icons.storefront_outlined),
                        title: Text(p.name.of(locale)),
                        subtitle: Text(
                          [
                            p.area.of(locale),
                            if (p.stockUpdated case final u?)
                              l10n.pharmacyStockUpdated(date.format(u)),
                          ].where((s) => s.isNotEmpty).join(' · '),
                        ),
                        trailing: state.visitFor(p.id)?.done ?? false
                            ? const Icon(Icons.check_circle_outline)
                            : const Icon(Icons.chevron_right),
                        onTap: () =>
                            openPharmacy(context, widget.services, p.id),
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
