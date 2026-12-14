import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Analog VU meter: cream face, red zone, a needle at [level] (0…1).
class VuMeter extends StatelessWidget {
  const VuMeter({super.key, required this.level, required this.label});

  final double level;
  final String label;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _VuPainter(level, label), child: const SizedBox.expand());
}

class _VuPainter extends CustomPainter {
  _VuPainter(this.level, this.label);

  final double level;
  final String label;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect, const Radius.circular(10));
    canvas.drawRRect(rr, Paint()..color = const Color(0xFF2A1A10));
    final face = RRect.fromRectAndRadius(rect.deflate(5), const Radius.circular(6));
    canvas.drawRRect(
      face,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, 0.8),
          radius: 1.2,
          colors: [Color(0xFFFFE9B5), Color(0xFFE9CF96)],
        ).createShader(rect),
    );

    final pivot = Offset(w / 2, h * 1.05);
    final radius = h * 0.78;
    const a0 = -pi / 2 - 0.75, a1 = -pi / 2 + 0.75;
    final scale = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = V.ink;
    final arcRect = Rect.fromCircle(center: pivot, radius: radius);
    canvas.drawArc(arcRect, a0, (a1 - a0) * 0.72, false, scale);
    canvas.drawArc(
      arcRect,
      a0 + (a1 - a0) * 0.72,
      (a1 - a0) * 0.28,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = V.red,
    );
    for (var i = 0; i <= 10; i++) {
      final a = a0 + (a1 - a0) * i / 10;
      final len = i.isEven ? 7.0 : 4.0;
      canvas.drawLine(
        pivot + Offset(cos(a), sin(a)) * radius,
        pivot + Offset(cos(a), sin(a)) * (radius + len),
        Paint()
          ..strokeWidth = 1.2
          ..color = i > 7 ? V.red : V.ink,
      );
    }
    final vu = TextPainter(
      text: TextSpan(text: 'VU', style: V.mono(11, color: V.ink, weight: FontWeight.w700, spacing: 1)),
      textDirection: TextDirection.ltr,
    )..layout();
    vu.paint(canvas, Offset(w / 2 - vu.width / 2, h * 0.55));
    final lab = TextPainter(
      text: TextSpan(text: label, style: V.mono(9, color: V.ink.withValues(alpha: 0.6), weight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    lab.paint(canvas, Offset(12, h - lab.height - 8));

    // Needle.
    canvas.save();
    canvas.clipRRect(face);
    final a = a0 + (a1 - a0) * level.clamp(0.0, 1.05);
    final tip = pivot + Offset(cos(a), sin(a)) * (radius + 6);
    canvas.drawLine(
      pivot.translate(2, 2),
      tip.translate(2, 2),
      Paint()
        ..strokeWidth = 2
        ..color = Colors.black.withValues(alpha: 0.2),
    );
    canvas.drawLine(
      pivot,
      tip,
      Paint()
        ..strokeWidth = 1.6
        ..color = V.ink,
    );
    canvas.restore();
    // Glass.
    canvas.drawRRect(
      face,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white.withValues(alpha: 0.35), Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: 0)],
          stops: const [0, 0.4, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_VuPainter old) => old.level != level;
}

/// Rotary volume knob: drag up/down (or around) to turn it.
class Knob extends StatefulWidget {
  const Knob({super.key, required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  @override
  State<Knob> createState() => _KnobState();
}

class _KnobState extends State<Knob> {
  var _lastTick = 0;

  void _drag(DragUpdateDetails d) {
    final v = (widget.value - d.delta.dy / 160 + d.delta.dx / 260).clamp(0.0, 1.0);
    final tick = (v * 20).round();
    if (tick != _lastTick) {
      _lastTick = tick;
      HapticFeedback.selectionClick();
    }
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: _drag,
      child: CustomPaint(painter: _KnobPainter(widget.value), child: const SizedBox.expand()),
    );
  }
}

class _KnobPainter extends CustomPainter {
  _KnobPainter(this.value);

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 8;
    const a0 = pi * 0.75, sweep = pi * 1.5;
    for (var i = 0; i <= 20; i++) {
      final a = a0 + sweep * i / 20;
      final on = i / 20 <= value + 0.001;
      canvas.drawLine(
        c + Offset(cos(a), sin(a)) * (r + 3),
        c + Offset(cos(a), sin(a)) * (r + (i % 5 == 0 ? 8 : 6)),
        Paint()
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..color = on ? V.cream : V.creamFaint,
      );
    }
    canvas.drawCircle(
      c.translate(0, 4),
      r,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [Color(0xFFF2EEE6), Color(0xFF9A958C)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    // Knurled edge.
    for (var i = 0; i < 36; i++) {
      final a = i / 36 * 2 * pi + value * sweep;
      canvas.drawLine(
        c + Offset(cos(a), sin(a)) * (r - 4),
        c + Offset(cos(a), sin(a)) * r,
        Paint()
          ..strokeWidth = 1
          ..color = Colors.black.withValues(alpha: 0.18),
      );
    }
    final a = a0 + sweep * value;
    canvas.drawLine(
      c + Offset(cos(a), sin(a)) * r * 0.3,
      c + Offset(cos(a), sin(a)) * r * 0.75,
      Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = V.red,
    );
  }

  @override
  bool shouldRepaint(_KnobPainter old) => old.value != value;
}

/// A cassette with a handwritten label; reels spin while [spinning].
class Cassette extends StatelessWidget {
  const Cassette({super.key, required this.label, required this.color, this.reel = 0});

  final String label;
  final Color color;
  final double reel;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CassettePainter(color, reel),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 7, 10, 0),
        child: Align(
          alignment: Alignment.topCenter,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: V.hand(15),
          ),
        ),
      ),
    );
  }
}

class _CassettePainter extends CustomPainter {
  _CassettePainter(this.color, this.reel);

  final Color color;
  final double reel;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final body = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6));
    canvas.drawRRect(
      body.shift(const Offset(0, 4)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawRRect(body, Paint()..color = color);
    // Paper label.
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(6, 5, w - 6, h * 0.72), const Radius.circular(3)),
      Paint()..color = V.cream,
    );
    canvas.drawLine(
      Offset(12, h * 0.36),
      Offset(w - 12, h * 0.36),
      Paint()
        ..color = V.red.withValues(alpha: 0.5)
        ..strokeWidth = 1,
    );
    // Window with reels.
    final win = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w / 2, h * 0.55), width: w * 0.52, height: h * 0.22),
      Radius.circular(h * 0.11),
    );
    canvas.drawRRect(win, Paint()..color = const Color(0xFF2A221C));
    for (final dx in [-w * 0.15, w * 0.15]) {
      final c = Offset(w / 2 + dx, h * 0.55);
      canvas.drawCircle(c, h * 0.08, Paint()..color = V.cream);
      for (var i = 0; i < 3; i++) {
        final a = reel + i * 2 * pi / 3;
        canvas.drawLine(
          c,
          c + Offset(cos(a), sin(a)) * h * 0.07,
          Paint()
            ..strokeWidth = 1.6
            ..color = const Color(0xFF2A221C),
        );
      }
    }
    // Bottom trapezoid.
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.2, h)
        ..lineTo(w * 0.26, h * 0.8)
        ..lineTo(w * 0.74, h * 0.8)
        ..lineTo(w * 0.8, h)
        ..close(),
      Paint()..color = Colors.black.withValues(alpha: 0.2),
    );
  }

  @override
  bool shouldRepaint(_CassettePainter old) => old.color != color || old.reel != reel;
}

enum Glyph { play, pause, prev, next, down }

class GlyphIcon extends StatelessWidget {
  const GlyphIcon(this.glyph, {super.key, this.size = 24, this.color = V.cream});

  final Glyph glyph;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _GlyphPainter(glyph, color));
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.color);

  final Glyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final fill = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Path tri(double x0, double x1) => Path()
      ..moveTo(x0, s * 0.2)
      ..lineTo(x1, s * 0.5)
      ..lineTo(x0, s * 0.8)
      ..close();
    switch (glyph) {
      case Glyph.play:
        canvas.drawPath(tri(s * 0.3, s * 0.8), fill);
      case Glyph.pause:
        canvas.drawRRect(RRect.fromLTRBR(s * 0.26, s * 0.2, s * 0.42, s * 0.8, const Radius.circular(2)), fill);
        canvas.drawRRect(RRect.fromLTRBR(s * 0.58, s * 0.2, s * 0.74, s * 0.8, const Radius.circular(2)), fill);
      case Glyph.next:
        canvas.drawPath(tri(s * 0.22, s * 0.68), fill);
        canvas.drawRect(Rect.fromLTRB(s * 0.7, s * 0.2, s * 0.8, s * 0.8), fill);
      case Glyph.prev:
        canvas.save();
        canvas.translate(s, 0);
        canvas.scale(-1, 1);
        canvas.drawPath(tri(s * 0.22, s * 0.68), fill);
        canvas.drawRect(Rect.fromLTRB(s * 0.7, s * 0.2, s * 0.8, s * 0.8), fill);
        canvas.restore();
      case Glyph.down:
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.22, s * 0.38)
            ..lineTo(s * 0.5, s * 0.64)
            ..lineTo(s * 0.78, s * 0.38),
          line,
        );
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) => old.glyph != glyph || old.color != color;
}

/// Film grain and a vignette over a flat colour.
class GrainBackground extends StatelessWidget {
  const GrainBackground({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: color),
        const RepaintBoundary(child: CustomPaint(painter: _GrainPainter())),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 1.1,
              colors: [Color(0x00000000), Color(0x99000000)],
              stops: [0.45, 1],
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(5);
    final light = Paint()..color = Colors.white.withValues(alpha: 0.05);
    final dark = Paint()..color = Colors.black.withValues(alpha: 0.08);
    final count = (size.width * size.height / 90).round();
    for (var i = 0; i < count; i++) {
      canvas.drawRect(
        Rect.fromLTWH(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height, 1.2, 1.2),
        rnd.nextBool() ? light : dark,
      );
    }
  }

  @override
  bool shouldRepaint(_GrainPainter old) => false;
}
