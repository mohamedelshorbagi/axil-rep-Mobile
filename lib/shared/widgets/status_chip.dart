import 'package:material_ui/material_ui.dart';

import '../../core/theme/field_palette.dart';

/// Colour of a [StatusChip], as in the prototype's `.c-*` classes.
enum ChipTone { neutral, brand, green, amber, red, blue, violet }

/// Small rounded status label with an optional icon (`.chip`).
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.text,
    this.tone = ChipTone.neutral,
    this.icon,
    this.textKey,
  });

  final String text;
  final ChipTone tone;
  final IconData? icon;

  /// Key on the label, so tests can read it.
  final Key? textKey;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (bg, fg) = switch (tone) {
      ChipTone.neutral => (p.neutralBg, p.ink6),
      ChipTone.brand => (p.soft, p.txt),
      ChipTone.green => (p.greenBg, p.green),
      ChipTone.amber => (p.amberBg, p.amber),
      ChipTone.red => (p.redBg, p.red),
      ChipTone.blue => (p.blueBg, p.blue),
      ChipTone.violet => (p.violetBg, p.violet),
    };
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 2, 10, 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              text,
              key: textKey,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.65,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
