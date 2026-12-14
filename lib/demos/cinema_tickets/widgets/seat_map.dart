import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Row A is nearest the screen. Seats come in blocks of 2 · 6 · 2.
const seatRows = 'ABCDEFGH';
const seatCols = 10;
const _vipRows = 'GH';

const seatFree = Color(0x33FFFFFF);
const seatTaken = Color(0x0DFFFFFF);

bool isVip(String seat) => _vipRows.contains(seat[0]);
double seatPrice(String seat) => isVip(seat) ? 22 : 14;

int compareSeats(String a, String b) {
  final r = a[0].compareTo(b[0]);
  if (r != 0) return r;
  return int.parse(a.substring(1)).compareTo(int.parse(b.substring(1)));
}

/// The curved screen and the hall. Rows shrink toward the screen and bend
/// around it, so the flat grid reads as a room.
class SeatMap extends StatelessWidget {
  const SeatMap({
    super.key,
    required this.accent,
    required this.taken,
    required this.prevTaken,
    required this.wave,
    required this.selected,
    required this.onTap,
  });

  final Color accent;
  final Set<String> taken;
  final Set<String> prevTaken;

  /// 0→1 while the taken seats ripple from the old showtime to the new one.
  final double wave;
  final List<String> selected;
  final ValueChanged<String> onTap;

  static const _screenH = 64.0;
  static const _labelW = 22.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        const rows = seatRows.length;
        double scaleOf(int r) => 0.78 + 0.22 * r / (rows - 1);
        // Seat size from width (back row is widest) and from height.
        const unitsW = seatCols + 7 * 0.18 + 2 * 0.65;
        final sW = (w - _labelW * 2 - 8) / unitsW;
        var sumK = 0.0;
        for (var r = 0; r < rows; r++) {
          sumK += scaleOf(r);
        }
        final sH = (box.maxHeight - _screenH - 24) / (sumK * 1.2 + 0.5);
        final s = min(sW, sH);

        final children = <Widget>[
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: _screenH + 40,
            child: CustomPaint(painter: _ScreenPainter(accent)),
          ),
        ];

        var y = _screenH + 10;
        for (var r = 0; r < rows; r++) {
          final k = scaleOf(r);
          final sw = s * k;
          final sh = sw * 0.92;
          final gap = s * 0.18 * k;
          final aisle = s * 0.65 * k;
          final rowW = seatCols * sw + 7 * gap + 2 * aisle;
          final x0 = (w - rowW) / 2;
          final bend = s * 0.55 * k;
          final row = seatRows[r];

          var x = x0;
          for (var c = 0; c < seatCols; c++) {
            if (c == 2 || c == 8) {
              x += aisle;
            } else if (c > 0) {
              x += gap;
            }
            final id = '$row${c + 1}';
            final dx = ((x + sw / 2) - w / 2) / (rowW / 2);
            final local = ((wave * 1.8) - (r * 0.07 + (c - 4.5).abs() * 0.05)).clamp(0.0, 1.0);
            final was = prevTaken.contains(id) ? 1.0 : 0.0;
            final now = taken.contains(id) ? 1.0 : 0.0;
            children.add(
              Positioned(
                left: x,
                top: y + bend * dx * dx,
                width: sw,
                height: sh,
                child: _Seat(
                  number: c + 1,
                  vip: _vipRows.contains(row),
                  takenness: was + (now - was) * Curves.easeInOut.transform(local),
                  selected: selected.contains(id),
                  accent: accent,
                  onTap: () => onTap(id),
                ),
              ),
            );
            x += sw;
          }
          final labelY = y + bend * 0.85 + sh / 2 - 8;
          final labelStyle = C.style(12, weight: FontWeight.w600, color: C.dim, spacing: 0);
          children
            ..add(Positioned(
              left: x0 - _labelW,
              top: labelY,
              width: _labelW - 4,
              child: Text(row, textAlign: TextAlign.center, style: labelStyle),
            ))
            ..add(Positioned(
              left: x0 + rowW + 4,
              top: labelY,
              width: _labelW - 4,
              child: Text(row, textAlign: TextAlign.center, style: labelStyle),
            ));
          y += sh + s * 0.28 * k;
          if (r == rows - 3) y += s * 0.3; // walkway before the recliners
        }

        return Stack(clipBehavior: Clip.none, children: children);
      },
    );
  }
}

class _ScreenPainter extends CustomPainter {
  _ScreenPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const top = 18.0;
    const edge = 42.0;
    final arc = Path()
      ..moveTo(w * 0.1, edge)
      ..quadraticBezierTo(w / 2, top - 14, w * 0.9, edge);

    // Light thrown on the hall.
    final beam = Path()
      ..moveTo(w * 0.1, edge)
      ..quadraticBezierTo(w / 2, top - 14, w * 0.9, edge)
      ..lineTo(w * 1.0, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      arc,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.7)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawPath(
      arc,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = Color.lerp(color, Colors.white, 0.5)!,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: 'SCREEN',
        style: C.style(10, weight: FontWeight.w700, color: C.dim, spacing: 5),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((w - tp.width) / 2, edge + 2));
  }

  @override
  bool shouldRepaint(_ScreenPainter old) => old.color != color;
}

class _Seat extends StatefulWidget {
  const _Seat({
    required this.number,
    required this.vip,
    required this.takenness,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final int number;
  final bool vip;
  final double takenness;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  State<_Seat> createState() => _SeatState();
}

class _SeatState extends State<_Seat> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: widget.selected ? 1 : 0,
  );

  static final _pop = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.4), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 1.4, end: 0.9), weight: 30),
    TweenSequenceItem(tween: Tween(begin: 0.9, end: 1), weight: 35),
  ]);

  @override
  void didUpdateWidget(_Seat old) {
    super.didUpdateWidget(old);
    if (widget.selected != old.selected) {
      widget.selected ? _c.forward(from: 0) : _c.reverse();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final t = _c.value;
          final on = Curves.easeOut.transform(t);
          final forward = _c.status == AnimationStatus.forward;
          final scale = forward ? _pop.transform(t) : 0.85 + 0.15 * t;
          return Transform.scale(
            scale: widget.selected || _c.isAnimating ? scale : 1,
            child: CustomPaint(
              painter: _SeatPainter(
                vip: widget.vip,
                takenness: widget.takenness,
                on: on,
                ripple: forward ? t : 0,
                accent: widget.accent,
              ),
              child: Center(
                child: Opacity(
                  opacity: on,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: FittedBox(
                      child: Text(
                        '${widget.number}',
                        style: C.style(11, weight: FontWeight.w800, color: C.ink, spacing: 0),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SeatPainter extends CustomPainter {
  _SeatPainter({
    required this.vip,
    required this.takenness,
    required this.on,
    required this.ripple,
    required this.accent,
  });

  final bool vip;
  final double takenness;
  final double on;
  final double ripple;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final free = vip ? C.gold.withValues(alpha: 0.28) : seatFree;
    var fill = Color.lerp(free, seatTaken, takenness)!;
    fill = Color.lerp(fill, accent, on)!;

    final back = RRect.fromRectAndCorners(
      Rect.fromLTWH(0, 0, w, h * 0.76),
      topLeft: Radius.circular(w * 0.36),
      topRight: Radius.circular(w * 0.36),
      bottomLeft: Radius.circular(w * 0.14),
      bottomRight: Radius.circular(w * 0.14),
    );
    final base = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.1, h * 0.82, w * 0.8, h * 0.18),
      Radius.circular(h * 0.09),
    );

    if (on > 0) {
      canvas.drawRRect(
        back.inflate(2),
        Paint()
          ..color = accent.withValues(alpha: 0.6 * on)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    if (ripple > 0 && ripple < 1) {
      canvas.drawCircle(
        Offset(w / 2, h / 2),
        w * (0.5 + ripple * 1.1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = accent.withValues(alpha: 1 - ripple),
      );
    }
    canvas.drawRRect(back, Paint()..color = fill);
    canvas.drawRRect(base, Paint()..color = fill);
    if (vip && takenness < 1 && on < 1) {
      canvas.drawRRect(
        back.deflate(0.6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = C.gold.withValues(alpha: 0.8 * (1 - takenness) * (1 - on)),
      );
    }
  }

  @override
  bool shouldRepaint(_SeatPainter old) =>
      old.takenness != takenness ||
      old.on != on ||
      old.ripple != ripple ||
      old.accent != accent;
}
