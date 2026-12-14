import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

enum OrbMode { idle, listening, thinking, speaking }

/// Drives the orb: a clock and an "energy" level that follows the mode, faked
/// to look like a voice while listening and speech while answering.
class OrbSim extends ChangeNotifier {
  OrbMode mode = OrbMode.idle;
  double time = 0;
  double energy = 0.1;
  double think = 0;
  final _rnd = Random();
  double _noise = 0;

  void tick(double dt) {
    time += dt;
    _noise += ((_rnd.nextDouble() - 0.5) * 2 - _noise) * min(1, dt * 12);
    final want = switch (mode) {
      OrbMode.idle => 0.1 + 0.05 * sin(time * 1.4),
      OrbMode.listening =>
        0.45 + 0.35 * (sin(time * 9.0).abs() * (0.6 + 0.4 * sin(time * 2.3))) + 0.15 * _noise,
      OrbMode.thinking => 0.22,
      OrbMode.speaking => 0.3 + 0.28 * sin(time * 11).abs() * (0.5 + 0.5 * sin(time * 1.7)) + 0.08 * _noise,
    };
    energy += (want - energy) * min(1, dt * 10);
    think += ((mode == OrbMode.thinking ? 1.0 : 0.0) - think) * min(1, dt * 4);
    notifyListeners();
  }
}

class Orb extends StatelessWidget {
  const Orb({super.key, required this.sim});

  final OrbSim sim;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(painter: OrbPainter(sim), child: const SizedBox.expand()),
  );
}

class OrbPainter extends CustomPainter {
  OrbPainter(this.sim) : super(repaint: sim);

  final OrbSim sim;

  static const _layers = [H.violet, H.cyan, H.pink, H.amber];

  Path _blob(Offset c, double r, int seed, double t, double e) {
    final path = Path();
    const steps = 96;
    for (var i = 0; i <= steps; i++) {
      final a = i / steps * 2 * pi;
      final k = 1 +
          (0.03 + 0.09 * e) * sin(3 * a + t * 1.3 + seed) +
          (0.02 + 0.06 * e) * sin(5 * a - t * 1.9 + seed * 2.1) +
          0.018 * sin(2 * a + t * 0.6 + seed);
      final p = c + Offset(cos(a), sin(a)) * r * k;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = sim;
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 * 0.7 * (1 + s.energy * 0.12 - s.think * 0.08);
    final t = s.time;

    // Halo glow.
    canvas.drawCircle(
      c,
      r * 1.7,
      Paint()
        ..shader = RadialGradient(
          colors: [
            H.violet.withValues(alpha: 0.35 + s.energy * 0.3),
            H.cyan.withValues(alpha: 0.08),
            H.violet.withValues(alpha: 0),
          ],
          stops: const [0.2, 0.6, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r * 1.7)),
    );

    // Listening rings.
    if (s.mode == OrbMode.listening) {
      for (var i = 0; i < 3; i++) {
        final f = (t * 0.7 + i / 3) % 1;
        canvas.drawCircle(
          c,
          r * (1.05 + f * 0.7),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = H.cyan.withValues(alpha: (1 - f) * 0.5 * s.energy),
        );
      }
    }

    final body = _blob(c, r, 0, t, s.energy);
    canvas.saveLayer(Rect.fromCircle(center: c, radius: r * 1.4), Paint());
    canvas.drawPath(body, Paint()..color = const Color(0xFF140C2E));
    canvas.clipPath(body);
    for (var i = 0; i < _layers.length; i++) {
      final orbit = c +
          Offset(cos(t * (0.6 + i * 0.17) + i * 1.7), sin(t * (0.5 + i * 0.13) + i * 2.3)) *
              r *
              (0.35 + s.energy * 0.25);
      final lr = r * (0.95 - i * 0.05);
      canvas.drawPath(
        _blob(orbit, lr, i + 1, t * (1 + i * 0.2), s.energy),
        Paint()
          ..blendMode = BlendMode.screen
          ..shader = RadialGradient(
            colors: [_layers[i].withValues(alpha: 0.95), _layers[i].withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: orbit, radius: lr)),
      );
    }
    // Thinking: a bright band sweeping around.
    if (s.think > 0.01) {
      final rect = Rect.fromCircle(center: c, radius: r * 1.2);
      canvas.drawRect(
        rect,
        Paint()
          ..blendMode = BlendMode.screen
          ..shader = SweepGradient(
            colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.55 * s.think),
              Colors.white.withValues(alpha: 0),
            ],
            stops: const [0.0, 0.08, 0.2],
            transform: GradientRotation(t * 5),
          ).createShader(rect),
      );
    }
    // Glassy highlight and rim.
    canvas.drawCircle(
      c.translate(-r * 0.3, -r * 0.38),
      r * 0.55,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white.withValues(alpha: 0.4), Colors.white.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: c.translate(-r * 0.3, -r * 0.38), radius: r * 0.55)),
    );
    canvas.restore();
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.18),
    );
  }

  @override
  bool shouldRepaint(OrbPainter old) => old.sim != sim;
}

/// Slow aurora behind everything; it brightens with the orb.
class AuroraPainter extends CustomPainter {
  AuroraPainter(this.sim) : super(repaint: sim);

  final OrbSim sim;

  @override
  void paint(Canvas canvas, Size size) {
    final t = sim.time * 0.15;
    final w = size.width, h = size.height;
    final blobs = [
      (Offset(w * (0.2 + 0.15 * sin(t)), h * (0.15 + 0.05 * cos(t * 1.3))), w * 0.9, H.violet),
      (Offset(w * (0.85 + 0.1 * cos(t * 0.8)), h * (0.4 + 0.08 * sin(t))), w * 0.8, H.cyan),
      (Offset(w * (0.4 + 0.2 * cos(t * 0.6)), h * (0.85 + 0.04 * sin(t * 1.1))), w, H.pink),
    ];
    final a = 0.12 + sim.energy * 0.12;
    for (final (o, r, col) in blobs) {
      canvas.drawCircle(
        o,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [col.withValues(alpha: a), col.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: o, radius: r)),
      );
    }
  }

  @override
  bool shouldRepaint(AuroraPainter old) => old.sim != sim;
}
