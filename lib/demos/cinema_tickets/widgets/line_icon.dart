import 'dart:math';

import 'package:material_ui/material_ui.dart';

enum Glyph { search, user, back, forward, close, check, star, tearDown }

/// Thin, hand-drawn line icons that match the condensed type.
class LineIcon extends StatelessWidget {
  const LineIcon(
    this.glyph, {
    super.key,
    this.size = 22,
    required this.color,
    this.stroke = 1.6,
  });

  final Glyph glyph;
  final double size;
  final Color color;
  final double stroke;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _GlyphPainter(glyph, color, stroke)),
  );
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.color, this.stroke);

  final Glyph glyph;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset o(double x, double y) => Offset(x * s, y * s);
    Path poly(List<Offset> pts) => Path()..addPolygon(pts, false);

    switch (glyph) {
      case Glyph.search:
        canvas.drawCircle(o(0.44, 0.44), s * 0.28, p);
        canvas.drawLine(o(0.65, 0.65), o(0.86, 0.86), p);
      case Glyph.user:
        canvas.drawCircle(o(0.5, 0.34), s * 0.17, p);
        canvas.drawArc(
          Rect.fromCenter(center: o(0.5, 0.92), width: s * 0.7, height: s * 0.6),
          pi,
          pi,
          false,
          p,
        );
      case Glyph.back:
        canvas.drawLine(o(0.82, 0.5), o(0.18, 0.5), p);
        canvas.drawPath(poly([o(0.42, 0.26), o(0.18, 0.5), o(0.42, 0.74)]), p);
      case Glyph.forward:
        canvas.drawLine(o(0.18, 0.5), o(0.82, 0.5), p);
        canvas.drawPath(poly([o(0.58, 0.26), o(0.82, 0.5), o(0.58, 0.74)]), p);
      case Glyph.close:
        canvas.drawLine(o(0.25, 0.25), o(0.75, 0.75), p);
        canvas.drawLine(o(0.75, 0.25), o(0.25, 0.75), p);
      case Glyph.check:
        canvas.drawPath(poly([o(0.2, 0.52), o(0.42, 0.72), o(0.8, 0.3)]), p);
      case Glyph.star:
        final star = Path();
        for (var i = 0; i < 10; i++) {
          final r = s * (i.isEven ? 0.46 : 0.2);
          final a = -pi / 2 + i * pi / 5;
          final pt = Offset(s / 2 + r * cos(a), s * 0.54 + r * sin(a));
          i == 0 ? star.moveTo(pt.dx, pt.dy) : star.lineTo(pt.dx, pt.dy);
        }
        star.close();
        canvas.drawPath(star, Paint()..color = color);
      case Glyph.tearDown:
        canvas.drawPath(poly([o(0.25, 0.2), o(0.5, 0.42), o(0.75, 0.2)]), p);
        canvas.drawPath(poly([o(0.25, 0.52), o(0.5, 0.74), o(0.75, 0.52)]), p);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color || old.stroke != stroke;
}
