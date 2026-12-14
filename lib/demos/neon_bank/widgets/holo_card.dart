import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Holographic card. Drag to tilt (springs back), tap to flip.
/// The foil and the specular highlight move with the tilt.
class HoloCard extends StatefulWidget {
  const HoloCard({super.key});

  @override
  State<HoloCard> createState() => _HoloCardState();
}

class _HoloCardState extends State<HoloCard> with TickerProviderStateMixin {
  late final _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..repeat();
  late final _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final _release = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// Tilt from dragging, in radians (dx → around Y, dy → around X).
  var _drag = Offset.zero;
  var _releaseFrom = Offset.zero;
  var _front = true;

  @override
  void initState() {
    super.initState();
    _release.addListener(() {
      setState(() {
        final k = Curves.elasticOut.transform(_release.value);
        _drag = _releaseFrom * (1 - k);
      });
    });
  }

  @override
  void dispose() {
    _idle.dispose();
    _flip.dispose();
    _release.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.mediumImpact();
    _front ? _flip.forward() : _flip.reverse();
    _front = !_front;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = w / 1.586;
        return GestureDetector(
          onTap: _toggle,
          onPanStart: (_) => _release.stop(),
          onPanUpdate: (d) => setState(() {
            _drag = Offset(
              (_drag.dx + d.delta.dx / 260).clamp(-0.5, 0.5),
              (_drag.dy + d.delta.dy / 260).clamp(-0.5, 0.5),
            );
          }),
          onPanEnd: (_) {
            _releaseFrom = _drag;
            _release.forward(from: 0);
          },
          child: AnimatedBuilder(
            animation: Listenable.merge([_idle, _flip]),
            builder: (context, _) {
              final t = _idle.value * 2 * pi;
              final ry = _drag.dx + 0.07 * sin(t);
              final rx = -_drag.dy + 0.05 * cos(t);
              final flip = Curves.easeInOutCubic.transform(_flip.value) * pi;
              // Lift the card towards the viewer mid-flip.
              final lift = 1 + 0.08 * sin(flip);
              final tilt = Offset(ry, rx);
              final showBack = flip > pi / 2;
              final face = showBack
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(pi),
                      child: _Shell(tilt: -tilt, child: const _Back()),
                    )
                  : _Shell(tilt: tilt, child: const _Front());
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..scaleByDouble(lift, lift, 1, 1)
                  ..rotateX(rx)
                  ..rotateY(ry + flip),
                child: SizedBox(width: w, height: h, child: face),
              );
            },
          ),
        );
      },
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.tilt, required this.child});

  final Offset tilt;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(26));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: B.violet.withValues(alpha: 0.45),
            blurRadius: 50,
            offset: Offset(-tilt.dx * 60, 24 + tilt.dy * 60),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1C1446),
                    Color(0xFF0B0F24),
                    Color(0xFF06202E),
                  ],
                ),
              ),
            ),
            // Holographic foil, slides across as the card tilts.
            Opacity(
              opacity: 0.5,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-1.6 + tilt.dx * 5, -1 + tilt.dy * 3),
                    end: Alignment(1.6 + tilt.dx * 5, 1 + tilt.dy * 3),
                    tileMode: TileMode.mirror,
                    colors: [
                      Colors.transparent,
                      B.cyan.withValues(alpha: 0.6),
                      B.violet.withValues(alpha: 0.5),
                      B.magenta.withValues(alpha: 0.6),
                      B.lime.withValues(alpha: 0.4),
                      Colors.transparent,
                    ],
                    stops: const [0, 0.28, 0.42, 0.56, 0.7, 1],
                  ),
                ),
              ),
            ),
            CustomPaint(painter: _FoilLines()),
            // Specular highlight that follows the tilt.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-tilt.dx * 5, -tilt.dy * 5),
                  radius: 0.9,
                  colors: [
                    Colors.white.withValues(alpha: 0.3),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _Front extends StatelessWidget {
  const _Front();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'NOVA',
                style: B.style(20, weight: FontWeight.w800, spacing: 5),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: B.cyan.withValues(alpha: 0.6)),
                ),
                child: Text(
                  'QUANTUM',
                  style: B.style(9, color: B.cyan, spacing: 2),
                ),
              ),
              const Spacer(),
              const Icon(Icons.contactless_rounded, color: B.text, size: 30),
            ],
          ),
          const Spacer(),
          const CustomPaint(size: Size(46, 34), painter: _ChipPainter()),
          const SizedBox(height: 16),
          Text(
            '••••  ••••  ••••  2100',
            style: B.style(21, weight: FontWeight.w500, spacing: 2),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text('ALEX NOVA', style: B.style(13, color: B.dim, spacing: 2)),
              const Spacer(),
              Text('EXP 09/34', style: B.style(13, color: B.dim, spacing: 2)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Back extends StatelessWidget {
  const _Back();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 30,
          left: 0,
          right: 0,
          height: 46,
          child: ColoredBox(color: Colors.black.withValues(alpha: 0.85)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 96, 22, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: B.cyan),
                      color: B.cyan.withValues(alpha: 0.12),
                    ),
                    child: Text(
                      'CVV 821',
                      style: B.style(15, color: B.cyan, spacing: 1),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      'Quantum-encrypted · issued 2100\nNova Orbital Bank',
                      style: B.style(
                        11,
                        color: B.dim,
                        weight: FontWeight.w500,
                        spacing: 0.5,
                      ),
                    ),
                  ),
                  const CustomPaint(
                    size: Size(44, 44),
                    painter: _CodePainter(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChipPainter extends CustomPainter {
  const _ChipPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(7),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE8ECFF), Color(0xFF9AA6C8), Color(0xFFDDF8FF)],
        ).createShader(Offset.zero & size),
    );
    final line = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final w = size.width, h = size.height;
    canvas.drawLine(Offset(w * 0.33, 0), Offset(w * 0.33, h), line);
    canvas.drawLine(Offset(w * 0.67, 0), Offset(w * 0.67, h), line);
    canvas.drawLine(Offset(0, h / 2), Offset(w * 0.33, h / 2), line);
    canvas.drawLine(Offset(w * 0.67, h / 2), Offset(w, h / 2), line);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w / 2, h / 2),
          width: w * 0.34,
          height: h * 0.5,
        ),
        const Radius.circular(3),
      ),
      line,
    );
  }

  @override
  bool shouldRepaint(_ChipPainter old) => false;
}

/// Fine diagonal lines that give the foil some texture.
class _FoilLines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 1;
    for (var x = -size.height; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), p);
    }
  }

  @override
  bool shouldRepaint(_FoilLines old) => false;
}

/// A fake 2D code, deterministic so it never flickers.
class _CodePainter extends CustomPainter {
  const _CodePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const n = 9;
    final cell = size.width / n;
    final rnd = Random(2100);
    final p = Paint()..color = B.text;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final corner = (x < 3 && y < 3) || (x > 5 && y < 3) || (x < 3 && y > 5);
        if (corner || rnd.nextBool()) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CodePainter old) => false;
}
