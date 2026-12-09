import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';

/// Opens the pad for the doctor to sign for the samples (MR-08). Returns
/// the strokes, each point scaled to 0..1 of the pad, or null when closed
/// without signing.
Future<List<List<Offset>>?> openSignaturePad(
  BuildContext context, {
  required String doctorName,
  required int units,
}) => Navigator.of(context).push<List<List<Offset>>>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => SignaturePadScreen(doctorName: doctorName, units: units),
  ),
);

class SignaturePadScreen extends StatefulWidget {
  const SignaturePadScreen({
    super.key,
    required this.doctorName,
    required this.units,
  });

  final String doctorName;
  final int units;

  @override
  State<SignaturePadScreen> createState() => _SignaturePadScreenState();
}

class _SignaturePadScreenState extends State<SignaturePadScreen> {
  final List<List<Offset>> _strokes = [];
  Size _size = Size.zero;

  Offset _scaled(Offset p) => Offset(
    _size.width == 0 ? 0 : (p.dx / _size.width).clamp(0, 1),
    _size.height == 0 ? 0 : (p.dy / _size.height).clamp(0, 1),
  );

  bool get _signed => _strokes.any((s) => s.length > 1);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.signatureTitle),
        actions: [
          TextButton(
            key: const Key('signature.clear'),
            onPressed: _strokes.isEmpty ? null : () => setState(_strokes.clear),
            child: Text(l10n.signatureClear),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.signatureHelp(widget.doctorName, widget.units),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    _size = box.biggest;
                    return GestureDetector(
                      key: const Key('signature.pad'),
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (d) => setState(
                        () => _strokes.add([_scaled(d.localPosition)]),
                      ),
                      onPanUpdate: (d) => setState(
                        () => _strokes.last.add(_scaled(d.localPosition)),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: p.surf,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: p.line2),
                        ),
                        child: CustomPaint(
                          painter: _InkPainter(_strokes, p.ink),
                          child: _strokes.isEmpty
                              ? Center(
                                  child: Text(
                                    l10n.signatureHint,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                )
                              : const SizedBox.expand(),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('signature.save'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _signed
                    ? () => Navigator.of(context).pop([
                        for (final s in _strokes)
                          if (s.length > 1) List<Offset>.of(s),
                      ])
                    : null,
                icon: const Icon(Icons.check),
                label: Text(l10n.signatureSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter(this.strokes, this.color);

  final List<List<Offset>> strokes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final s in strokes) {
      if (s.isEmpty) continue;
      final path = Path()
        ..moveTo(s.first.dx * size.width, s.first.dy * size.height);
      for (final p in s.skip(1)) {
        path.lineTo(p.dx * size.width, p.dy * size.height);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_InkPainter old) => true;
}
