import 'package:material_ui/material_ui.dart';

import '../../core/theme/field_palette.dart';

/// Round avatar with up to two initials (`.av`), in the brand tint.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(
    this.name, {
    super.key,
    this.size = 36,
    this.onDark = false,
  });

  final String name;

  /// 28 small, 36 normal, 48 large.
  final double size;

  /// Translucent white on the hero surface.
  final bool onDark;

  /// "Karim Adel" → "KA"; "Dr. Hany Fawzy" → "HF".
  static String initials(String name) {
    final words = name
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && !w.endsWith('.'))
        .toList();
    if (words.isEmpty) return '';
    final first = words.first.characters.first;
    final last = words.length > 1 ? words.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: onDark ? Colors.white.withValues(alpha: .12) : p.soft,
      ),
      child: Text(
        initials(name),
        style: TextStyle(
          color: onDark ? Colors.white : p.txt,
          fontWeight: FontWeight.w600,
          fontSize: size * .36,
        ),
      ),
    );
  }
}
