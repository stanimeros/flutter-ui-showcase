import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A drawn film poster. [shift] (-1…1) slides the layers at different speeds
/// for parallax while the carousel moves.
class Poster extends StatelessWidget {
  const Poster({
    super.key,
    required this.movie,
    this.shift = 0,
    this.radius = 28,
    this.showTitle = true,
  });

  final Movie movie;
  final double shift;
  final double radius;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: PosterPainter(
              art: movie.art,
              colors: movie.colors,
              shift: shift,
            ),
          ),
          if (showTitle) ...[
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xAA000000)],
                  stops: [0.5, 1],
                ),
              ),
            ),
            Positioned(
              left: 22,
              right: 22,
              bottom: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LUMEN PRESENTS',
                    style: C.style(
                      10,
                      weight: FontWeight.w700,
                      color: C.dim,
                      spacing: 2.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      movie.title.toUpperCase(),
                      style: C.display(50, height: 0.88),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    movie.tagline,
                    style: C.style(
                      13,
                      weight: FontWeight.w500,
                      color: C.text.withValues(alpha: 0.8),
                      spacing: 0,
                    ).copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class PosterPainter extends CustomPainter {
  PosterPainter({required this.art, required this.colors, this.shift = 0});

  final int art;
  final List<Color> colors;
  final double shift;

  @override
  void paint(Canvas canvas, Size size) {
    switch (art) {
      case 0:
        _ship(canvas, size);
      case 1:
        _blackHole(canvas, size);
      case 2:
        _moonDance(canvas, size);
      default:
        _iceQueen(canvas, size);
    }
  }

  Shader _vertical(Rect r, List<Color> c, [List<double>? stops]) =>
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: c,
        stops: stops,
      ).createShader(r);

  void _stars(Canvas c, Size s, int count, double parallax, {double maxY = 1}) {
    final rnd = Random(7);
    for (var i = 0; i < count; i++) {
      final p = Offset(
        rnd.nextDouble() * s.width - shift * parallax,
        rnd.nextDouble() * s.height * maxY,
      );
      c.drawCircle(
        p,
        0.4 + rnd.nextDouble() * 1.2,
        Paint()..color = Colors.white.withValues(alpha: 0.25 + rnd.nextDouble() * 0.7),
      );
    }
  }

  /// Gigantic: two lovers at the bow, arms out, against a sliced sunset.
  void _ship(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final all = Offset.zero & s;
    c.drawRect(
      all,
      Paint()
        ..shader = _vertical(all, [colors[0], colors[1], colors[2]], [
          0,
          0.5,
          0.66,
        ]),
    );
    final horizon = h * 0.64;
    final sunR = w * 0.3;
    final sunC = Offset(w / 2 - shift * 20, horizon - sunR * 0.5);
    final sunRect = Rect.fromCircle(center: sunC, radius: sunR);

    c.save();
    c.clipRect(Rect.fromLTRB(0, 0, w, horizon));
    c.drawCircle(
      sunC,
      sunR * 1.25,
      Paint()
        ..color = colors[3].withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40),
    );
    c.saveLayer(sunRect.inflate(2), Paint());
    c.drawCircle(
      sunC,
      sunR,
      Paint()..shader = _vertical(sunRect, [colors[3], colors[2]]),
    );
    final cut = Paint()..blendMode = BlendMode.clear;
    for (var i = 0; i < 6; i++) {
      final y = sunC.dy + sunR * 0.08 + i * sunR * 0.17;
      c.drawRect(Rect.fromLTWH(0, y, w, 1.5 + i * 2.0), cut);
    }
    c.restore();
    c.restore();

    final sea = Rect.fromLTRB(0, horizon, w, h);
    c.drawRect(
      sea,
      Paint()
        ..shader = _vertical(sea, [
          Color.lerp(colors[1], colors[0], 0.4)!,
          colors[0],
        ]),
    );
    for (var i = 0; i < 14; i++) {
      final t = i / 13;
      final y = horizon + 6 + i * 5.0 + i * i * 0.9;
      final half = sunR * (0.95 - t * 0.55);
      final x = w / 2 - shift * (20 + 30 * t);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: half * 2, height: 2.5),
          const Radius.circular(2),
        ),
        Paint()..color = colors[3].withValues(alpha: 0.75 - t * 0.6),
      );
    }

    // The bow, cutting in from the left.
    final dx = -shift * 50;
    final deckL = Offset(-30 + dx, h * 0.5);
    final tip = Offset(w * 0.74 + dx, h * 0.57);
    double deckY(double x) => deckL.dy + (tip.dy - deckL.dy) * (x - deckL.dx) / (tip.dx - deckL.dx);
    final hullColor = Color.lerp(colors[0], Colors.black, 0.35)!;
    final hull = Path()
      ..moveTo(deckL.dx, deckL.dy)
      ..lineTo(tip.dx, tip.dy)
      ..quadraticBezierTo(tip.dx - w * 0.06, h * 0.8, tip.dx - w * 0.24, h + 10)
      ..lineTo(-30, h + 10)
      ..close();
    c.drawPath(hull, Paint()..color = hullColor);
    // Railing.
    final rail = Paint()
      ..color = hullColor
      ..strokeWidth = 1.4;
    final railUp = h * 0.035;
    c.drawLine(deckL.translate(0, -railUp), tip.translate(-w * 0.04, -railUp * 0.6), rail);
    for (var x = deckL.dx + 14; x < tip.dx - w * 0.05; x += 14) {
      c.drawLine(Offset(x, deckY(x)), Offset(x, deckY(x) - railUp), rail);
    }
    // The two of them, flying.
    final fh = h * 0.13;
    final x1 = w * 0.55 + dx;
    final x2 = w * 0.49 + dx;
    _figure(c, Offset(x2, deckY(x2)), fh * 1.05, hullColor, arms: 'hold');
    _figure(c, Offset(x1, deckY(x1)), fh, hullColor, arms: 'out', dress: hullColor);
  }

  /// Interplanetary: a black hole with its lensed glowing disk, an astronaut watching.
  void _blackHole(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final all = Offset.zero & s;
    c.drawRect(
      all,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.25),
          radius: 1.1,
          colors: [colors[1], colors[0]],
        ).createShader(all),
    );
    _stars(c, s, 90, 6);

    final r = w * 0.17;
    final pc = Offset(w * 0.5 - shift * 26, h * 0.36);
    final hot = colors[3];
    final warm = colors[2];

    c.drawCircle(
      pc,
      r * 2.4,
      Paint()
        ..color = warm.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50),
    );

    final disk = Rect.fromCenter(center: pc, width: r * 5.2, height: r * 0.9);
    void diskHalf(double start) {
      for (final (width, alpha, blur) in [(14.0, 0.5, 8.0), (6.0, 0.9, 2.0), (2.0, 1.0, 0.0)]) {
        c.drawArc(
          disk,
          start,
          pi,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..color = Color.lerp(warm, hot, width < 6 ? 1 : 0.3)!.withValues(alpha: alpha)
            ..maskFilter = blur > 0 ? MaskFilter.blur(BlurStyle.normal, blur) : null,
        );
      }
    }

    diskHalf(pi); // far side of the disk
    // Light bent over and under the hole.
    for (final (width, alpha, blur) in [(16.0, 0.45, 10.0), (5.0, 0.95, 2.0)]) {
      c.drawCircle(
        pc,
        r * 1.22,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = Color.lerp(warm, hot, 0.6)!.withValues(alpha: alpha)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
      );
    }
    c.drawCircle(pc, r, Paint()..color = Colors.black);
    diskHalf(0); // near side, in front of the hole

    // Rock with the astronaut watching.
    final rx = -shift * 46;
    final rockColor = Color.lerp(colors[0], Colors.black, 0.3)!;
    final rock = Path()
      ..moveTo(w * 0.42 + rx, h)
      ..quadraticBezierTo(w * 0.55 + rx, h * 0.7, w * 0.72 + rx, h * 0.68)
      ..lineTo(w * 0.86 + rx, h * 0.665)
      ..quadraticBezierTo(w * 0.98 + rx, h * 0.68, w + 50, h * 0.74)
      ..lineTo(w + 50, h)
      ..close();
    c.drawPath(rock, Paint()..color = rockColor);
    _figure(c, Offset(w * 0.8 + rx, h * 0.668), h * 0.085, rockColor, head: 0.15);
  }

  /// La La Moon: a couple dancing on the dunes under the moons, yellow dress.
  void _moonDance(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final all = Offset.zero & s;
    c.drawRect(
      all,
      Paint()
        ..shader = _vertical(all, [colors[0], colors[1], colors[2]], [
          0,
          0.6,
          1,
        ]),
    );
    _stars(c, s, 40, 4, maxY: 0.5);
    final moons = [
      (Offset(w * 0.74, h * 0.16), w * 0.14),
      (Offset(w * 0.36, h * 0.3), w * 0.24),
    ];
    for (var i = 0; i < moons.length; i++) {
      final (o, r) = moons[i];
      final cc = o.translate(-shift * (12 + i * 14), 0);
      final rect = Rect.fromCircle(center: cc, radius: r);
      c.drawCircle(
        cc,
        r * 1.2,
        Paint()
          ..color = colors[3].withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
      );
      c.saveLayer(rect.inflate(2), Paint());
      c.drawCircle(cc, r, Paint()..shader = _vertical(rect, [colors[3], colors[2]]));
      c.drawCircle(
        cc.translate(r * 0.45, -r * 0.25),
        r,
        Paint()
          ..color = colors[0].withValues(alpha: 0.4)
          ..blendMode = BlendMode.srcATop,
      );
      c.restore();
    }
    for (var i = 0; i < 2; i++) {
      final base = h * (0.66 + i * 0.12);
      final dx = -shift * (10 + i * 24);
      final path = Path()
        ..moveTo(-40 + dx, base)
        ..quadraticBezierTo(w * 0.35 + dx, base - h * 0.1, w * 0.7 + dx, base)
        ..quadraticBezierTo(w * 0.88 + dx, base + h * 0.05, w + 40 + dx, base - h * 0.03)
        ..lineTo(w + 40, h)
        ..lineTo(-40, h)
        ..close();
      final dune = Color.lerp(colors[1], colors[0], 0.55 + i * 0.35)!;
      c.drawPath(path, Paint()..color = dune);
      if (i == 0) {
        // Mid-twirl: she spins, he holds out a hand.
        final crest = Offset(w * 0.34 + dx, base - h * 0.05);
        _figure(c, crest.translate(-h * 0.035, 1), h * 0.085, dune, arms: 'out');
        _figure(
          c,
          crest.translate(h * 0.03, 1),
          h * 0.078,
          dune,
          arms: 'up',
          dress: const Color(0xFFFFD84D),
        );
      }
    }
  }

  /// Defrosted: the queen on the summit, an ice palace on the next peak, snow.
  void _iceQueen(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final all = Offset.zero & s;
    c.drawRect(
      all,
      Paint()
        ..shader = _vertical(all, [colors[0], colors[1], colors[2]], [
          0,
          0.45,
          0.8,
        ]),
    );

    for (var i = 0; i < 3; i++) {
      final rnd = Random(i + 3);
      final base = h * (0.5 + i * 0.14);
      final dx = -shift * (6 + i * 14);
      final path = Path()..moveTo(-60 + dx, base);
      var x = -60.0;
      while (x < w + 60) {
        x += 30 + rnd.nextDouble() * 50;
        final peak = rnd.nextDouble() * h * (0.14 - i * 0.025);
        path.lineTo(x + dx, base - peak);
        x += 20 + rnd.nextDouble() * 30;
        path.lineTo(x + dx, base - peak * 0.3);
      }
      path
        ..lineTo(w + 60, h)
        ..lineTo(-60, h)
        ..close();
      final top = Color.lerp(colors[3], colors[1], 0.1 + i * 0.25)!;
      final bottom = Color.lerp(colors[1], colors[0], 0.3 + i * 0.22)!;
      c.drawPath(
        path,
        Paint()..shader = _vertical(Rect.fromLTRB(0, base - h * 0.16, w, h), [top, bottom]),
      );
    }

    // Ice palace.
    final px = w * 0.7 - shift * 20;
    final py = h * 0.44;
    final ice = Paint()
      ..shader = _vertical(
        Rect.fromLTRB(px - 60, py - 120, px + 60, py),
        [colors[3], colors[2]],
      );
    c.drawCircle(
      Offset(px, py - 40),
      70,
      Paint()
        ..color = colors[3].withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );
    for (final (ox, tw, th) in [
      (0.0, 16.0, 92.0),
      (-22.0, 12.0, 64.0),
      (22.0, 12.0, 70.0),
      (-40.0, 9.0, 42.0),
      (40.0, 9.0, 46.0),
    ]) {
      final x = px + ox;
      c.drawRect(Rect.fromLTRB(x - tw / 2, py - th * 0.7, x + tw / 2, py), ice);
      c.drawPath(
        Path()
          ..moveTo(x - tw / 2 - 2, py - th * 0.7)
          ..lineTo(x, py - th)
          ..lineTo(x + tw / 2 + 2, py - th * 0.7)
          ..close(),
        ice,
      );
    }

    // Summit with the queen, cape out.
    final rx = -shift * 60;
    final apex = Offset(w * 0.3 + rx, h * 0.52);
    final dark = Color.lerp(colors[0], Colors.black, 0.35)!;
    final ridge = Path()
      ..moveTo(-60 + rx, h * 0.72)
      ..lineTo(apex.dx - w * 0.05, apex.dy + h * 0.015)
      ..lineTo(apex.dx + w * 0.06, apex.dy + h * 0.02)
      ..lineTo(w + 60, h * 0.9)
      ..lineTo(w + 60, h)
      ..lineTo(-60, h)
      ..close();
    c.drawPath(ridge, Paint()..color = dark);
    _figure(c, apex.translate(0, 1), h * 0.09, dark, arms: 'out', dress: dark, cape: true);

    // Snow.
    final rnd = Random(11);
    for (var i = 0; i < 60; i++) {
      final p = Offset(rnd.nextDouble() * w - shift * 30, rnd.nextDouble() * h);
      c.drawCircle(
        p,
        0.8 + rnd.nextDouble() * 1.6,
        Paint()..color = Colors.white.withValues(alpha: 0.4 + rnd.nextDouble() * 0.5),
      );
    }
  }

  /// A small silhouette standing with its feet at [feet]. With [dress] the legs
  /// become a flared skirt in that colour; [cape] adds a long trailing cape.
  void _figure(
    Canvas c,
    Offset feet,
    double h,
    Color color, {
    String arms = 'down',
    double head = 0.11,
    Color? dress,
    bool cape = false,
  }) {
    final line = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final hip = feet.translate(0, -h * 0.44);
    final neck = feet.translate(0, -h * 0.78);
    final shoulder = neck.translate(0, h * 0.05);
    if (cape) {
      c.drawPath(
        Path()
          ..moveTo(shoulder.dx, shoulder.dy)
          ..quadraticBezierTo(shoulder.dx - h * 0.3, hip.dy, shoulder.dx - h * 0.7, feet.dy + h * 0.02)
          ..lineTo(feet.dx - h * 0.1, feet.dy)
          ..close(),
        Paint()..color = color,
      );
    }
    c.drawCircle(neck.translate(0, -h * head), h * head, Paint()..color = color);
    line.strokeWidth = h * 0.17;
    c.drawLine(neck, hip, line);
    if (dress != null) {
      c.drawPath(
        Path()
          ..moveTo(hip.dx - h * 0.07, hip.dy - h * 0.06)
          ..lineTo(hip.dx + h * 0.07, hip.dy - h * 0.06)
          ..lineTo(feet.dx + h * 0.2, feet.dy - h * 0.04)
          ..lineTo(feet.dx - h * 0.2, feet.dy - h * 0.04)
          ..close(),
        Paint()..color = dress,
      );
      line.strokeWidth = h * 0.06;
      c.drawLine(feet.translate(-h * 0.06, -h * 0.05), feet.translate(-h * 0.06, 0), line);
      c.drawLine(feet.translate(h * 0.06, -h * 0.05), feet.translate(h * 0.06, 0), line);
    } else {
      line.strokeWidth = h * 0.09;
      c.drawLine(hip, feet.translate(-h * 0.09, 0), line);
      c.drawLine(hip, feet.translate(h * 0.09, 0), line);
    }
    line.strokeWidth = h * 0.07;
    switch (arms) {
      case 'out':
        c.drawLine(shoulder, shoulder.translate(-h * 0.36, -h * 0.06), line);
        c.drawLine(shoulder, shoulder.translate(h * 0.36, -h * 0.06), line);
      case 'up':
        c.drawLine(shoulder, shoulder.translate(-h * 0.16, -h * 0.3), line);
        c.drawLine(shoulder, shoulder.translate(h * 0.16, -h * 0.3), line);
      case 'hold':
        c.drawLine(shoulder, shoulder.translate(h * 0.24, h * 0.18), line);
        c.drawLine(shoulder, shoulder.translate(h * 0.2, h * 0.26), line);
      default:
        c.drawLine(shoulder, shoulder.translate(-h * 0.12, h * 0.32), line);
        c.drawLine(shoulder, shoulder.translate(h * 0.12, h * 0.32), line);
    }
  }

  @override
  bool shouldRepaint(PosterPainter old) =>
      old.art != art || old.shift != shift || old.colors != colors;
}
