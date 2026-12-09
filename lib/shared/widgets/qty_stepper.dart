import 'package:material_ui/material_ui.dart';

import '../../core/i18n/generated/app_localizations.dart';

/// − / number / + for a pack count. Tapping the number lets the rep type a
/// large quantity. A null [qty] shows "–" (nothing entered yet).
///
/// Keys: `<keyPrefix>.less.<id>`, `.qty.<id>`, `.more.<id>`, and in the
/// typing dialog `<keyPrefix>.qtyField` and `<keyPrefix>.qtyOk`.
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.keyPrefix,
    required this.id,
    required this.qty,
    required this.onStep,
    required this.onSet,
    this.enabled = true,
    this.max,
  });

  final String keyPrefix;
  final String id;
  final int? qty;

  /// −1 or +1.
  final ValueChanged<int> onStep;

  /// A typed quantity.
  final ValueChanged<int> onSet;
  final bool enabled;

  /// Highest quantity; the + button is off at it. Null for no limit.
  final int? max;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final q = qty;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: Key('$keyPrefix.less.$id'),
          tooltip: l10n.orderLess,
          onPressed: enabled && (q == null || q > 0) ? () => onStep(-1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        InkWell(
          onTap: enabled ? () => _type(context) : null,
          child: SizedBox(
            width: 44,
            height: 40,
            child: Center(
              child: Text(
                q == null ? '–' : '$q',
                key: Key('$keyPrefix.qty.$id'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ),
        IconButton(
          key: Key('$keyPrefix.more.$id'),
          tooltip: l10n.orderMore,
          onPressed: enabled && (max == null || (q ?? 0) < max!)
              ? () => onStep(1)
              : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }

  Future<void> _type(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(
      text: qty == null || qty == 0 ? '' : '$qty',
    );
    final value = await showDialog<int>(
      context: context,
      builder: (context) {
        void done() =>
            Navigator.of(context)
                .pop(int.tryParse(controller.text.trim()) ?? 0);
        return AlertDialog(
          title: Text(l10n.returnQty),
          content: TextField(
            key: Key('$keyPrefix.qtyField'),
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
              key: Key('$keyPrefix.qtyOk'),
              onPressed: done,
              child: Text(l10n.orderSetQty),
            ),
          ],
        );
      },
    );
    // Not disposed here: the dialog may still be animating out with it.
    if (value != null) onSet(value);
  }
}
