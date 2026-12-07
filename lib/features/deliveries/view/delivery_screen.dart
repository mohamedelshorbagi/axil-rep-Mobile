import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../shared/widgets/check_in_panel.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../visits/data/visit_models.dart' show Product;
import '../bloc/delivery_cubit.dart';
import '../data/delivery_models.dart';
import 'sales_widgets.dart';

/// One delivery: check-in at the pharmacy (SR-09), then the proof of
/// delivery (SR-07) with a required photo.
class DeliveryScreen extends StatelessWidget {
  const DeliveryScreen({super.key, required this.products});

  final Map<String, Product> products;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<DeliveryCubit, DeliveryState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(l10n.deliveryTitle(state.delivery.id))),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _OrderCard(state: state, products: products),
            const SizedBox(height: 16),
            if (state.checkedIn) ...[
              CheckedInCard(
                keyPrefix: 'delivery',
                place: CheckInPlace.pharmacy,
                checkIn: state.delivery.checkIn!,
              ),
              const SizedBox(height: 16),
              _Proof(state: state),
            ] else
              _CheckIn(state: state),
          ],
        ),
        bottomNavigationBar: state.checkedIn
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton.icon(
                    key: const Key('delivery.confirm'),
                    onPressed: () => _confirm(context),
                    icon: const Icon(Icons.check),
                    label: Text(l10n.deliveryConfirm),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  static Future<void> _confirm(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (await context.read<DeliveryCubit>().confirm()) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.deliveryDone)));
    }
  }
}

class _CheckIn extends StatelessWidget {
  const _CheckIn({required this.state});

  final DeliveryState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DeliveryCubit>();
    return CheckInPanel(
      keyPrefix: 'delivery',
      place: CheckInPlace.pharmacy,
      radiusM: state.radiusM,
      locating: state.locating,
      far: state.far,
      problem: state.problem,
      hasPin: state.pharmacy?.lat != null,
      onCheckIn: cubit.checkIn,
      onConfirmFar: cubit.confirmFar,
      onCancelFar: cubit.cancelFar,
      onOpenSettings: cubit.openLocationSettings,
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.state, required this.products});

  final DeliveryState state;
  final Map<String, Product> products;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final d = state.delivery;
    final pharmacy = state.pharmacy;
    final address = pharmacy?.address.of(locale) ?? '';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              pharmacy?.name.of(locale) ?? d.pharmacyId,
              style: theme.textTheme.titleMedium,
            ),
            if (address.isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.place_outlined, size: 18),
                  const SizedBox(width: 6),
                  Expanded(child: Text(address)),
                ],
              ),
            const Divider(height: 24),
            Text(l10n.deliveryItems, style: theme.textTheme.titleSmall),
            for (final line in d.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        products[line.productId]?.name(locale) ??
                            line.productId,
                      ),
                    ),
                    Text('× ${line.qty}'),
                  ],
                ),
              ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    d.pay == PayMethod.cash ? l10n.payCash : l10n.payCredit,
                  ),
                ),
                Text(
                  egp(context, d.total),
                  key: const Key('delivery.total'),
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Proof extends StatelessWidget {
  const _Proof({required this.state});

  final DeliveryState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cubit = context.read<DeliveryCubit>();
    final photo = state.photo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.deliveryProof, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.deliveryPhotoHelp),
        const SizedBox(height: 12),
        if (photo != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              Uint8List.fromList(photo.bytes),
              key: const Key('delivery.photoPreview'),
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox(
                height: 200,
                child: Center(child: Icon(Icons.image_outlined, size: 48)),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(
          key: const Key('delivery.photo'),
          onPressed: cubit.takePhoto,
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(
            photo == null ? l10n.deliveryTakePhoto : l10n.deliveryRetake,
          ),
        ),
        if (state.photoDenied) ...[
          const SizedBox(height: 8),
          InfoBanner(
            text: l10n.deliveryCameraDenied,
            textKey: const Key('delivery.cameraDenied'),
            tone: BannerTone.error,
          ),
        ],
        if (state.photoMissing) ...[
          const SizedBox(height: 8),
          InfoBanner(
            text: l10n.deliveryPhotoMissing,
            textKey: const Key('delivery.photoMissing'),
            tone: BannerTone.error,
          ),
        ],
      ],
    );
  }
}
