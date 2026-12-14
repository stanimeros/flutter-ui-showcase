import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'player_sim.dart';
import 'record.dart';

/// Geometry shared by the painter and the gestures.
class _Geo {
  _Geo(Size s)
    : size = s,
      center = Offset(s.width * 0.42, s.height * 0.52),
      platterR = s.height * 0.42,
      pivot = Offset(s.width * 0.85, s.height * 0.17) {
    recordR = platterR * 0.95;
    final d = pivot - center;
    dist = d.distance;
    armLen = dist * 1.02;
    base = atan2(-d.dy, -d.dx);
  }

  final Size size;
  final Offset center;
  final double platterR;
  final Offset pivot;
  late final double recordR;
  late final double dist;
  late final double armLen;
  late final double base;

  /// Arm angle that puts the stylus [r] away from the spindle.
  double angleFor(double r) {
    final c = ((armLen * armLen + dist * dist - r * r) / (2 * armLen * dist)).clamp(-1.0, 1.0);
    return base - acos(c);
  }

  double get outer => angleFor(recordR * 0.93);
  double get inner => angleFor(recordR * 0.45);
  double get rest => angleFor(recordR * 1.32);

  double armAngle(PlayerSim s) {
    final play = outer + (inner - outer) * s.arm;
    return rest + (play - rest) * s.drop;
  }

  Offset stylus(double a) => pivot + Offset(cos(a), sin(a)) * armLen;
}

/// Walnut plinth, platter, record, tone arm. Drag the record to scratch,
/// drag the arm to scrub through the song.
class Turntable extends StatefulWidget {
  const Turntable({super.key, required this.sim, required this.recordKey, required this.showRecord});

  final PlayerSim sim;
  final GlobalKey recordKey;
  final bool showRecord;

  @override
  State<Turntable> createState() => _TurntableState();
}

class _TurntableState extends State<Turntable> {
  _Geo? _geo;
  var _mode = 0; // 0 none, 1 scratch, 2 arm
  double? _lastAngle;
  Duration? _lastTime;

  double _angleAt(Offset p) => atan2(p.dy - _geo!.center.dy, p.dx - _geo!.center.dx);

  void _start(DragStartDetails d) {
    final g = _geo!;
    final s = widget.sim;
    final a = g.armAngle(s);
    final tip = g.stylus(a);
    if (_distToSegment(d.localPosition, g.pivot, tip) < 30 && s.needleDown) {
      _mode = 2;
      s.armDragging = true;
      HapticFeedback.selectionClick();
    } else if ((d.localPosition - g.center).distance < g.recordR) {
      _mode = 1;
      s.scratching = true;
      _lastAngle = _angleAt(d.localPosition);
      _lastTime = d.sourceTimeStamp;
    }
  }

  void _update(DragUpdateDetails d) {
    final g = _geo!;
    final s = widget.sim;
    if (_mode == 1) {
      final now = _angleAt(d.localPosition);
      var delta = now - _lastAngle!;
      if (delta > pi) delta -= 2 * pi;
      if (delta < -pi) delta += 2 * pi;
      final dt = d.sourceTimeStamp != null && _lastTime != null
          ? (d.sourceTimeStamp! - _lastTime!).inMicroseconds / 1e6
          : 1 / 60;
      s.scratchBy(delta, max(dt, 1 / 120));
      _lastAngle = now;
      _lastTime = d.sourceTimeStamp;
    } else if (_mode == 2) {
      final a = atan2(d.localPosition.dy - g.pivot.dy, d.localPosition.dx - g.pivot.dx);
      s.seek((a - g.outer) / (g.inner - g.outer));
    }
  }

  void _end([Object? _]) {
    final s = widget.sim;
    s
      ..scratching = false
      ..armDragging = false;
    _mode = 0;
  }

  static double _distToSegment(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final t = (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / ab.distanceSquared).clamp(0.0, 1.0);
    return (p - (a + ab * t)).distance;
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.2,
      child: LayoutBuilder(
        builder: (context, box) {
          final g = _geo = _Geo(box.biggest);
          return GestureDetector(
            onPanStart: _start,
            onPanUpdate: _update,
            onPanEnd: _end,
            onPanCancel: _end,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: CustomPaint(painter: _PlinthPainter(g))),
                Positioned(
                  left: g.center.dx - g.recordR,
                  top: g.center.dy - g.recordR,
                  width: g.recordR * 2,
                  height: g.recordR * 2,
                  child: SizedBox(
                    key: widget.recordKey,
                    child: Opacity(
                      opacity: widget.showRecord ? 1 : 0,
                      child: ListenableBuilder(
                        listenable: widget.sim,
                        builder: (_, _) => Record(art: widget.sim.album.art, angle: widget.sim.angle),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(painter: _ArmPainter(g, widget.sim)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PlinthPainter extends CustomPainter {
  _PlinthPainter(this.g);

  final _Geo g;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect, const Radius.circular(22));
    canvas.drawRRect(
      rr.shift(const Offset(0, 14)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [V.walnutLight, V.walnut, V.walnutDark],
        ).createShader(rect),
    );
    // Wood grain.
    canvas.save();
    canvas.clipRRect(rr);
    final rnd = Random(3);
    for (var i = 0; i < 46; i++) {
      final y0 = rnd.nextDouble() * size.height;
      final path = Path()..moveTo(0, y0);
      final amp = 2 + rnd.nextDouble() * 6;
      final freq = 0.008 + rnd.nextDouble() * 0.01;
      final ph = rnd.nextDouble() * 6;
      for (var x = 0.0; x <= size.width; x += 6) {
        path.lineTo(x, y0 + sin(x * freq + ph) * amp);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6 + rnd.nextDouble() * 1.4
          ..color = (rnd.nextBool() ? V.walnutDark : V.walnutLight).withValues(alpha: 0.25),
      );
    }
    canvas.restore();
    canvas.drawRRect(
      rr.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.12),
    );

    // Platter.
    canvas.drawCircle(
      g.center,
      g.platterR,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF3A3A3A), Color(0xFF222222)],
        ).createShader(Rect.fromCircle(center: g.center, radius: g.platterR)),
    );
    // Strobe dots on the rim.
    for (var i = 0; i < 90; i++) {
      final a = i / 90 * 2 * pi;
      canvas.drawCircle(
        g.center + Offset(cos(a), sin(a)) * (g.platterR - 3),
        1.1,
        Paint()..color = const Color(0xFF8C8C8C),
      );
    }

    // Arm base and speed knob.
    canvas.drawCircle(
      g.pivot,
      size.height * 0.085,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [Color(0xFFE6E2DA), Color(0xFF8E8A84)],
        ).createShader(Rect.fromCircle(center: g.pivot, radius: size.height * 0.085)),
    );
    final knob = Offset(size.width * 0.86, size.height * 0.84);
    canvas.drawCircle(knob, size.height * 0.05, Paint()..color = const Color(0xFFD9D4CA));
    final tp = TextPainter(
      text: TextSpan(text: '33', style: V.mono(10, color: V.cream, weight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, knob.translate(-tp.width / 2, -size.height * 0.11));
  }

  @override
  bool shouldRepaint(_PlinthPainter old) => old.g.size != g.size;
}

class _ArmPainter extends CustomPainter {
  _ArmPainter(this.g, this.sim) : super(repaint: sim);

  final _Geo g;
  final PlayerSim sim;

  @override
  void paint(Canvas canvas, Size size) {
    final a = g.armAngle(sim);
    final tip = g.stylus(a);
    final lift = (1 - sim.drop) * 8;
    final dir = Offset(cos(a), sin(a));

    // Shadow grows as the arm lifts.
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 + lift);
    canvas.drawLine(g.pivot.translate(4, 6 + lift), tip.translate(4, 6 + lift), shadow);

    // Counterweight behind the pivot.
    final back = g.pivot - dir * size.height * 0.16;
    canvas.drawLine(
      g.pivot,
      back,
      Paint()
        ..color = const Color(0xFFBDB8AF)
        ..strokeWidth = 5,
    );
    canvas.save();
    canvas.translate(back.dx, back.dy);
    canvas.rotate(a);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 22, height: 18), const Radius.circular(4)),
      Paint()..color = const Color(0xFF3A3632),
    );
    canvas.restore();

    // Tube.
    final elbow = g.pivot + dir * g.armLen * 0.82;
    final tube = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5
      ..shader = const LinearGradient(colors: [Color(0xFFF4F1EA), Color(0xFFA7A29A)])
          .createShader(Rect.fromPoints(g.pivot, tip));
    canvas.drawLine(g.pivot, elbow, tube);
    final head = tip + Offset(cos(a + 0.5), sin(a + 0.5)) * 6;
    canvas.drawLine(elbow, head, tube);

    // Headshell.
    canvas.save();
    canvas.translate(head.dx, head.dy);
    canvas.rotate(a + 0.5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-6, -9, 22, 18), const Radius.circular(3)),
      Paint()..color = const Color(0xFF2B2724),
    );
    canvas.drawRect(const Rect.fromLTWH(2, -4, 8, 8), Paint()..color = V.red);
    canvas.restore();

    // Pivot cap.
    canvas.drawCircle(g.pivot, 9, Paint()..color = const Color(0xFF2B2724));
    canvas.drawCircle(g.pivot, 4, Paint()..color = const Color(0xFFBDB8AF));
  }

  @override
  bool shouldRepaint(_ArmPainter old) => true;
}
