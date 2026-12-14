import 'package:material_ui/material_ui.dart';

import '../theme.dart';

enum LineIcon { search, bag, back, plus, minus, check }

/// Hairline icons drawn on a 24-unit grid, with a fixed stroke in logical
/// pixels at any size (thinner than the Material set).
class LineIconView extends StatelessWidget {
  const LineIconView(
    this.icon, {
    super.key,
    this.size = 24,
    this.color = F.ink,
    this.stroke = 1.3,
  });

  final LineIcon icon;
  final double size;
  final Color color;
  final double stroke;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _LineIconPainter(icon, color, stroke),
  );
}

class _LineIconPainter extends CustomPainter {
  _LineIconPainter(this.icon, this.color, this.stroke);

  final LineIcon icon;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24;
    canvas.scale(k);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke / k
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void line(List<Offset> pts) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final o in pts.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(path, p);
    }

    switch (icon) {
      case LineIcon.search:
        canvas.drawCircle(const Offset(10.5, 10.5), 6.5, p);
        line(const [Offset(15.3, 15.3), Offset(20, 20)]);
      case LineIcon.bag:
        canvas.drawRect(const Rect.fromLTRB(5, 8.5, 19, 20.5), p);
        canvas.drawPath(
          Path()
            ..moveTo(9, 8.5)
            ..cubicTo(9, 3.8, 15, 3.8, 15, 8.5),
          p,
        );
      case LineIcon.back:
        line(const [Offset(15, 5), Offset(8, 12), Offset(15, 19)]);
      case LineIcon.plus:
        line(const [Offset(12, 6), Offset(12, 18)]);
        line(const [Offset(6, 12), Offset(18, 12)]);
      case LineIcon.minus:
        line(const [Offset(6, 12), Offset(18, 12)]);
      case LineIcon.check:
        line(const [Offset(6, 12.5), Offset(10, 16.5), Offset(18, 8)]);
    }
  }

  @override
  bool shouldRepaint(_LineIconPainter old) =>
      old.icon != icon || old.color != color || old.stroke != stroke;
}
