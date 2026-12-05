import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../shared/widgets/qty_stepper.dart';
import '../bloc/order_cubit.dart';
import '../data/delivery_models.dart';
import 'sales_widgets.dart';

/// Order on behalf of a pharmacy (SR-04, G4): quantities, payment method,
/// an estimated total, then Send. It goes to tele sales like any pharmacy
/// order; the BE prices it.
class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key, required this.pharmacyName});

  final String pharmacyName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final cubit = context.read<OrderCubit>();
    final products = cubit.products.values.toList()
      ..sort((a, b) => a.name(locale).compareTo(b.name(locale)));
    return BlocBuilder<OrderCubit, OrderState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.orderOnBehalf),
            subtitle: Text(pharmacyName),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (products.isEmpty)
              Text(l10n.orderNoProducts, key: const Key('order.noProducts'))
            else
              Card(
                child: Column(
                  children: [
                    for (final p in products)
                      ListTile(
                        key: Key('order.product.${p.id}'),
                        title: Text(p.name(locale)),
                        subtitle: Text(
                          [
                            egp(context, p.price!),
                            if (p.discountPct > 0)
                              l10n.orderDiscount(_pct(p.discountPct)),
                          ].join(' · '),
                        ),
                        trailing: QtyStepper(
                          keyPrefix: 'order',
                          id: p.id,
                          qty: state.cart[p.id] ?? 0,
                          enabled: !state.sent,
                          onStep: (by) => cubit.add(p.id, by),
                          onSet: (q) => cubit.setQty(p.id, q),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            SegmentedButton<PayMethod>(
              key: const Key('order.pay'),
              segments: [
                ButtonSegment(
                  value: PayMethod.cash,
                  label: Text(l10n.payCash),
                  icon: const Icon(Icons.payments_outlined),
                ),
                ButtonSegment(
                  value: PayMethod.credit,
                  label: Text(l10n.payCredit),
                  icon: const Icon(Icons.schedule),
                ),
              ],
              selected: {state.pay},
              onSelectionChanged: state.sent
                  ? null
                  : (s) => cubit.setPay(s.first),
            ),
            const SizedBox(height: 8),
            Text(l10n.orderToTeleSales, style: theme.textTheme.bodySmall),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.orderEstimate,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      egp(context, cubit.estimate),
                      key: const Key('order.estimate'),
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
                Text(l10n.orderEstimateNote, style: theme.textTheme.bodySmall),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('order.send'),
                  onPressed: state.canSend ? () => _send(context) : null,
                  icon: const Icon(Icons.send),
                  label: Text(l10n.orderSend),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _pct(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  static Future<void> _send(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (await context.read<OrderCubit>().send()) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.orderSent)));
    }
  }
}
