import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/line_icon.dart';
import '../widgets/poster.dart';

const _notch = 14.0;
const _tearAt = 0.24;

/// The ticket prints out of a slot; drag the stub down to tear it off.
class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key, required this.booking});

  final Booking booking;

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> with TickerProviderStateMixin {
  late final _print = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );
  late final _back = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  late final _fall = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final _hint = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  var _drag = Offset.zero;
  var _dragAtRelease = Offset.zero;
  var _torn = false;
  var _angleAtTear = 0.0;

  @override
  void initState() {
    super.initState();
    _back.addListener(() {
      setState(() => _drag = _dragAtRelease * (1 - Curves.easeOutBack.transform(_back.value)));
    });
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _print.forward();
    });
  }

  @override
  void dispose() {
    _print.dispose();
    _back.dispose();
    _fall.dispose();
    _hint.dispose();
    super.dispose();
  }

  double get _angle => (_drag.dy / 260 + _drag.dx / 900).clamp(0.0, 0.4);

  void _onDrag(DragUpdateDetails d) {
    if (_torn || !_print.isCompleted) return;
    _back.stop();
    setState(() => _drag += d.delta);
    if (_angle >= _tearAt) {
      HapticFeedback.heavyImpact();
      setState(() {
        _torn = true;
        _angleAtTear = _angle;
      });
      _fall.forward();
    }
  }

  void _onRelease(DragEndDetails _) {
    if (_torn) return;
    _dragAtRelease = _drag;
    _back.forward(from: 0);
  }

  void _restart() => Navigator.of(context).popUntil((r) => r.isFirst);

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final m = b.movie;
    final width = min(MediaQuery.sizeOf(context).width - 48, 360.0);
    return Scaffold(
      backgroundColor: C.bg,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.2),
                  radius: 0.9,
                  colors: [m.accent.withValues(alpha: 0.3), m.accent.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Row(
                    children: [
                      Text('YOUR TICKET', style: C.display(40)),
                      const Spacer(),
                      GestureDetector(
                        onTap: _restart,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0x14FFFFFF),
                            border: Border.all(color: C.faint),
                          ),
                          child: const Center(child: LineIcon(Glyph.close, color: C.text, size: 20)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                // Printer slot.
                Container(
                  width: width + 28,
                  height: 16,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.black,
                    border: Border.all(color: C.faint),
                    boxShadow: [
                      BoxShadow(color: m.accent.withValues(alpha: 0.35), blurRadius: 20),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: width + 8,
                    height: 3,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: m.accent.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                Expanded(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_print, _fall]),
                    builder: (context, _) {
                      final p = Curves.easeOutQuart.transform(_print.value);
                      return ClipRect(
                        clipper: _BelowSlot(open: _print.isCompleted),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: FractionalTranslation(
                            translation: Offset(0, p - 1),
                            child: SizedBox(width: width, child: _ticket(b, width)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          // Shown once the stub is gone.
          Positioned(
            left: 24,
            right: 24,
            bottom: MediaQuery.paddingOf(context).bottom + 20,
            child: IgnorePointer(
              ignoring: !_torn,
              child: AnimatedOpacity(
                opacity: _torn ? 1 : 0,
                duration: const Duration(milliseconds: 500),
                child: AnimatedSlide(
                  offset: _torn ? Offset.zero : const Offset(0, 0.3),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('ENJOY THE SHOW', style: C.display(40)),
                      const SizedBox(height: 4),
                      Text(
                        'Doors open 20 min before ${b.time}',
                        style: C.style(14, weight: FontWeight.w500, color: C.dim, spacing: 0),
                      ),
                      const SizedBox(height: 18),
                      GestureDetector(
                        onTap: _restart,
                        child: Container(
                          height: 60,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: m.accent, width: 1.5),
                          ),
                          child: Text('BOOK ANOTHER FILM', style: C.display(24, color: m.accent, spacing: 1.5)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ticket(Booking b, double width) {
    final m = b.movie;
    final rows = (b.seats.map((s) => s[0]).toSet().toList()..sort()).join(', ');
    final d = b.date;

    final main = ClipPath(
      clipper: _TicketClipper(notchTop: false),
      child: Container(
        color: C.paper,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 150,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Poster(movie: m, radius: 0, showTitle: false),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0x99000000)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    top: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: const Color(0x55000000),
                      ),
                      child: Text(
                        'IMAX · HALL 3',
                        style: C.style(10, weight: FontWeight.w800, spacing: 1.5),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 14,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        m.title.toUpperCase(),
                        style: C.display(40, height: 0.9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
              child: Column(
                children: [
                  Row(
                    children: [
                      _Field('Date', '${weekdays[d.weekday - 1]} ${d.day} ${monthNames[d.month - 1]}'),
                      _Field('Time', b.time),
                      _Field('Hall', '3'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _Field('Row', rows),
                      _Field('Seats', b.seats.map((s) => s.substring(1)).join(', ')),
                      _Field('Total', money(b.total), color: m.accent),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final stub = ClipPath(
      clipper: _TicketClipper(notchTop: true),
      child: Container(
        color: C.paper,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 78,
                  height: 78,
                  child: CustomPaint(painter: _QrPainter(seed: b.seats.join().hashCode ^ m.art)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ADMIT ${b.seats.length}',
                        style: C.display(36, color: C.ink, height: 1),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _code(b),
                        style: C.style(14, weight: FontWeight.w600, color: C.ink.withValues(alpha: 0.6), spacing: 2),
                      ),
                    ],
                  ),
                ),
                AnimatedBuilder(
                  animation: _hint,
                  builder: (_, child) => Opacity(
                    opacity: _drag == Offset.zero && !_torn ? 1 : 0,
                    child: Transform.translate(
                      offset: Offset(0, 6 * Curves.easeInOut.transform(_hint.value)),
                      child: child,
                    ),
                  ),
                  child: Column(
                    children: [
                      LineIcon(Glyph.tearDown, color: m.accent, size: 24, stroke: 2.2),
                      Text('TEAR', style: C.style(10, weight: FontWeight.w800, color: m.accent, spacing: 1.5)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    // The stub hinges on its top-left corner, so it tears from the right.
    final fall = _fall.value;
    final angle = _torn ? _angleAtTear + 1.3 * fall * fall : _angle;
    final stubMoved = Transform.translate(
      offset: _torn ? Offset(40 * fall, 1000 * fall * fall) : Offset(0, _angle * 20),
      child: Transform.rotate(
        angle: angle,
        alignment: Alignment.topLeft,
        child: Stack(
          children: [
            stub,
            Positioned(
              left: _notch + 4,
              right: _notch + 4,
              top: 0,
              child: CustomPaint(size: const Size.fromHeight(2), painter: _DashPainter()),
            ),
          ],
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: _torn ? 1 : 0),
          duration: const Duration(milliseconds: 500),
          builder: (_, t, child) => Transform.scale(
            scale: 1 + 0.04 * sin(t * pi),
            child: child,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: m.accent.withValues(alpha: 0.25),
                  blurRadius: 50,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: main,
          ),
        ),
        GestureDetector(
          onPanUpdate: _onDrag,
          onPanEnd: _onRelease,
          child: stubMoved,
        ),
      ],
    );
  }

  String _code(Booking b) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random(b.seats.join().hashCode ^ b.movie.art);
    return 'LM-${List.generate(5, (_) => chars[r.nextInt(chars.length)]).join()}';
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: C.style(10, weight: FontWeight.w700, color: C.ink.withValues(alpha: 0.45), spacing: 1.4),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: C.style(17, weight: FontWeight.w800, color: color ?? C.ink),
          ),
        ],
      ),
    );
  }
}

/// Hides the ticket above the slot while it prints; lets the stub fall freely after.
class _BelowSlot extends CustomClipper<Rect> {
  _BelowSlot({required this.open});

  final bool open;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-1000, 0, size.width + 1000, open ? size.height + 3000 : size.height);

  @override
  bool shouldReclip(_BelowSlot old) => old.open != open;
}

/// Rounded paper with half-circle notches where the perforation is.
class _TicketClipper extends CustomClipper<Path> {
  _TicketClipper({required this.notchTop});

  final bool notchTop;

  @override
  Path getClip(Size size) {
    const r = Radius.circular(22);
    final rect = Offset.zero & size;
    final body = Path()
      ..addRRect(
        notchTop
            ? RRect.fromRectAndCorners(rect, bottomLeft: r, bottomRight: r)
            : RRect.fromRectAndCorners(rect, topLeft: r, topRight: r),
      );
    final y = notchTop ? 0.0 : size.height;
    final holes = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, y), radius: _notch))
      ..addOval(Rect.fromCircle(center: Offset(size.width, y), radius: _notch));
    return Path.combine(PathOperation.difference, body, holes);
  }

  @override
  bool shouldReclip(_TicketClipper old) => old.notchTop != notchTop;
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = C.ink.withValues(alpha: 0.3)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var x = 0.0; x < size.width; x += 10) {
      canvas.drawLine(Offset(x, 1), Offset(min(x + 4, size.width), 1), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}

class _QrPainter extends CustomPainter {
  _QrPainter({required this.seed});

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    const n = 25;
    final cell = size.width / n;
    final ink = Paint()..color = C.ink;
    final paper = Paint()..color = C.paper;
    final rnd = Random(seed);

    bool inFinder(int x, int y) =>
        (x < 8 && y < 8) || (x >= n - 8 && y < 8) || (x < 8 && y >= n - 8);

    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (inFinder(x, y)) continue;
        if (rnd.nextDouble() < 0.5) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell + 0.3, cell + 0.3), ink);
        }
      }
    }
    for (final o in [Offset.zero, Offset((n - 7) * cell, 0), Offset(0, (n - 7) * cell)]) {
      canvas.drawRect(o & Size(cell * 7, cell * 7), ink);
      canvas.drawRect((o + Offset(cell, cell)) & Size(cell * 5, cell * 5), paper);
      canvas.drawRect((o + Offset(cell * 2, cell * 2)) & Size(cell * 3, cell * 3), ink);
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.seed != seed;
}
