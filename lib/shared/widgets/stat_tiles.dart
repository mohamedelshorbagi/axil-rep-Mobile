import 'package:material_ui/material_ui.dart';

import '../../core/theme/field_palette.dart';

/// One figure in a [StatTiles] row.
typedef StatTile = ({String value, String label, Key? key});

/// Row of small figures (`.mstat`), e.g. visits, km, doctors.
class StatTiles extends StatelessWidget {
  const StatTiles({super.key, required this.tiles, this.raised = true});

  final List<StatTile> tiles;

  /// White tiles on the screen background; grey tiles inside a card.
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        for (final (i, t) in tiles.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: raised ? p.surf : p.bg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.value,
                    key: t.key,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.4,
                      color: p.ink,
                    ),
                  ),
                  Text(t.label, style: TextStyle(fontSize: 12, color: p.ink6)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
