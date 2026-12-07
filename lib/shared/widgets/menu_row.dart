import 'package:material_ui/material_ui.dart';

import '../../core/theme/field_palette.dart';

/// Rounded square behind a row icon (`.mico` brand tint, `.mico2` grey).
class IconBox extends StatelessWidget {
  const IconBox(this.icon, {super.key, this.muted = false, this.color});

  final IconData icon;

  /// Grey box instead of the brand tint.
  final bool muted;

  /// Overrides the icon colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: muted ? p.line2 : p.soft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: color ?? (muted ? p.ink7 : p.txt)),
    );
  }
}

/// A list row: icon box, title and subtitle, and a chevron or [trailing]
/// (`.mrow`). Rows after the first are separated by a hairline when placed
/// in a [MenuList].
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.title,
    this.icon,
    this.leading,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.mutedIcon = false,
    this.subtitleKey,
    this.titleKey,
    this.titleColor,
  });

  final String title;
  final IconData? icon;

  /// Replaces the icon box (e.g. an avatar).
  final Widget? leading;
  final String? subtitle;

  /// Replaces the chevron; pass `SizedBox.shrink()` for nothing.
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool mutedIcon;
  final Key? subtitleKey;
  final Key? titleKey;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final lead =
        leading ?? (icon == null ? null : IconBox(icon!, muted: mutedIcon));
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              if (lead != null) ...[lead, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      key: titleKey,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: titleColor ?? p.ink,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(
                        subtitle!,
                        key: subtitleKey,
                        style: TextStyle(fontSize: 12, color: p.ink6),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ??
                  (onTap == null
                      ? const SizedBox.shrink()
                      // Mirrors itself in RTL (matchTextDirection).
                      : Icon(Icons.chevron_right, size: 18, color: p.ink4)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rows in one card with hairlines between them (`.mc.ml`).
class MenuList extends StatelessWidget {
  const MenuList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surf,
        borderRadius: BorderRadius.circular(24),
        boxShadow: p.cardShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Column(
            children: [
              for (final (i, c) in children.indexed) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: p.line2),
                c,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
