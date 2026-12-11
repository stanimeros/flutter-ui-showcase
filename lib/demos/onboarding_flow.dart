import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Three onboarding pages that advance on their own and loop forever.
/// Background colors blend while swiping, the illustration and the text move
/// at different speeds (parallax), and the page dot stretches into a pill.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _PageData {
  const _PageData(this.title, this.body, this.icon, this.bg, this.accent);
  final String title;
  final String body;
  final IconData icon;
  final Color bg;
  final Color accent;
}

const _pages = [
  _PageData(
    'Plan your day',
    'Everything you need to do,\nin one calm place.',
    Icons.calendar_month_rounded,
    Color(0xFF2B2162),
    Color(0xFF8B7CFF),
  ),
  _PageData(
    'Stay in flow',
    'Focus sessions that adapt\nto how you work.',
    Icons.bolt_rounded,
    Color(0xFF0E3B43),
    Color(0xFF3DDBB8),
  ),
  _PageData(
    'See your progress',
    'Small wins add up.\nWatch them grow.',
    Icons.insights_rounded,
    Color(0xFF4A1530),
    Color(0xFFFF7AA8),
  ),
];

const _hold = Duration(milliseconds: 2200);
const _slide = Duration(milliseconds: 850);

class _OnboardingFlowState extends State<OnboardingFlow>
    with SingleTickerProviderStateMixin {
  // Infinite PageView: page index modulo the number of pages.
  static const _start = 3000;
  final _controller = PageController(initialPage: _start);
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_hold + _slide, (_) => _next());
  }

  void _next() {
    if (!_controller.hasClients) return;
    final page = (_controller.page ?? _start.toDouble()).round();
    _controller.animateToPage(page + 1, duration: _slide, curve: Curves.easeInOutCubic);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _spin.dispose();
    super.dispose();
  }

  double get _page =>
      _controller.hasClients && _controller.position.haveDimensions
          ? _controller.page!
          : _start.toDouble();

  @override
  Widget build(BuildContext context) {
    final n = _pages.length;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final p = _page;
        final from = _pages[p.floor() % n];
        final to = _pages[(p.floor() + 1) % n];
        final t = Curves.easeInOut.transform(p - p.floor());
        final bg = Color.lerp(from.bg, to.bg, t)!;
        final accent = Color.lerp(from.accent, to.accent, t)!;

        return Scaffold(
          backgroundColor: bg,
          body: Stack(
            children: [
              // Soft glow behind the illustration.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.35),
                      radius: 0.9,
                      colors: [accent.withValues(alpha: 0.35), bg.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
              PageView.builder(
                controller: _controller,
                itemBuilder: (context, index) => _PageView(
                  data: _pages[index % n],
                  delta: index - p,
                  spin: _spin,
                ),
              ),
              Positioned(
                left: 32,
                right: 32,
                bottom: 140, // clear of the 9:16 crop and the Reels caption area
                child: Row(
                  children: [
                    _Indicator(page: p, count: n, color: accent),
                    const Spacer(),
                    _NextButton(
                      color: accent,
                      isLast: p.round() % n == n - 1,
                      onTap: _next,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PageView extends StatelessWidget {
  const _PageView({required this.data, required this.delta, required this.spin});

  final _PageData data;

  /// 0 when the page is centered, -1/+1 when it is one page left/right.
  final double delta;
  final Animation<double> spin;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final fade = (1 - delta.abs()).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const Spacer(flex: 3),
          Transform.translate(
            offset: Offset(-delta * w * 0.35, 0),
            child: Transform.scale(
              scale: 0.75 + 0.25 * fade,
              child: _Orb(icon: data.icon, color: data.accent, spin: spin),
            ),
          ),
          const Spacer(flex: 2),
          Transform.translate(
            offset: Offset(delta * w * 0.6, 0),
            child: Opacity(
              opacity: fade,
              child: Text(
                data.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Transform.translate(
            offset: Offset(delta * w * 0.9, 0),
            child: Opacity(
              opacity: fade,
              child: Text(
                data.body,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 18,
                  height: 1.4,
                ),
              ),
            ),
          ),
          const Spacer(flex: 4),
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.icon, required this.color, required this.spin});

  final IconData icon;
  final Color color;
  final Animation<double> spin;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 260,
      child: AnimatedBuilder(
        animation: spin,
        builder: (context, child) => CustomPaint(
          painter: _OrbPainter(color: color, t: spin.value),
          child: child,
        ),
        child: Center(
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, Color.lerp(color, Colors.black, 0.35)!],
              ),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 40),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 56),
          ),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({required this.color, required this.t});

  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    const tau = math.pi * 2;

    // Rings: radius factor, stroke, arc length, speed (negative = reverse).
    const rings = [(0.62, 3.0, 1.6, 1.0), (0.80, 2.0, 2.4, -0.6), (0.97, 1.5, 0.9, 0.35)];
    for (final (k, stroke, sweep, speed) in rings) {
      final rect = Rect.fromCircle(center: c, radius: r * k);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.18);
      canvas.drawCircle(c, r * k, paint);
      final start = t * tau * speed * 3;
      paint
        ..color = color
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: sweep,
          colors: [color.withValues(alpha: 0), color],
          transform: GradientRotation(start),
        ).createShader(rect);
      canvas.drawArc(rect, start, sweep, false, paint);

      // A dot riding the head of the arc.
      final a = start + sweep;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * r * k,
        stroke + 2.5,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_OrbPainter old) => old.t != t || old.color != color;
}

class _Indicator extends StatelessWidget {
  const _Indicator({required this.page, required this.count, required this.color});

  final double page;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Builder(builder: (context) {
            // Circular distance so the last page blends back into the first.
            final raw = (page % count - i).abs();
            final d = math.min(raw, count - raw).clamp(0.0, 1.0);
            final active = 1 - d;
            return Container(
              margin: const EdgeInsets.only(right: 8),
              width: 8 + 24 * active,
              height: 8,
              decoration: BoxDecoration(
                color: Color.lerp(Colors.white24, color, active),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
      ],
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.color, required this.isLast, required this.onTap});

  final Color color;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutBack,
        height: 60,
        width: isLast ? 180 : 60,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 24)],
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: isLast
              ? const Text(
                  'Get started',
                  key: ValueKey('label'),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                )
              : const Icon(Icons.arrow_forward_rounded, key: ValueKey('arrow'), color: Colors.white),
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.center,
            children: [...previous, ?current],
          ),
        ),
      ),
    );
  }
}
