import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Lock screen with a living orb. Hold the orb: a ring fills, then the orb
/// bursts into a flash and [onUnlocked] fires.
class UnlockScreen extends StatefulWidget {
  const UnlockScreen({super.key, required this.onUnlocked});

  final VoidCallback onUnlocked;

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen>
    with TickerProviderStateMixin {
  late final _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();
  late final _hold = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
    reverseDuration: const Duration(milliseconds: 400),
  );
  late final _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  var _done = false;

  @override
  void initState() {
    super.initState();
    _hold.addStatusListener((s) {
      if (s == AnimationStatus.completed && !_done) {
        _done = true;
        HapticFeedback.heavyImpact();
        _burst.forward().whenComplete(widget.onUnlocked);
      }
    });
  }

  @override
  void dispose() {
    _idle.dispose();
    _hold.dispose();
    _burst.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent _) {
    if (_done) return;
    HapticFeedback.selectionClick();
    _hold.forward();
  }

  void _up(PointerEvent _) {
    if (!_done) _hold.reverse();
  }

  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final future = DateTime(2100, now.month, now.day);
    final time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final date =
        '${_days[future.weekday - 1]}, ${future.day} ${_months[future.month - 1]} 2100';

    return AnimatedBuilder(
      animation: Listenable.merge([_idle, _hold, _burst]),
      builder: (context, _) {
        final fade = 1 - Curves.easeOut.transform(_burst.value);
        return SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              Opacity(
                opacity: fade,
                child: Column(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.blur_on_rounded,
                          color: B.cyan,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'NOVA',
                          style: B.style(14, color: B.dim, spacing: 8),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Text(
                      time,
                      style: B.style(92, weight: FontWeight.w200, spacing: -3),
                    ),
                    Text(
                      date,
                      style: B.style(17, color: B.dim, weight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Listener(
                onPointerDown: _down,
                onPointerUp: _up,
                onPointerCancel: _up,
                child: CustomPaint(
                  size: const Size.square(280),
                  painter: _OrbPainter(
                    idle: _idle.value,
                    hold: _hold.value,
                    burst: _burst.value,
                  ),
                ),
              ),
              const Spacer(),
              Opacity(
                opacity: fade * (1 - _hold.value),
                child: Column(
                  children: [
                    const Icon(
                      Icons.fingerprint_rounded,
                      color: B.cyan,
                      size: 34,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Hold the orb to unlock',
                      style: B.style(
                        16,
                        color: B.dim,
                        weight: FontWeight.w500,
                        spacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        );
      },
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({required this.idle, required this.hold, required this.burst});

  final double idle;
  final double hold;
  final double burst;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final t = idle * 2 * pi;
    final h = Curves.easeOut.transform(hold);
    final b = Curves.easeInCubic.transform(burst);
    final breathe = 1 + 0.04 * sin(t * 2) + 0.1 * h;
    final r = size.width * 0.27 * breathe * (1 + b * 4);

    // Outer glow.
    final glowR = r * 2;
    canvas.drawCircle(
      c,
      glowR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(B.violet, B.cyan, h)!.withValues(alpha: 0.5 + 0.3 * h),
            B.violet.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: glowR)),
    );

    // Core: a spinning sweep of the palette, spins faster while held.
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(t + h * pi * 3);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = const SweepGradient(
          colors: [B.cyan, B.violet, B.magenta, B.lime, B.cyan],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.restore();

    // Depth + glassy highlight on top of the core.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          colors: [
            Colors.white.withValues(alpha: 0.8),
            Colors.white.withValues(alpha: 0),
            B.bg.withValues(alpha: 0.55),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    if (burst == 0) {
      // Track, progress ring and orbiting sparks.
      final ringR = size.width * 0.45;
      final ringRect = Rect.fromCircle(center: c, radius: ringR);
      canvas.drawCircle(
        c,
        ringR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white.withValues(alpha: 0.1),
      );
      if (hold > 0) {
        canvas.drawArc(
          ringRect,
          -pi / 2,
          2 * pi * hold,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round
            ..shader = const SweepGradient(
              colors: [B.cyan, B.magenta, B.cyan],
              transform: GradientRotation(-pi / 2),
            ).createShader(ringRect),
        );
      }
      for (var i = 0; i < 3; i++) {
        final a = t * (1 + i * 0.6) + i * 2.1;
        canvas.drawCircle(
          c + Offset(cos(a), sin(a)) * ringR,
          3 - i * 0.6,
          Paint()
            ..color = [B.cyan, B.magenta, B.lime][i]
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
        );
      }
    }

    // Flash that floods the screen on unlock.
    if (burst > 0) {
      canvas.drawCircle(
        c,
        1400 * b,
        Paint()..color = const Color(0xFFE6FDFF).withValues(alpha: b),
      );
    }
  }

  @override
  bool shouldRepaint(_OrbPainter old) =>
      old.idle != idle || old.hold != hold || old.burst != burst;
}
