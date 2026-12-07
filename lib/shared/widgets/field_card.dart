import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/field_palette.dart';

/// White rounded card with the prototype's soft shadow (`.mc`).
class FieldCard extends StatelessWidget {
  const FieldCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Defaults to the surface colour.
  final Color? color;

  /// A card holding a list of [MenuRow]s or tiles, with tight padding
  /// (`.mc.ml`).
  const FieldCard.list({super.key, required this.child, this.onTap, this.color})
    : padding = const EdgeInsets.symmetric(horizontal: 6, vertical: 2);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(AppTheme.cardRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? p.surf,
        borderRadius: radius,
        boxShadow: p.cardShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Section title with an optional action on the end side (`.sec > h3`).
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.icon,
    this.trailing,
    this.action,
    this.onAction,
    this.actionKey,
  });

  final String title;
  final IconData? icon;

  /// Quiet text on the end side, e.g. "4 stops".
  final String? trailing;

  /// A link-style action on the end side.
  final String? action;
  final VoidCallback? onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: p.ink7),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: p.ink,
              ),
            ),
          ),
          if (trailing != null)
            Text(trailing!, style: TextStyle(fontSize: 12, color: p.ink6)),
          if (action != null)
            InkWell(
              key: actionKey,
              onTap: onAction,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  action!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: p.txt,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
