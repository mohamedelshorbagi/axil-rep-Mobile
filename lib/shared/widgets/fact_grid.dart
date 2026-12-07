import 'package:material_ui/material_ui.dart';

import '../../core/theme/field_palette.dart';
import 'field_card.dart';

/// One label and value in a [FactGrid].
typedef Fact = ({String label, String value, bool muted, Key? key});

/// Label and value pairs in two columns inside a card (`.facts`), e.g. a
/// doctor's profile.
class FactGrid extends StatelessWidget {
  const FactGrid({super.key, required this.facts});

  final List<Fact> facts;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return FieldCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = (box.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            children: [
              for (final f in facts)
                SizedBox(
                  width: w,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          f.label,
                          style: TextStyle(fontSize: 11.5, color: p.ink6),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          f.value,
                          key: f.key,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: f.muted
                                ? FontWeight.w400
                                : FontWeight.w600,
                            color: f.muted ? p.ink4 : p.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
