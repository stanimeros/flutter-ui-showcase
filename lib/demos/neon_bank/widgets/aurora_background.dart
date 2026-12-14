import 'dart:math';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Slow drifting neon blobs over a faint dot grid.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _AuroraPainter(_c)),
          ),
        ),
        Positioned.fill(child: widget.child),
      ],
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.t) : super(repaint: t);

  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = B.bg);
    final v = t.value * 2 * pi;
    final blobs = [
      (Offset(0.15 + 0.15 * sin(v), 0.12 + 0.06 * cos(2 * v)), 0.8, B.violet),
      (Offset(0.9 + 0.1 * cos(v), 0.45 + 0.1 * sin(v)), 0.6, B.cyan),
      (Offset(0.3 + 0.2 * sin(v + 2), 0.95 + 0.05 * cos(v)), 0.75, B.magenta),
    ];
    for (final (pos, r, color) in blobs) {
      final center = Offset(pos.dx * size.width, pos.dy * size.height);
      final radius = r * size.width;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
    const step = 24.0;
    final points = <Offset>[
      for (var y = step / 2; y < size.height; y += step)
        for (var x = step / 2; x < size.width; x += step) Offset(x, y),
    ];
    canvas.drawPoints(
      PointMode.points,
      points,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.06)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => false;
}
