import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/config/branding_cubit.dart';
import '../../../core/i18n/generated/app_localizations.dart';
import '../bloc/delivery_cubit.dart';
import '../bloc/order_cubit.dart';
import '../bloc/pharmacy_visit_cubit.dart';
import '../bloc/return_cubit.dart';
import '../bloc/sales_day_cubit.dart';
import '../data/delivery_models.dart';
import '../data/order_models.dart';
import '../sales_services.dart';
import 'delivery_screen.dart';
import 'order_screen.dart';
import 'pharmacy_screen.dart';
import 'pharmacy_visit_screen.dart';
import 'return_screen.dart';

/// `EGP 1,234.50` in the rep's language; the amount comes from the BE.
String egp(BuildContext context, num amount) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final digits = amount == amount.roundToDouble() ? 0 : 2;
  final text = NumberFormat.decimalPatternDigits(
    locale: locale,
    decimalDigits: digits,
  ).format(amount);
  return AppLocalizations.of(context).egp(text);
}

String hhmm(DateTime t) {
  final l = t.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:'
      '${l.minute.toString().padLeft(2, '0')}';
}

String deliveryStatusLabel(AppLocalizations l10n, DeliveryStatus s) =>
    switch (s) {
      DeliveryStatus.preparing => l10n.deliveryPreparing,
      DeliveryStatus.onTheWay => l10n.deliveryOnTheWay,
      DeliveryStatus.delivered => l10n.deliveryDelivered,
    };

class DeliveryStatusChip extends StatelessWidget {
  const DeliveryStatusChip({super.key, required this.status});

  final DeliveryStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (status) {
      DeliveryStatus.preparing => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
      DeliveryStatus.onTheWay => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      DeliveryStatus.delivered => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
    };
    return Chip(
      label: Text(deliveryStatusLabel(AppLocalizations.of(context), status)),
      labelStyle: TextStyle(color: fg),
      backgroundColor: bg,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}

/// Opens one delivery: check-in, then the proof photo.
Future<void> openDelivery(
  BuildContext context,
  SalesServices services,
  Delivery delivery,
) {
  final state = context.read<SalesDayCubit>().state;
  final radius = context.read<BrandingCubit>().state.config.deliveryRadiusM;
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => DeliveryCubit(
          repo: services.repository,
          location: services.location,
          camera: services.camera,
          delivery: delivery,
          pharmacy: state.pharmacies[delivery.pharmacyId],
          radiusM: radius,
        ),
        child: DeliveryScreen(products: state.products),
      ),
    ),
  );
}

/// Opens a pharmacy's page (contact, stock, visit).
Future<void> openPharmacy(
  BuildContext context,
  SalesServices services,
  String pharmacyId,
) {
  final cubit = context.read<SalesDayCubit>();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: PharmacyScreen(services: services, pharmacyId: pharmacyId),
      ),
    ),
  );
}

/// Opens the visit to [pharmacy]: the one in progress today, or a new one.
Future<void> openPharmacyVisit(
  BuildContext context,
  SalesServices services,
  Pharmacy pharmacy,
) {
  final existing = context.read<SalesDayCubit>().state.visitFor(pharmacy.id);
  final products = context.read<SalesDayCubit>().state.products;
  final radius = context.read<BrandingCubit>().state.config.deliveryRadiusM;
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => PharmacyVisitCubit(
          repo: services.repository,
          location: services.location,
          camera: services.camera,
          pharmacy: pharmacy,
          radiusM: radius,
          visit: existing != null && !existing.done ? existing : null,
        ),
        child: PharmacyVisitScreen(products: products),
      ),
    ),
  );
}

/// Opens the order on behalf of [pharmacy] (SR-04).
Future<void> openOrder(
  BuildContext context,
  SalesServices services,
  Pharmacy pharmacy,
) {
  final products = context.read<SalesDayCubit>().state.products;
  final locale = Localizations.localeOf(context);
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => OrderCubit(
          repo: services.repository,
          pharmacyId: pharmacy.id,
          products: {
            for (final p in products.values)
              if (p.price != null) p.id: p,
          },
        ),
        child: OrderScreen(pharmacyName: pharmacy.name.of(locale)),
      ),
    ),
  );
}

/// Opens a new expired-stock return for [pharmacy] (SR-05).
Future<void> openReturn(
  BuildContext context,
  SalesServices services,
  Pharmacy pharmacy,
) {
  final products = context.read<SalesDayCubit>().state.products;
  final locale = Localizations.localeOf(context);
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => ReturnCubit(
          repo: services.repository,
          camera: services.camera,
          pharmacyId: pharmacy.id,
        ),
        child: ReturnScreen(
          pharmacyName: pharmacy.name.of(locale),
          products: products,
        ),
      ),
    ),
  );
}

String orderStatusLabel(AppLocalizations l10n, OrderStatus s) => switch (s) {
  OrderStatus.preorder => l10n.orderStatusPreorder,
  OrderStatus.requested => l10n.orderStatusRequested,
  OrderStatus.awaiting => l10n.orderStatusAwaiting,
  OrderStatus.accepted => l10n.orderStatusAccepted,
  OrderStatus.preparing => l10n.orderStatusPreparing,
  OrderStatus.onTheWay => l10n.orderStatusOnTheWay,
  OrderStatus.delivered => l10n.orderStatusDelivered,
  OrderStatus.cancelled => l10n.orderStatusCancelled,
  OrderStatus.rejected => l10n.orderStatusRejected,
};

String returnStatusLabel(AppLocalizations l10n, ReturnStatus s) => switch (s) {
  ReturnStatus.pending => l10n.returnStatusPending,
  ReturnStatus.approved => l10n.returnStatusApproved,
  ReturnStatus.rejected => l10n.returnStatusRejected,
};

/// A small coloured status label.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.text, this.tone = 0});

  final String text;

  /// 0 neutral, 1 good, -1 bad.
  final int tone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (tone) {
      > 0 => (scheme.secondaryContainer, scheme.onSecondaryContainer),
      < 0 => (scheme.errorContainer, scheme.onErrorContainer),
      _ => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
    };
    return Chip(
      label: Text(text),
      labelStyle: TextStyle(color: fg),
      backgroundColor: bg,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}

/// One order on behalf: number (or waiting to send), packs, status.
class OrderTile extends StatelessWidget {
  const OrderTile({super.key, required this.order});

  final FieldOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final packs = order.lines.fold(0, (a, l) => a + l.qty);
    final number = order.number;
    return ListTile(
      key: Key('order.item.${order.id}'),
      leading: const Icon(Icons.shopping_bag_outlined),
      title: Text(
        number != null ? l10n.orderNumber(number) : l10n.orderNotSent,
      ),
      subtitle: Text(
        [
          l10n.orderPacks(packs),
          order.pay == PayMethod.cash ? l10n.payCash : l10n.payCredit,
          if (order.total != null) egp(context, order.total!),
        ].join(' · '),
      ),
      trailing: order.pending
          ? Icon(
              Icons.cloud_upload_outlined,
              key: Key('order.item.${order.id}.pending'),
            )
          : StatusPill(
              key: Key('order.item.${order.id}.status'),
              text: orderStatusLabel(l10n, order.status),
              tone: switch (order.status) {
                OrderStatus.cancelled || OrderStatus.rejected => -1,
                OrderStatus.delivered => 1,
                _ => 0,
              },
            ),
    );
  }
}

/// One return: product × packs, pharmacy or details, status and reason.
class ReturnTile extends StatelessWidget {
  const ReturnTile({
    super.key,
    required this.item,
    required this.productName,
    this.pharmacyName,
  });

  final ReturnRequest item;
  final String productName;

  /// Shown in the Returns tab, where returns of all pharmacies are mixed.
  final String? pharmacyName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final reason = item.reason.of(locale);
    final title = l10n.returnLine(productName, item.qty);
    return ListTile(
      key: Key('return.item.${item.id}'),
      leading: const Icon(Icons.assignment_return_outlined),
      title: Text(item.number == null ? title : '${item.number} · $title'),
      subtitle: Text(
        [
          ?pharmacyName,
          l10n.returnDetails(monthLabel(context, item.expiry), item.batch),
          if (item.status == ReturnStatus.approved) l10n.returnReplacement,
          if (item.status == ReturnStatus.rejected && reason.isNotEmpty) reason,
        ].join('\n'),
      ),
      isThreeLine: pharmacyName != null || item.status != ReturnStatus.pending,
      trailing: item.pending
          ? Icon(
              Icons.cloud_upload_outlined,
              key: Key('return.item.${item.id}.pending'),
            )
          : StatusPill(
              key: Key('return.item.${item.id}.status'),
              text: returnStatusLabel(l10n, item.status),
              tone: switch (item.status) {
                ReturnStatus.approved => 1,
                ReturnStatus.rejected => -1,
                ReturnStatus.pending => 0,
              },
            ),
    );
  }
}
