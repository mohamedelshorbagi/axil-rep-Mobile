import 'package:material_ui/material_ui.dart';

import '../../core/theme/field_palette.dart';

/// 40 px round icon button (`.round`): white on the screen background,
/// translucent on the hero.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.onDark = false,
    this.badge,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool onDark;

  /// A count shown on the corner; hidden when null or 0.
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final button = Material(
      color: onDark ? Colors.white.withValues(alpha: .12) : p.surf,
      shape: const CircleBorder(),
      elevation: onDark ? 0 : .5,
      shadowColor: const Color(0x260F172A),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, size: 20, color: onDark ? Colors.white : p.ink7),
      ),
    );
    final n = badge ?? 0;
    return SizedBox.square(
      dimension: 40,
      child: n > 0 ? Badge(label: Text('$n'), child: button) : button,
    );
  }
}
