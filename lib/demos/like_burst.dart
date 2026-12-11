import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A heart that gets "tapped" every loop: it squashes, pops with an elastic
/// overshoot, throws a ring and a burst of particles, and the like counter
/// rolls up by one. Tapping the screen replays it.
class LikeBurst extends StatefulWidget {
  const LikeBurst({super.key});

  @override
  State<LikeBurst> createState() => _LikeBurstState();
}

const _loop = Duration(milliseconds: 2600);
const _bg = Color(0xFF0D0D12);
const _red = Color(0xFFFF3B6B);
const _baseCount = 1204;

class _LikeBurstState extends State<LikeBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: _loop)
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Progress of [t] inside the [a]..[b] window, 0..1.
  static double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _c.forward(from: 0).whenComplete(_c.repeat),
      child: Scaffold(
        backgroundColor: _bg,
        body: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            // Timeline (fractions of the loop):
            // 0.00-0.08 press (squash), 0.08-0.45 pop, 0.10-0.50 burst,
            // 0.85-1.00 back to unliked.
            final press = _seg(t, 0, 0.08);
            final pop = _seg(t, 0.08, 0.45);
            final burst = _seg(t, 0.10, 0.50);
            final reset = _seg(t, 0.85, 1.0);
            final liked = t >= 0.08 && t < 0.92;

            var scale = 1 - 0.25 * Curves.easeIn.transform(press);
            if (t >= 0.08) scale = 0.75 + 0.25 * Curves.elasticOut.transform(pop);
            if (t >= 0.85) scale = 1 - 0.08 * math.sin(reset * math.pi);
            final fill = liked ? 1 - Curves.easeIn.transform(reset) : 0.0;
            final color = Color.lerp(Colors.white70, _red, fill)!;

            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: 320,
                    child: CustomPaint(
                      painter: _BurstPainter(progress: burst),
                      child: Center(
                        child: Transform.scale(
                          scale: scale,
                          child: Icon(
                            fill > 0.5 ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: color,
                            size: 140,
                            shadows: [
                              Shadow(color: _red.withValues(alpha: 0.6 * fill), blurRadius: 40),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _RollingCount(value: liked ? _baseCount + 1 : _baseCount),
                  const SizedBox(height: 6),
                  Text(
                    'likes',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 18),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.progress});

  final double progress;

  static const _colors = [_red, Color(0xFFFFB347), Color(0xFF8B7CFF), Color(0xFF3DDBB8)];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final c = size.center(Offset.zero);
    final out = Curves.easeOutCubic.transform(progress);

    // Expanding ring that thins out.
    canvas.drawCircle(
      c,
      60 + 80 * out,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14 * (1 - out)
        ..color = _red.withValues(alpha: 1 - out),
    );

    // Two layers of particles, the inner one rotated and shorter.
    const count = 10;
    for (var layer = 0; layer < 2; layer++) {
      for (var i = 0; i < count; i++) {
        final angle = (i / count) * math.pi * 2 + layer * 0.3 - math.pi / 2;
        final dist = (layer == 0 ? 80 : 60) + (layer == 0 ? 75 : 50) * out;
        final radius = (layer == 0 ? 7.0 : 5.0) * (1 - progress);
        canvas.drawCircle(
          c + Offset(math.cos(angle), math.sin(angle)) * dist,
          radius,
          Paint()..color = _colors[(i + layer) % _colors.length],
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.progress != progress;
}

/// Counter whose digits slide up when the value changes.
class _RollingCount extends StatelessWidget {
  const _RollingCount({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    final text = value.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ',',
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < text.length; i++)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, anim) {
              final incoming = child.key == ValueKey('$i${text[i]}');
              return ClipRect(
                child: SlideTransition(
                  position: Tween(
                    begin: Offset(0, incoming ? 1 : -1),
                    end: Offset.zero,
                  ).animate(anim),
                  child: FadeTransition(opacity: anim, child: child),
                ),
              );
            },
            child: Text(
              text[i],
              key: ValueKey('$i${text[i]}'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 44,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
    );
  }
}
