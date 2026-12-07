import 'package:material_ui/material_ui.dart';

import '../../core/theme/field_palette.dart';

/// A row of pill buttons that pick one filter (`.hchips`); scrolls
/// sideways when it does not fit. A null value stands for "all".
class ChipFilterBar<T> extends StatelessWidget {
  const ChipFilterBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.keyPrefix = 'filter',
  });

  final List<(T?, String)> options;
  final T? selected;
  final ValueChanged<T?> onSelected;

  /// Each pill gets the key `<keyPrefix>.<value or all>`.
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (i, (value, label)) in options.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Semantics(
              selected: value == selected,
              button: true,
              child: Material(
                key: Key('$keyPrefix.${value ?? 'all'}'),
                color: value == selected ? p.hero1 : p.surf,
                shape: StadiumBorder(
                  side: BorderSide(color: value == selected ? p.hero1 : p.line),
                ),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => onSelected(value),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: value == selected ? Colors.white : p.ink7,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
