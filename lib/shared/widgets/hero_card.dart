import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/field_palette.dart';

/// Dark gradient card with a soft brand glow (`.hero`): the day's progress
/// on Today. [leading] is usually a [ProgressRing].
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.titleKey,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Key? titleKey;

  @override
  Widget build(BuildContext context) {
    return HeroSurface(
      borderRadius: BorderRadius.circular(26),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 16)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  key: titleKey,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .85),
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The hero gradient with the brand glow in the top end corner, for any
/// content (also the teal screen header).
class HeroSurface extends StatelessWidget {
  const HeroSurface({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ClipRRect(
      borderRadius: borderRadius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: rtl ? const Alignment(-1, -1) : const Alignment(1, -1),
            radius: 1.4,
            colors: [p.hero2, p.hero1],
            stops: const [0, .62],
          ),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              end: -40,
              top: -60,
              child: IgnorePointer(
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        p.pri.withValues(alpha: .3),
                        p.pri.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

/// Ring with the share done and a label in the middle (`.ring`).
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.label,
    this.size = 72,
    this.onDark = true,
  });

  /// 0..1.
  final double value;
  final String label;
  final double size;

  /// White track and label for the hero; ink otherwise.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _RingPainter(
          value: value.clamp(0, 1).toDouble(),
          track: onDark ? Colors.white.withValues(alpha: .18) : p.line2,
          arc: p.pri,
        ),
        child: Center(
          child: Text(
            label,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: onDark ? Colors.white : p.ink,
              fontSize: size / 4.4,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.value, required this.track, required this.arc});

  final double value;
  final Color track;
  final Color arc;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, 2 * math.pi, false, paint..color = track);
    if (value > 0) {
      canvas.drawArc(
        r,
        -math.pi / 2,
        2 * math.pi * value,
        false,
        paint..color = arc,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.track != track || old.arc != arc;
}
