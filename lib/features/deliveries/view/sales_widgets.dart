import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/config/branding_cubit.dart';
import '../../../core/i18n/generated/app_localizations.dart';
import '../bloc/delivery_cubit.dart';
import '../bloc/pharmacy_visit_cubit.dart';
import '../bloc/sales_day_cubit.dart';
import '../data/delivery_models.dart';
import '../sales_services.dart';
import 'delivery_screen.dart';
import 'pharmacy_screen.dart';
import 'pharmacy_visit_screen.dart';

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
  final radius = context.read<BrandingCubit>().state.config.deliveryRadiusM;
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => PharmacyVisitCubit(
          repo: services.repository,
          location: services.location,
          pharmacy: pharmacy,
          radiusM: radius,
          visit: existing != null && !existing.done ? existing : null,
        ),
        child: const PharmacyVisitScreen(),
      ),
    ),
  );
}
