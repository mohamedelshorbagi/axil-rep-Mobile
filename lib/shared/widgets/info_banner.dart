import 'package:material_ui/material_ui.dart';

import '../../core/theme/field_palette.dart';

enum BannerTone { ok, warn, error, info }

/// Rounded message bar (`.okbar`, `.wbar`): green for done, amber for a
/// warning, red for an error, brand tint for information.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.text,
    this.tone = BannerTone.warn,
    this.icon,
    this.textKey,
  });

  final String text;
  final BannerTone tone;
  final IconData? icon;
  final Key? textKey;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (bg, fg, border, defaultIcon) = switch (tone) {
      BannerTone.ok => (p.greenBg, p.green, null, Icons.check_circle_outline),
      BannerTone.warn => (
        p.amberBg,
        p.amberInk,
        p.amberLine,
        Icons.info_outline,
      ),
      BannerTone.error => (p.redBg, p.red, null, Icons.error_outline),
      BannerTone.info => (p.soft, p.txt, null, Icons.info_outline),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? defaultIcon, size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              key: textKey,
              style: TextStyle(color: fg, fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
