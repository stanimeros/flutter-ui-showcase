import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'cover.dart';

/// A vinyl disc at [angle]: grooves, a label carrying the cover art, and a
/// light reflection that stays still while the disc turns.
class Record extends StatelessWidget {
  const Record({super.key, required this.art, required this.angle});

  final int art;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DiscPainter(art, angle),
      foregroundPainter: _SheenPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _DiscPainter extends CustomPainter {
  _DiscPainter(this.art, this.angle);

  final int art;
  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    canvas.drawCircle(
      c.translate(0, r * 0.04),
      r,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.06),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF1B1B1B), Color(0xFF0C0C0C), Color(0xFF1A1A1A)],
          stops: [0.3, 0.8, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    // Grooves, with a gap between tracks.
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;
    for (var rr = r * 0.4; rr < r * 0.96; rr += r * 0.012) {
      final t = (rr / r * 37).floor() % 9;
      groove.color = Colors.white.withValues(alpha: t == 0 ? 0.0 : 0.05);
      canvas.drawCircle(c, rr, groove);
    }
    canvas.drawCircle(
      c,
      r * 0.985,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.02
        ..color = const Color(0xFF262626),
    );

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    // Label: the cover, clipped round.
    final lr = r * 0.34;
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: lr)));
    canvas.translate(-lr, -lr);
    CoverPainter(art).paint(canvas, Size.square(lr * 2));
    canvas.restore();
    canvas.drawCircle(
      Offset.zero,
      lr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.black.withValues(alpha: 0.4),
    );
    // A scuff on the vinyl so the spin reads even on plain labels.
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r * 0.7),
      -0.3,
      0.6,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.012
        ..color = Colors.white.withValues(alpha: 0.12),
    );
    canvas.restore();

    // Spindle.
    canvas.drawCircle(c, r * 0.035, Paint()..color = const Color(0xFFD9D6CF));
    canvas.drawCircle(c, r * 0.035, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.black.withValues(alpha: 0.4));
  }

  @override
  bool shouldRepaint(_DiscPainter old) => old.angle != angle || old.art != art;
}

class _SheenPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.save();
    canvas.clipPath(
      Path.combine(
        PathOperation.difference,
        Path()..addOval(rect),
        Path()..addOval(Rect.fromCircle(center: c, radius: r * 0.35)),
      ),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = SweepGradient(
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.13),
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.13),
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const [0.05, 0.13, 0.22, 0.55, 0.63, 0.72, 1],
          transform: const GradientRotation(-pi / 4),
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SheenPainter old) => false;
}
