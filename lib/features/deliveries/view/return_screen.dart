import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../visits/data/visit_models.dart' show Product;
import '../bloc/return_cubit.dart';

/// `2026-09` as "Sep 2026" in the rep's language.
String monthLabel(BuildContext context, String yyyyMm) {
  final parts = yyyyMm.split('-');
  final d = DateTime(int.parse(parts[0]), int.parse(parts[1]));
  return DateFormat.yMMM(Localizations.localeOf(context).toLanguageTag())
      .format(d);
}

/// Expired-stock return for a pharmacy (SR-05, G10): product, quantity,
/// expiry month, batch number and an optional photo of the packs. It goes
/// to the manager for approval.
class ReturnScreen extends StatefulWidget {
  const ReturnScreen({
    super.key,
    required this.pharmacyName,
    required this.products,
  });

  final String pharmacyName;
  final Map<String, Product> products;

  @override
  State<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends State<ReturnScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final cubit = context.read<ReturnCubit>();
    final products = widget.products.values.toList()
      ..sort((a, b) => a.name(locale).compareTo(b.name(locale)));
    return BlocBuilder<ReturnCubit, ReturnState>(
      builder: (context, state) {
        final problems = state.showProblems
            ? state.problems
            : const <ReturnProblem>{};
        final photo = state.photo;
        return Scaffold(
          appBar: AppBar(
            title: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.returnTitle),
              subtitle: Text(widget.pharmacyName),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<String>(
                key: const Key('return.product'),
                initialValue: state.productId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.returnProduct,
                  border: const OutlineInputBorder(),
                  errorText: problems.contains(ReturnProblem.product)
                      ? l10n.returnNeedProduct
                      : null,
                ),
                items: [
                  for (final p in products)
                    DropdownMenuItem(
                      key: Key('return.product.${p.id}'),
                      value: p.id,
                      child: Text(p.name(locale)),
                    ),
                ],
                onChanged: cubit.setProduct,
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('return.qty'),
                keyboardType: TextInputType.number,
                onChanged: cubit.setQty,
                decoration: InputDecoration(
                  labelText: l10n.returnQty,
                  border: const OutlineInputBorder(),
                  errorText: problems.contains(ReturnProblem.qty)
                      ? l10n.returnNeedQty
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: const Key('return.expiry'),
                initialValue: state.expiry,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.returnExpiry,
                  border: const OutlineInputBorder(),
                  errorText: problems.contains(ReturnProblem.expiry)
                      ? l10n.returnNeedExpiry
                      : null,
                ),
                items: [
                  for (final m in cubit.expiryOptions)
                    DropdownMenuItem(
                      key: Key('return.expiry.$m'),
                      value: m,
                      child: Text(monthLabel(context, m)),
                    ),
                ],
                onChanged: cubit.setExpiry,
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('return.batch'),
                onChanged: cubit.setBatch,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l10n.returnBatch,
                  hintText: 'GM-2510',
                  border: const OutlineInputBorder(),
                  errorText: problems.contains(ReturnProblem.batch)
                      ? l10n.returnNeedBatch
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.returnPhoto, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              if (photo != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    Uint8List.fromList(photo.bytes),
                    key: const Key('return.photoPreview'),
                    height: 160,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => ListTile(
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(l10n.returnPhotoAdded),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton.icon(
                key: const Key('return.photo'),
                onPressed: cubit.takePhoto,
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(
                  photo == null ? l10n.deliveryTakePhoto : l10n.deliveryRetake,
                ),
              ),
              if (state.cameraDenied) ...[
                const SizedBox(height: 8),
                InfoBanner(
                  text: l10n.deliveryCameraDenied,
                  textKey: const Key('return.cameraDenied'),
                  tone: BannerTone.error,
                ),
              ],
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                key: const Key('return.send'),
                onPressed: state.sending || state.sent
                    ? null
                    : () => _send(context),
                icon: const Icon(Icons.send),
                label: Text(l10n.returnSend),
              ),
            ),
          ),
        );
      },
    );
  }

  static Future<void> _send(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (await context.read<ReturnCubit>().send()) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.returnSent)));
    }
  }
}
