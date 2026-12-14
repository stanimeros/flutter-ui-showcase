
import 'package:material_ui/material_ui.dart';

enum GarmentType { coat, puffer, hoodie, tee, shirt, slipDress, knitDress }

/// Every garment is drawn on a 100 × 166 canvas (width / height).
const garmentAspect = 100 / 166;

/// Centre of the hanger hook, where it sits on the rail. Garments swing
/// around this point.
const hookPivot = Alignment(0, -1 + 2 * 7 / 166);

/// How far photos (and their hanger bar) sit above the drawn garments, in
/// canvas units: a shorter hook.
const photoLift = -5.0;

/// Fraction of the canvas height above the hook centre.
const hookFraction = 7 / 166;

/// A garment on a wooden hanger with a brass hook, drawn with paths only.
class GarmentPainter extends CustomPainter {
  const GarmentPainter({
    required this.type,
    required this.color,
    this.hanger = true,
  });

  final GarmentType type;
  final Color color;
  final bool hanger;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    _Draw(canvas, color).run(type, hanger);
    canvas.restore();
  }

  @override
  bool shouldRepaint(GarmentPainter old) =>
      old.type != type || old.color != color || old.hanger != hanger;
}

/// Just the hanger, for when a product photo replaces the drawn garment:
/// [front] false draws the wooden bar (behind the photo), true the hook.
class HangerPainter extends CustomPainter {
  const HangerPainter({required this.front});

  final bool front;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    final d = _Draw(canvas, const Color(0xFF000000));
    // Shorter hook than the drawn garments: photos hang closer to the rail.
    front ? d._hook(stemEnd: photoLift + 24) : d._bar(dy: photoLift);
    canvas.restore();
  }

  @override
  bool shouldRepaint(HangerPainter old) => old.front != front;
}

class _Draw {
  _Draw(this.c, this.color);

  final Canvas c;
  final Color color;

  Color shade(double k) => Color.lerp(color, const Color(0xFF000000), k)!;
  Color lift(double k) => Color.lerp(color, const Color(0xFFFFFFFF), k)!;

  Paint stroke(Color col, double w) => Paint()
    ..color = col
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void line(List<Offset> pts, Color col, double w) {
    final p = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final o in pts.skip(1)) {
      p.lineTo(o.dx, o.dy);
    }
    c.drawPath(p, stroke(col, w));
  }

  void curve(Offset a, Offset ctrl, Offset b, Color col, double w) {
    c.drawPath(
      Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy),
      stroke(col, w),
    );
  }

  /// Mirrors a path across the vertical centre line.
  Path mirror(Path p) =>
      p.transform((Matrix4.diagonal3Values(-1, 1, 1)..translateByDouble(-100, 0, 0, 1)).storage);

  void run(GarmentType type, bool hanger) {
    if (type == GarmentType.puffer) return _puffer(hanger);
    final body = switch (type) {
      GarmentType.coat => _coatBody(),
      GarmentType.hoodie => _hoodieBody(),
      GarmentType.tee => _teeBody(),
      GarmentType.shirt => _shirtBody(),
      GarmentType.slipDress => _slipBody(),
      GarmentType.knitDress => _knitBody(),
      GarmentType.puffer => throw StateError('handled above'),
    };
    _shadow(body);
    if (hanger) _bar();
    if (type == GarmentType.hoodie) {
      _cloth(
        Path()
          ..moveTo(33, 30)
          ..cubicTo(27, 5, 73, 5, 67, 30)
          ..close(),
        base: shade(0.18),
      );
    }
    _cloth(body, sheen: type == GarmentType.slipDress ? 0.42 : 0.22);
    switch (type) {
      case GarmentType.coat:
        _coatDetails();
      case GarmentType.hoodie:
        _hoodieDetails();
      case GarmentType.tee:
        _teeDetails();
      case GarmentType.shirt:
        _shirtDetails(body);
      case GarmentType.slipDress:
        _slipDetails();
      case GarmentType.knitDress:
        _knitDetails(body);
      case GarmentType.puffer:
        break;
    }
    if (hanger) _hook();
  }

  // ---------------------------------------------------------------- shared

  void _shadow(Path p) => c.drawPath(
    p.shift(const Offset(1.5, 4)),
    Paint()
      ..color = const Color(0x33000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5),
  );

  /// Fills [p] with the fabric colour plus side light and top/bottom falloff.
  void _cloth(Path p, {Color? base, double sheen = 0.22}) {
    final b = p.getBounds();
    c.drawPath(p, Paint()..color = base ?? color);
    c.drawPath(
      p,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.fromRGBO(255, 255, 255, sheen),
            const Color(0x00FFFFFF),
            const Color(0x00000000),
            const Color(0x40000000),
          ],
          stops: const [0, 0.38, 0.6, 1],
        ).createShader(b),
    );
    c.drawPath(
      p,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x18FFFFFF), Color(0x00000000), Color(0x2A000000)],
        ).createShader(b),
    );
    c.drawPath(p, stroke(shade(0.4).withValues(alpha: 0.6), 0.5));
  }

  /// Square-cut wire: butt ends and mitred corners, to match the sharp,
  /// geometric wordmark.
  Paint wire(double w) => Paint()
    ..color = const Color(0xFF1A1A1A)
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.butt
    ..strokeJoin = StrokeJoin.miter;

  /// Shoulder bar (behind the garment): two straight arms to a sharp peak.
  void _bar({double dy = 0}) {
    final p = Path()
      ..moveTo(15, 34 + dy)
      ..lineTo(50, 22 + dy)
      ..lineTo(85, 34 + dy);
    c.drawPath(p, wire(0.65));
  }

  /// Hook over the rail (rail centre at 50, 7): the stem rises past the
  /// rail, turns once and drops behind it.
  void _hook({double stemEnd = 24}) {
    final p = Path()
      ..moveTo(50, stemEnd)
      ..lineTo(50, 2.5)
      ..lineTo(55, 2.5)
      ..lineTo(55, 9);
    c.drawPath(p, wire(0.6));
  }

  // ------------------------------------------------------------------ coat

  Path _coatBody() => Path()
    ..moveTo(40, 23)
    ..lineTo(19, 30)
    ..quadraticBezierTo(11, 33, 10, 44)
    ..lineTo(8, 124)
    ..lineTo(20, 125)
    ..lineTo(23, 56)
    ..lineTo(22, 152)
    ..quadraticBezierTo(50, 154, 78, 152)
    ..lineTo(77, 56)
    ..lineTo(80, 125)
    ..lineTo(92, 124)
    ..lineTo(90, 44)
    ..quadraticBezierTo(89, 33, 81, 30)
    ..lineTo(60, 23)
    ..quadraticBezierTo(50, 27, 40, 23)
    ..close();

  void _coatDetails() {
    // Knit showing in the V.
    c.drawPath(
      Path()
        ..moveTo(41, 23)
        ..lineTo(50, 55)
        ..lineTo(59, 23)
        ..quadraticBezierTo(50, 27, 41, 23)
        ..close(),
      Paint()..color = shade(0.55),
    );
    final lapel = Path()
      ..moveTo(40, 23)
      ..lineTo(32, 38)
      ..lineTo(36, 41)
      ..lineTo(33, 45)
      ..lineTo(50, 75)
      ..lineTo(50, 57)
      ..lineTo(41, 24)
      ..close();
    _cloth(lapel, base: lift(0.06), sheen: 0.3);
    _cloth(mirror(lapel), base: shade(0.04), sheen: 0.1);
    line(const [Offset(50, 75), Offset(50, 152)], shade(0.35), 0.7);
    for (final y in [86.0, 104.0]) {
      for (final x in [43.0, 57.0]) {
        c.drawCircle(Offset(x, y), 2.3, Paint()..color = shade(0.6));
        c.drawCircle(Offset(x - 0.6, y - 0.6), 0.8, Paint()..color = lift(0.2));
      }
    }
    for (final x in [27.0, 58.0]) {
      final flap = RRect.fromLTRBR(x, 114, x + 15, 119, const Radius.circular(1));
      c.drawRRect(flap, Paint()..color = shade(0.08));
      c.drawRRect(flap, stroke(shade(0.35), 0.5));
    }
    line(const [Offset(8.5, 117), Offset(20.3, 118)], shade(0.3), 0.6);
    line(const [Offset(91.5, 117), Offset(79.7, 118)], shade(0.3), 0.6);
    final fold = Colors.black.withValues(alpha: 0.07);
    curve(const Offset(27, 62), const Offset(30, 100), const Offset(28, 150), fold, 1.2);
    curve(const Offset(73, 62), const Offset(70, 100), const Offset(72, 150), fold, 1.2);
  }

  // ---------------------------------------------------------------- hoodie

  Path _hoodieBody() => Path()
    ..moveTo(38, 24)
    ..lineTo(21, 30)
    ..quadraticBezierTo(10, 33, 9, 46)
    ..lineTo(6, 104)
    ..lineTo(19, 105)
    ..lineTo(23, 54)
    ..lineTo(23, 112)
    ..quadraticBezierTo(50, 114, 77, 112)
    ..lineTo(77, 54)
    ..lineTo(81, 105)
    ..lineTo(94, 104)
    ..lineTo(91, 46)
    ..quadraticBezierTo(90, 33, 79, 30)
    ..lineTo(62, 24)
    ..quadraticBezierTo(50, 28, 38, 24)
    ..close();

  void _hoodieDetails() {
    c.drawPath(
      Path()
        ..moveTo(38, 24)
        ..quadraticBezierTo(50, 44, 62, 24)
        ..quadraticBezierTo(50, 29, 38, 24)
        ..close(),
      Paint()..color = shade(0.5),
    );
    curve(const Offset(38, 24), const Offset(50, 44), const Offset(62, 24), lift(0.08), 1.8);
    final cord = lift(0.6);
    line(const [Offset(45, 33), Offset(44, 57)], cord, 1);
    line(const [Offset(55, 33), Offset(56, 57)], cord, 1);
    c.drawCircle(const Offset(44, 58), 1.2, Paint()..color = lift(0.8));
    c.drawCircle(const Offset(56, 58), 1.2, Paint()..color = lift(0.8));
    final pocket = Path()
      ..moveTo(33, 78)
      ..lineTo(67, 78)
      ..lineTo(71, 98)
      ..lineTo(29, 98)
      ..close();
    c.drawPath(pocket, Paint()..color = Colors.black.withValues(alpha: 0.05));
    c.drawPath(pocket, stroke(shade(0.3), 0.6));
    line(const [Offset(6.4, 98), Offset(18.6, 99)], shade(0.3), 0.6);
    line(const [Offset(93.6, 98), Offset(81.4, 99)], shade(0.3), 0.6);
    curve(const Offset(23, 105), const Offset(50, 107), const Offset(77, 105), shade(0.3), 0.6);
    final fold = Colors.black.withValues(alpha: 0.08);
    curve(const Offset(12, 60), const Offset(14, 76), const Offset(13, 92), fold, 1);
    curve(const Offset(88, 60), const Offset(86, 76), const Offset(87, 92), fold, 1);
  }

  // ------------------------------------------------------------------- tee

  Path _teeBody() => Path()
    ..moveTo(40, 24)
    ..lineTo(21, 30)
    ..quadraticBezierTo(15, 33, 12, 39)
    ..lineTo(4, 52)
    ..lineTo(16, 58)
    ..lineTo(23, 47)
    ..lineTo(22, 108)
    ..quadraticBezierTo(50, 111, 78, 108)
    ..lineTo(77, 47)
    ..lineTo(84, 58)
    ..lineTo(96, 52)
    ..lineTo(88, 39)
    ..quadraticBezierTo(85, 33, 79, 30)
    ..lineTo(60, 24)
    ..quadraticBezierTo(50, 28, 40, 24)
    ..close();

  void _teeDetails() {
    c.drawPath(
      Path()
        ..moveTo(40, 24)
        ..quadraticBezierTo(50, 35, 60, 24)
        ..quadraticBezierTo(50, 28, 40, 24)
        ..close(),
      Paint()..color = shade(0.45),
    );
    curve(const Offset(40, 24), const Offset(50, 35), const Offset(60, 24), shade(0.12), 1.8);
    line(const [Offset(6, 49), Offset(18, 55)], shade(0.25), 0.6);
    line(const [Offset(94, 49), Offset(82, 55)], shade(0.25), 0.6);
    curve(const Offset(22, 104), const Offset(50, 107), const Offset(78, 104), shade(0.25), 0.6);
    final fold = Colors.black.withValues(alpha: 0.08);
    curve(const Offset(24, 50), const Offset(30, 58), const Offset(31, 70), fold, 1);
    curve(const Offset(76, 50), const Offset(70, 58), const Offset(69, 70), fold, 1);
    line(const [Offset(44, 80), Offset(42, 104)], fold, 1);
    line(const [Offset(60, 84), Offset(62, 104)], fold, 1);
  }

  // ----------------------------------------------------------------- shirt

  Path _shirtBody() => Path()
    ..moveTo(40, 23)
    ..lineTo(22, 29)
    ..quadraticBezierTo(13, 32, 12, 44)
    ..lineTo(9, 104)
    ..lineTo(20, 105)
    ..lineTo(24, 52)
    ..lineTo(24, 108)
    ..cubicTo(30, 118, 42, 112, 50, 114)
    ..cubicTo(58, 112, 70, 118, 76, 108)
    ..lineTo(76, 52)
    ..lineTo(80, 105)
    ..lineTo(91, 104)
    ..lineTo(88, 44)
    ..quadraticBezierTo(87, 32, 78, 29)
    ..lineTo(60, 23)
    ..quadraticBezierTo(50, 26, 40, 23)
    ..close();

  void _shirtDetails(Path body) {
    c.save();
    c.clipPath(body);
    final stripe = stroke(Colors.white.withValues(alpha: 0.2), 0.9);
    for (var x = 1.0; x < 100; x += 3.4) {
      c.drawLine(Offset(x, 0), Offset(x, 166), stripe);
    }
    c.restore();
    line(const [Offset(48, 30), Offset(48, 113)], shade(0.18), 0.5);
    line(const [Offset(52, 30), Offset(52, 113)], shade(0.18), 0.5);
    for (var y = 40.0; y < 110; y += 14) {
      c.drawCircle(Offset(50, y), 1.4, Paint()..color = lift(0.75));
      c.drawCircle(Offset(50, y), 1.4, stroke(shade(0.3), 0.3));
    }
    final collar = Path()
      ..moveTo(40, 22)
      ..lineTo(50, 30)
      ..lineTo(42, 37)
      ..lineTo(35, 27)
      ..close();
    _cloth(collar, base: lift(0.15), sheen: 0.1);
    _cloth(mirror(collar), base: lift(0.08), sheen: 0.05);
    final pocket = Path()
      ..moveTo(56, 46)
      ..lineTo(66, 46)
      ..lineTo(66, 57)
      ..lineTo(61, 59)
      ..lineTo(56, 57)
      ..close();
    c.drawPath(pocket, stroke(shade(0.3), 0.6));
    line(const [Offset(9.4, 97), Offset(20.4, 98)], shade(0.3), 0.6);
    line(const [Offset(90.6, 97), Offset(79.6, 98)], shade(0.3), 0.6);
  }

  // ------------------------------------------------------------ slip dress

  Path _slipBody() => Path()
    ..moveTo(34, 50)
    ..quadraticBezierTo(50, 60, 66, 50)
    ..quadraticBezierTo(68, 64, 64, 76)
    ..cubicTo(72, 100, 86, 128, 89, 154)
    ..quadraticBezierTo(50, 162, 11, 154)
    ..cubicTo(14, 128, 28, 100, 36, 76)
    ..quadraticBezierTo(32, 64, 34, 50)
    ..close();

  void _slipDetails() {
    line(const [Offset(37, 27), Offset(35, 51)], shade(0.25), 1.3);
    line(const [Offset(63, 27), Offset(65, 51)], shade(0.25), 1.3);
    curve(const Offset(34, 50), const Offset(50, 60), const Offset(66, 50), lift(0.25), 0.9);
    final fold = Colors.black.withValues(alpha: 0.12);
    final shine = Colors.white.withValues(alpha: 0.16);
    curve(const Offset(44, 78), const Offset(40, 112), const Offset(30, 153), fold, 1.4);
    curve(const Offset(50, 80), const Offset(51, 118), const Offset(50, 158), fold, 1.4);
    curve(const Offset(57, 78), const Offset(62, 112), const Offset(72, 153), fold, 1.4);
    curve(const Offset(46, 78), const Offset(43, 112), const Offset(35, 154), shine, 1.2);
    curve(const Offset(59, 78), const Offset(65, 112), const Offset(77, 152), shine, 1.2);
    curve(const Offset(36, 72), const Offset(50, 80), const Offset(64, 72), fold, 0.8);
  }

  // ------------------------------------------------------------ knit dress

  Path _knitBody() => Path()
    ..moveTo(40, 24)
    ..lineTo(22, 30)
    ..quadraticBezierTo(15, 33, 13, 40)
    ..lineTo(7, 62)
    ..lineTo(18, 65)
    ..lineTo(25, 47)
    ..quadraticBezierTo(24, 64, 29, 82)
    ..quadraticBezierTo(23, 110, 21, 140)
    ..quadraticBezierTo(50, 145, 79, 140)
    ..quadraticBezierTo(77, 110, 71, 82)
    ..quadraticBezierTo(76, 64, 75, 47)
    ..lineTo(82, 65)
    ..lineTo(93, 62)
    ..lineTo(87, 40)
    ..quadraticBezierTo(85, 33, 78, 30)
    ..lineTo(60, 24)
    ..quadraticBezierTo(50, 27, 40, 24)
    ..close();

  void _knitDetails(Path body) {
    c.save();
    c.clipPath(body);
    final rib = stroke(Colors.black.withValues(alpha: 0.1), 0.6);
    for (var x = 8.0; x < 94; x += 2.6) {
      c.drawLine(Offset(x, 20), Offset(x, 150), rib);
    }
    c.restore();
    final neck = Path()
      ..addRRect(RRect.fromLTRBR(39, 14, 61, 27, const Radius.circular(3.5)));
    _cloth(neck, base: shade(0.06));
    for (final y in [17.5, 20.5, 23.5]) {
      line([Offset(40, y), Offset(60, y)], shade(0.3), 0.4);
    }
    line(const [Offset(8, 59), Offset(19, 62)], shade(0.3), 0.6);
    line(const [Offset(92, 59), Offset(81, 62)], shade(0.3), 0.6);
    curve(const Offset(29, 82), const Offset(50, 85), const Offset(71, 82), shade(0.25), 0.5);
    curve(const Offset(22, 135), const Offset(50, 139), const Offset(78, 135), shade(0.25), 0.5);
  }

  // ---------------------------------------------------------------- puffer

  void _puffer(bool hanger) {
    final sleeves = [
      for (var j = 3; j >= 0; j--)
        for (final x in [4.0, 77.0])
          RRect.fromLTRBR(x, 34 + j * 17.0, x + 19, 53.5 + j * 17.0, const Radius.circular(8)),
    ];
    final body = [
      for (var i = 4; i >= 0; i--)
        RRect.fromLTRBR(20, 26 + i * 16.0, 80, 44.5 + i * 16.0, const Radius.circular(9)),
    ];
    final collar = RRect.fromLTRBR(35, 14, 65, 31, const Radius.circular(6));
    final all = Path();
    for (final r in [...sleeves, ...body, collar]) {
      all.addRRect(r);
    }
    _shadow(all);
    if (hanger) _bar();
    for (final r in [...sleeves, ...body, collar]) {
      _pillow(r);
    }
    line(const [Offset(50, 15), Offset(50, 107)], shade(0.6), 0.9);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(51.5, 36), width: 2.6, height: 6),
        const Radius.circular(1),
      ),
      Paint()..color = const Color(0xFFDCD6CC),
    );
    if (hanger) _hook();
  }

  void _pillow(RRect r) {
    final p = Path()..addRRect(r);
    final b = r.outerRect;
    c.drawPath(p, Paint()..color = color);
    c.drawPath(
      p,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x55FFFFFF), Color(0x00FFFFFF), Color(0x4D000000)],
          stops: [0, 0.45, 1],
        ).createShader(b),
    );
    c.drawPath(
      p,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0x2A000000),
            Color(0x00000000),
            Color(0x00000000),
            Color(0x40000000),
          ],
          stops: [0, 0.25, 0.7, 1],
        ).createShader(b),
    );
    c.drawPath(p, stroke(shade(0.4), 0.45));
  }
}
