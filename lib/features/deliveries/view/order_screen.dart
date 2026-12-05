import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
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
                        trailing: _Stepper(
                          id: p.id,
                          qty: state.cart[p.id] ?? 0,
                          enabled: !state.sent,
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

class _Stepper extends StatelessWidget {
  const _Stepper({required this.id, required this.qty, required this.enabled});

  final String id;
  final int qty;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<OrderCubit>();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: Key('order.less.$id'),
          tooltip: l10n.orderLess,
          onPressed: enabled && qty > 0 ? () => cubit.add(id, -1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        // Tap the number to type a large quantity.
        InkWell(
          onTap: enabled ? () => _typeQty(context, cubit) : null,
          child: SizedBox(
            width: 44,
            height: 40,
            child: Center(
              child: Text(
                '$qty',
                key: Key('order.qty.$id'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ),
        IconButton(
          key: Key('order.more.$id'),
          tooltip: l10n.orderMore,
          onPressed: enabled ? () => cubit.add(id, 1) : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }

  Future<void> _typeQty(BuildContext context, OrderCubit cubit) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: qty == 0 ? '' : '$qty');
    final value = await showDialog<int>(
      context: context,
      builder: (context) {
        void done() =>
            Navigator.of(context)
                .pop(int.tryParse(controller.text.trim()) ?? 0);
        return AlertDialog(
          title: Text(l10n.returnQty),
          content: TextField(
            key: const Key('order.qtyField'),
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            onSubmitted: (_) => done(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('order.qtyOk'),
              onPressed: done,
              child: Text(l10n.orderSetQty),
            ),
          ],
        );
      },
    );
    // Not disposed here: the dialog may still be animating out with it.
    if (value != null) cubit.setQty(id, value);
  }
}
