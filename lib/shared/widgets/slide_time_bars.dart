import 'package:material_ui/material_ui.dart';

import '../../core/theme/field_palette.dart';

/// Time spent on each slide of a deck as small bars (`.sbars`): the time
/// on top, the bar, and the slide number under it. Times read m:ss left to
/// right in Arabic too; slides keep deck order (start side first).
class SlideTimeBars extends StatelessWidget {
  const SlideTimeBars({super.key, required this.seconds, this.height = 40});

  final List<int> seconds;

  /// Height of the tallest bar.
  final double height;

  static String mmss(int s) =>
      '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final most = seconds.fold(1, (m, s) => s > m ? s : m);
    final small = TextStyle(fontSize: 9.5, color: p.ink6, height: 1.2);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < seconds.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                key: Key('slideBar.$i'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    mmss(seconds[i]),
                    textDirection: TextDirection.ltr,
                    style: small.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    height: (seconds[i] / most * height).clamp(3, height),
                    decoration: BoxDecoration(
                      color: p.pri,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text('${i + 1}', style: small),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// 1 to 5 stars, read-only.
class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.stars, this.size = 15});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: '$stars/5',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var n = 1; n <= 5; n++)
              Icon(
                n <= stars ? Icons.star_rounded : Icons.star_border_rounded,
                size: size,
                color: n <= stars ? p.amber : p.ink4,
              ),
          ],
        ),
      ),
    );
  }
}
