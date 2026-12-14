import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A worn record sleeve: the drawn cover plus ring wear and soft edges.
class Sleeve extends StatelessWidget {
  const Sleeve({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 12)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: CustomPaint(
          painter: CoverPainter(album.art),
          foregroundPainter: _WearPainter(),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _WearPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    // Ring wear from the record inside.
    canvas.drawCircle(
      c,
      size.width * 0.46,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.05
        ..color = Colors.white.withValues(alpha: 0.06)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    // Faded edges.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white.withValues(alpha: 0.12),
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white.withValues(alpha: 0.1), Colors.transparent, Colors.black.withValues(alpha: 0.15)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_WearPainter old) => false;
}

class CoverPainter extends CustomPainter {
  CoverPainter(this.art);

  final int art;

  @override
  void paint(Canvas canvas, Size size) {
    switch (art) {
      case 0:
        _prism(canvas, size);
      case 1:
        _crossing(canvas, size);
      case 2:
        _drizzle(canvas, size);
      case 3:
        _pool(canvas, size);
      default:
        _ridges(canvas, size);
    }
  }

  /// Bright Side of the Moon: the famous prism, but on the bright side.
  void _prism(Canvas c, Size s) {
    final w = s.width;
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFF1E8D6));
    final top = Offset(w * 0.5, w * 0.3);
    final l = Offset(w * 0.3, w * 0.66);
    final r = Offset(w * 0.7, w * 0.66);
    final hit = Offset.lerp(top, l, 0.5)!;
    // Incoming beam.
    c.drawLine(
      Offset(0, w * 0.6),
      hit,
      Paint()
        ..color = const Color(0xFF1C1410)
        ..strokeWidth = w * 0.012,
    );
    // Spectrum.
    const bands = [
      Color(0xFFE53935),
      Color(0xFFFF8F00),
      Color(0xFFFDD835),
      Color(0xFF43A047),
      Color(0xFF1E88E5),
      Color(0xFF8E24AA),
    ];
    final exitTop = Offset.lerp(top, r, 0.44)!;
    final exitBot = Offset.lerp(top, r, 0.56)!;
    for (var i = 0; i < bands.length; i++) {
      final a = Offset.lerp(exitTop, exitBot, i / bands.length)!;
      final b = Offset.lerp(exitTop, exitBot, (i + 1) / bands.length)!;
      final y0 = w * (0.47 + i * 0.035);
      c.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(w, y0)
          ..lineTo(w, y0 + w * 0.035)
          ..lineTo(b.dx, b.dy)
          ..close(),
        Paint()..color = bands[i],
      );
    }
    // Inner beam through the glass.
    c.drawPath(
      Path()
        ..moveTo(hit.dx, hit.dy)
        ..lineTo(exitTop.dx, exitTop.dy)
        ..lineTo(exitBot.dx, exitBot.dy)
        ..close(),
      Paint()..color = const Color(0x33000000),
    );
    c.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(r.dx, r.dy)
        ..lineTo(l.dx, l.dy)
        ..close(),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.014
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF1C1410),
    );
  }

  /// Abbey Lane: four figures on a zebra crossing.
  void _crossing(Canvas c, Size s) {
    final w = s.width;
    final sky = Rect.fromLTWH(0, 0, w, w * 0.5);
    c.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9CC7E0), Color(0xFFDDE8DA)],
        ).createShader(sky),
    );
    // Trees.
    final tree = Paint()..color = const Color(0xFF4E7A3A);
    final rnd = Random(4);
    for (var i = 0; i < 9; i++) {
      c.drawCircle(
        Offset(i * w / 8, w * (0.42 + rnd.nextDouble() * 0.05)),
        w * (0.08 + rnd.nextDouble() * 0.05),
        tree,
      );
    }
    // Road.
    final road = Rect.fromLTWH(0, w * 0.5, w, w * 0.5);
    c.drawRect(road, Paint()..color = const Color(0xFF6E6A66));
    // Zebra stripes, getting wider toward us.
    for (var i = 0; i < 6; i++) {
      final y0 = w * 0.52 + i * i * w * 0.012 + i * w * 0.05;
      final hgt = w * (0.018 + i * 0.008);
      final inset = w * (0.3 - i * 0.05);
      c.drawRect(Rect.fromLTRB(inset, y0, w - inset, y0 + hgt), Paint()..color = const Color(0xFFF1EEE6));
    }
    // A parked car, a little lost.
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.02, w * 0.47, w * 0.18, w * 0.07), Radius.circular(w * 0.02)),
      Paint()..color = const Color(0xFFE9E4D8),
    );
    // Four walkers.
    const coats = [Color(0xFFF4F1EA), Color(0xFF1C1410), Color(0xFF2B2A2E), Color(0xFF3F5A7A)];
    for (var i = 0; i < 4; i++) {
      final x = w * (0.22 + i * 0.18);
      _walker(c, Offset(x, w * 0.8), w * 0.3, coats[i], stride: i.isEven ? 1 : -1);
    }
  }

  void _walker(Canvas c, Offset feet, double h, Color color, {double stride = 1}) {
    final p = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final hip = feet.translate(0, -h * 0.45);
    final neck = feet.translate(0, -h * 0.82);
    c.drawCircle(neck.translate(0, -h * 0.08), h * 0.075, Paint()..color = color);
    p.strokeWidth = h * 0.16;
    c.drawLine(neck, hip, p);
    p.strokeWidth = h * 0.08;
    c.drawLine(hip, feet.translate(h * 0.14 * stride, 0), p);
    c.drawLine(hip, feet.translate(-h * 0.12 * stride, 0), p);
    p.strokeWidth = h * 0.06;
    final sh = neck.translate(0, h * 0.06);
    c.drawLine(sh, sh.translate(-h * 0.12 * stride, h * 0.3), p);
    c.drawLine(sh, sh.translate(h * 0.1 * stride, h * 0.3), p);
  }

  /// Purple Drizzle: a figure under an umbrella in light purple rain.
  void _drizzle(Canvas c, Size s) {
    final w = s.width;
    final all = Offset.zero & s;
    c.drawRect(
      all,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.3),
          radius: 1,
          colors: [Color(0xFFB264E8), Color(0xFF4B1470)],
        ).createShader(all),
    );
    final rnd = Random(9);
    final rain = Paint()
      ..color = const Color(0x88F3D9FF)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 70; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * w;
      c.drawLine(Offset(x, y), Offset(x - w * 0.015, y + w * 0.045), rain);
    }
    // Puddle.
    c.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, w * 0.86), width: w * 0.6, height: w * 0.07),
      Paint()..color = const Color(0x55F3D9FF),
    );
    // Figure.
    final ink = Paint()..color = const Color(0xFF1E0730);
    final feet = Offset(w * 0.5, w * 0.85);
    final p = Paint()
      ..color = ink.color
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    c.drawCircle(feet.translate(0, -w * 0.33), w * 0.035, ink);
    c.drawPath(
      Path()
        ..moveTo(feet.dx - w * 0.04, feet.dy - w * 0.29)
        ..lineTo(feet.dx + w * 0.04, feet.dy - w * 0.29)
        ..lineTo(feet.dx + w * 0.08, feet.dy - w * 0.08)
        ..lineTo(feet.dx - w * 0.08, feet.dy - w * 0.08)
        ..close(),
      ink,
    );
    p.strokeWidth = w * 0.022;
    c.drawLine(feet.translate(-w * 0.03, -w * 0.08), feet.translate(-w * 0.03, 0), p);
    c.drawLine(feet.translate(w * 0.03, -w * 0.08), feet.translate(w * 0.03, 0), p);
    // Umbrella.
    final handle = feet.translate(w * 0.06, -w * 0.22);
    final canopyTop = feet.translate(w * 0.02, -w * 0.5);
    p.strokeWidth = w * 0.012;
    c.drawLine(handle, canopyTop, p);
    c.drawLine(feet.translate(w * 0.03, -w * 0.26), handle, p..strokeWidth = w * 0.018);
    final canopy = Path()..moveTo(canopyTop.dx - w * 0.22, canopyTop.dy + w * 0.09);
    canopy.quadraticBezierTo(canopyTop.dx, canopyTop.dy - w * 0.09, canopyTop.dx + w * 0.22, canopyTop.dy + w * 0.09);
    for (var i = 0; i < 4; i++) {
      final x0 = canopyTop.dx + w * 0.22 - i * w * 0.11;
      canopy.quadraticBezierTo(x0 - w * 0.055, canopyTop.dy + w * 0.06, x0 - w * 0.11, canopyTop.dy + w * 0.09);
    }
    c.drawPath(canopy, Paint()..color = const Color(0xFF7A1FB0));
    c.drawPath(
      canopy,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = ink.color,
    );
  }

  /// Nevermind the Pool: a goldfish chasing a coin on a hook.
  void _pool(Canvas c, Size s) {
    final w = s.width;
    final all = Offset.zero & s;
    c.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4FC3E8), Color(0xFF0B4F86)],
        ).createShader(all),
    );
    // Caustics.
    final light = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = const Color(0x55FFFFFF);
    for (var i = 0; i < 9; i++) {
      final path = Path();
      for (var x = 0.0; x <= w; x += 4) {
        final y = w * (0.06 + i * 0.07) + sin(x * 0.06 + i * 1.7) * w * 0.015;
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      c.drawPath(path, light);
    }
    // Hook and coin.
    final coin = Offset(w * 0.62, w * 0.42);
    c.drawLine(
      Offset(coin.dx, 0),
      coin.translate(0, -w * 0.06),
      Paint()
        ..color = const Color(0xCCFFFFFF)
        ..strokeWidth = 1.2,
    );
    c.drawCircle(coin, w * 0.06, Paint()..color = const Color(0xFFFFC233));
    c.drawCircle(
      coin,
      w * 0.045,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFFB57F00),
    );
    // Goldfish.
    final fish = Offset(w * 0.36, w * 0.6);
    final body = Rect.fromCenter(center: fish, width: w * 0.24, height: w * 0.13);
    c.drawPath(
      Path()
        ..moveTo(fish.dx - w * 0.1, fish.dy)
        ..lineTo(fish.dx - w * 0.22, fish.dy - w * 0.08)
        ..lineTo(fish.dx - w * 0.2, fish.dy)
        ..lineTo(fish.dx - w * 0.22, fish.dy + w * 0.08)
        ..close(),
      Paint()..color = const Color(0xFFFF7A1A),
    );
    c.drawOval(body, Paint()..color = const Color(0xFFFF8F2E));
    c.drawCircle(fish.translate(w * 0.07, -w * 0.015), w * 0.015, Paint()..color = const Color(0xFF1C1410));
    // Bubbles toward the coin.
    for (var i = 0; i < 4; i++) {
      c.drawCircle(
        fish.translate(w * (0.14 + i * 0.03), -w * (0.06 + i * 0.05)),
        w * (0.012 + i * 0.004),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0xAAFFFFFF),
      );
    }
  }

  /// Known Pleasures: stacked ridgelines on black.
  void _ridges(Canvas c, Size s) {
    final w = s.width;
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFF0E0D0D));
    final rnd = Random(21);
    const lines = 30;
    final x0 = w * 0.24, x1 = w * 0.76;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = const Color(0xFFF3E9D6);
    final fill = Paint()..color = const Color(0xFF0E0D0D);
    for (var i = 0; i < lines; i++) {
      final base = w * 0.24 + i * w * 0.018;
      final peaks = [
        for (var k = 0; k < 4; k++) (0.35 + rnd.nextDouble() * 0.3, 0.02 + rnd.nextDouble() * 0.05, rnd.nextDouble() * w * 0.11),
      ];
      final path = Path()..moveTo(x0, base);
      for (var x = x0; x <= x1; x += 1.5) {
        final t = (x - x0) / (x1 - x0);
        var y = base - (rnd.nextDouble() * w * 0.004);
        for (final (center, width, height) in peaks) {
          final d = (t - center) / width;
          y -= height * exp(-d * d);
        }
        path.lineTo(x, y);
      }
      final closed = Path.from(path)
        ..lineTo(x1, base + w * 0.2)
        ..lineTo(x0, base + w * 0.2)
        ..close();
      c.drawPath(closed, fill);
      c.drawPath(path, line);
    }
  }

  @override
  bool shouldRepaint(CoverPainter old) => old.art != art;
}
