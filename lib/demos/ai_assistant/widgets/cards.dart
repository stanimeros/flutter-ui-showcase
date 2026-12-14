import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Runs a 0→1 build-in animation once, when the card first appears.
abstract class _BuildIn<T extends StatefulWidget> extends State<T> with TickerProviderStateMixin {
  Duration get duration => const Duration(milliseconds: 1400);
  late final c = AnimationController(vsync: this, duration: duration)..forward();

  /// [a]…[b] of the build-in, eased.
  double phase(double a, double b, [Curve curve = Curves.easeOutCubic]) =>
      curve.transform(((c.value - a) / (b - a)).clamp(0.0, 1.0));

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }
}

class _Card extends StatelessWidget {
  const _Card({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: H.cardBox(),
    child: child,
  );
}

// ───────────────────────── Weekend ─────────────────────────

class ForecastCard extends StatefulWidget {
  const ForecastCard({super.key});

  @override
  State<ForecastCard> createState() => _ForecastCardState();
}

class _ForecastCardState extends _BuildIn<ForecastCard> {
  static const _days = [('Fri', 27, 19, true), ('Sat', 29, 20, true), ('Sun', 24, 18, false)];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: c,
      builder: (_, _) => _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Athens · this weekend', style: H.body(13, color: H.dim)),
            const SizedBox(height: 14),
            Row(
              children: [
                for (var i = 0; i < _days.length; i++)
                  Expanded(
                    child: Builder(
                      builder: (_) {
                        final (day, hi, lo, sunny) = _days[i];
                        final p = phase(0.1 + i * 0.15, 0.6 + i * 0.15, Curves.easeOutBack);
                        return Opacity(
                          opacity: p.clamp(0, 1),
                          child: Transform.translate(
                            offset: Offset(0, (1 - p) * 14),
                            child: Column(
                              children: [
                                Text(day, style: H.body(13, color: H.dim, weight: FontWeight.w600)),
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: CustomPaint(painter: _WeatherIcon(sunny: sunny, t: c.value)),
                                ),
                                const SizedBox(height: 8),
                                Text('${(hi * p).round()}°', style: H.serif(30)),
                                Text('$lo°', style: H.body(12, color: H.dim)),
                                const SizedBox(height: 8),
                                Container(
                                  width: 6,
                                  height: 44 * p * (hi - 14) / 16,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(3),
                                    gradient: const LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [H.amber, H.pink],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherIcon extends CustomPainter {
  _WeatherIcon({required this.sunny, required this.t});

  final bool sunny;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final sun = Paint()..color = H.amber;
    if (sunny) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(t * 1.2);
      for (var i = 0; i < 8; i++) {
        final a = i * pi / 4;
        canvas.drawLine(
          Offset(cos(a), sin(a)) * 12,
          Offset(cos(a), sin(a)) * 17,
          Paint()
            ..color = H.amber
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round,
        );
      }
      canvas.restore();
      canvas.drawCircle(c, 9, sun);
    } else {
      canvas.drawCircle(c.translate(-5, -4), 8, sun);
      final cloud = Paint()..color = const Color(0xFFD7DBF0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: c.translate(2, 6), width: 30, height: 13), const Radius.circular(7)),
        cloud,
      );
      canvas.drawCircle(c.translate(-2, 1), 8, cloud);
      canvas.drawCircle(c.translate(7, 2), 6, cloud);
    }
  }

  @override
  bool shouldRepaint(_WeatherIcon old) => old.t != t;
}

class PlanCard extends StatefulWidget {
  const PlanCard({super.key});

  @override
  State<PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends _BuildIn<PlanCard> {
  static const _items = [
    ('Sat 09:00', 'Acropolis, before the crowds', H.amber),
    ('Sat 13:30', 'Long lunch in Plaka, in the shade', H.pink),
    ('Sat 19:40', 'Sunset from Lycabettus hill', H.violet),
    ('Sun 11:00', 'Swim at Vouliagmeni lake', H.cyan),
  ];

  @override
  Duration get duration => const Duration(milliseconds: 1800);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: c,
      builder: (_, _) => _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your plan', style: H.body(13, color: H.dim)),
            const SizedBox(height: 12),
            for (var i = 0; i < _items.length; i++)
              Builder(
                builder: (_) {
                  final (time, what, color) = _items[i];
                  final p = phase(i * 0.2, i * 0.2 + 0.35);
                  final line = phase(i * 0.2 + 0.15, i * 0.2 + 0.4);
                  // The connecting line sits behind the row and takes the
                  // row's height from the Stack, so nothing needs intrinsics.
                  return Stack(
                    children: [
                      if (i < _items.length - 1)
                        Positioned(
                          left: 8.25,
                          top: 18,
                          bottom: 0,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: FractionallySizedBox(
                              heightFactor: line,
                              child: Container(width: 1.5, color: H.faint),
                            ),
                          ),
                        ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 18,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Transform.scale(
                                scale: Curves.easeOutBack.transform(p),
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: color,
                                    boxShadow: [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 8)],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Opacity(
                              opacity: p,
                              child: Transform.translate(
                                offset: Offset((1 - p) * 12, 0),
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(time, style: H.body(12, color: color, weight: FontWeight.w700)),
                                      const SizedBox(height: 2),
                                      Text(what, style: H.body(15, weight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Spending ─────────────────────────

class SpendCard extends StatefulWidget {
  const SpendCard({super.key});

  @override
  State<SpendCard> createState() => _SpendCardState();
}

class _SpendCardState extends _BuildIn<SpendCard> {
  static const _cats = [
    ('Shopping', 391.0, H.violet),
    ('Groceries', 312.0, H.cyan),
    ('Dining out', 268.0, H.pink),
    ('Other', 168.0, Color(0xFF8C8AA8)),
    ('Transport', 145.0, H.amber),
  ];

  @override
  Duration get duration => const Duration(milliseconds: 1700);

  @override
  Widget build(BuildContext context) {
    final total = _cats.fold(0.0, (s, e) => s + e.$2);
    return AnimatedBuilder(
      animation: c,
      builder: (_, _) {
        final sweep = phase(0, 0.75, Curves.easeInOutCubic);
        return _Card(
          child: Row(
            children: [
              SizedBox(
                width: 132,
                height: 132,
                child: CustomPaint(
                  painter: _DonutPainter([for (final c in _cats) (c.$2 / total, c.$3)], sweep),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('€${(total * sweep).round()}', style: H.serif(28)),
                        Text('November', style: H.body(11, color: H.dim)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < _cats.length; i++)
                      Opacity(
                        opacity: phase(0.25 + i * 0.1, 0.55 + i * 0.1),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(shape: BoxShape.circle, color: _cats[i].$3),
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(_cats[i].$1, style: H.body(13, color: H.dim))),
                              Text(
                                '€${_cats[i].$2.round()}',
                                style: H.body(13, weight: FontWeight.w700, color: i == 2 ? H.pink : H.text),
                              ),
                              if (i == 2) const Icon(Icons.arrow_upward_rounded, size: 13, color: H.pink),
                            ],
                          ),
                        ),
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

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.parts, this.sweep);

  final List<(double, Color)> parts;
  final double sweep;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 - 8;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: r);
    canvas.drawCircle(
      rect.center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..color = H.faint,
    );
    var start = -pi / 2;
    var left = sweep * 2 * pi;
    for (final (f, color) in parts) {
      final a = min(f * 2 * pi, left);
      if (a <= 0) break;
      canvas.drawArc(
        rect,
        start + 0.03,
        max(0, a - 0.06),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
      start += f * 2 * pi;
      left -= a;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.sweep != sweep;
}

/// "Set a dining budget?" — tap and it turns into a confirmation.
class BudgetCard extends StatefulWidget {
  const BudgetCard({super.key});

  @override
  State<BudgetCard> createState() => _BudgetCardState();
}

class _BudgetCardState extends State<BudgetCard> {
  int _state = 0; // 0 ask, 1 set, 2 dismissed

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: ScaleTransition(scale: Tween(begin: 0.9, end: 1.0).animate(a), child: child),
        ),
        child: switch (_state) {
          0 => _Card(
            key: const ValueKey(0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Set a €200 budget for dining out?', style: H.body(15, weight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text("I'll nudge you when you reach 80%.", style: H.body(13, color: H.dim)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _Pill(
                        label: 'Set it',
                        filled: true,
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          setState(() => _state = 1);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _Pill(label: 'Not now', onTap: () => setState(() => _state = 2))),
                  ],
                ),
              ],
            ),
          ),
          1 => _Card(
            key: const ValueKey(1),
            child: Row(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutBack,
                  builder: (_, v, _) => Transform.scale(
                    scale: v,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: H.green),
                      child: const Icon(Icons.check_rounded, color: H.bg, size: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text('Dining budget set · €200 a month', style: H.body(15, weight: FontWeight.w600))),
              ],
            ),
          ),
          _ => const SizedBox(key: ValueKey(2), width: double.infinity),
        },
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.onTap, this.filled = false});

  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: filled ? H.text : Colors.transparent,
          border: Border.all(color: filled ? H.text : H.faint),
        ),
        child: Text(label, style: H.body(14, weight: FontWeight.w700, color: filled ? H.bg : H.text)),
      ),
    );
  }
}

// ───────────────────────── Sushi ─────────────────────────

class _Place {
  const _Place(this.name, this.rating, this.minutes, this.price, this.at);

  final String name;
  final double rating;
  final int minutes;
  final String price;
  final Offset at; // 0…1 in the map
}

const _places = [
  _Place('Kumo Sushi Bar', 4.8, 6, '€€', Offset(0.74, 0.3)),
  _Place('Tsuki Omakase', 4.6, 9, '€€€', Offset(0.22, 0.24)),
  _Place('Nori & Co.', 4.4, 4, '€', Offset(0.66, 0.72)),
];

/// A drawn map with dropping pins and a route to the selected place, plus a
/// list to pick from and a booking button.
class NearbyCard extends StatefulWidget {
  const NearbyCard({super.key});

  @override
  State<NearbyCard> createState() => _NearbyCardState();
}

class _NearbyCardState extends _BuildIn<NearbyCard> {
  late final _route = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
  var _selected = 0;
  var _booked = false;

  @override
  Duration get duration => const Duration(milliseconds: 1600);

  @override
  void initState() {
    super.initState();
    c.addStatusListener((s) {
      if (s == AnimationStatus.completed) _route.forward();
    });
  }

  @override
  void dispose() {
    _route.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _select(int i) {
    if (i == _selected) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selected = i;
      _booked = false;
    });
    _route.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final place = _places[_selected];
    return AnimatedBuilder(
      animation: Listenable.merge([c, _route, _pulse]),
      builder: (_, _) => _Card(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 170,
                width: double.infinity,
                child: CustomPaint(
                  painter: _MapPainter(
                    build: phase(0, 0.4),
                    pins: [for (var i = 0; i < _places.length; i++) phase(0.35 + i * 0.15, 0.7 + i * 0.15, Curves.bounceOut)],
                    selected: _selected,
                    route: Curves.easeInOutCubic.transform(_route.value),
                    pulse: _pulse.value,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            for (var i = 0; i < _places.length; i++)
              Opacity(
                opacity: phase(0.5 + i * 0.12, 0.8 + i * 0.12),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _select(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: i == _selected ? H.pink.withValues(alpha: 0.14) : Colors.transparent,
                      border: Border.all(color: i == _selected ? H.pink.withValues(alpha: 0.5) : Colors.transparent),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_places[i].name, style: H.body(15, weight: FontWeight.w700)),
                              Text(
                                '${_places[i].minutes} min walk · ${_places[i].price}',
                                style: H.body(12, color: H.dim),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.star_rounded, color: H.amber, size: 16),
                        const SizedBox(width: 3),
                        Text(_places[i].rating.toStringAsFixed(1), style: H.body(14, weight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Opacity(
              opacity: phase(0.8, 1),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  setState(() => _booked = true);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    color: _booked ? H.green : H.text,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      _booked ? 'Booked · ${place.name.split(' ').first}, 20:30, table for 2' : 'Book 20:30 at ${place.name.split(' ').first}',
                      key: ValueKey('$_booked$_selected'),
                      style: H.body(14, weight: FontWeight.w700, color: H.bg),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({
    required this.build,
    required this.pins,
    required this.selected,
    required this.route,
    required this.pulse,
  });

  final double build;
  final List<double> pins;
  final int selected;
  final double route;
  final double pulse;

  static const _me = Offset(0.45, 0.6);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Offset at(Offset f) => Offset(f.dx * w, f.dy * h);
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF15132A));

    // Sea, park.
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.82)
        ..quadraticBezierTo(w * 0.3, h * 0.7, w * 0.55, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF1B3057).withValues(alpha: build),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.34, h * 0.08, w * 0.2, h * 0.28), const Radius.circular(14)),
      Paint()..color = const Color(0xFF1D3A2E).withValues(alpha: build),
    );
    // Streets draw in.
    final street = Paint()
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF2A2748);
    final lines = [
      (Offset(0, h * 0.45), Offset(w, h * 0.5)),
      (Offset(w * 0.6, 0), Offset(w * 0.58, h)),
      (Offset(w * 0.15, 0), Offset(w * 0.3, h)),
      (Offset(0, h * 0.15), Offset(w, h * 0.2)),
      (Offset(w * 0.85, 0), Offset(w * 0.9, h)),
    ];
    for (final (a, b) in lines) {
      canvas.drawLine(a, Offset.lerp(a, b, build)!, street);
    }

    // Route from me to the selected place, along the streets.
    if (route > 0 && pins[selected] >= 1) {
      final target = at(_places[selected].at);
      final me = at(_me);
      final corner = Offset(target.dx, me.dy);
      final path = Path()
        ..moveTo(me.dx, me.dy)
        ..lineTo(corner.dx, corner.dy)
        ..lineTo(target.dx, target.dy);
      final metric = path.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * route),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..shader = const LinearGradient(colors: [H.cyan, H.pink]).createShader(Offset.zero & size),
      );
    }

    // You.
    final me = at(_me);
    canvas.drawCircle(me, 8 + pulse * 14, Paint()..color = H.cyan.withValues(alpha: (1 - pulse) * 0.4 * build));
    canvas.drawCircle(me, 7, Paint()..color = Colors.white.withValues(alpha: build));
    canvas.drawCircle(me, 5, Paint()..color = H.cyan.withValues(alpha: build));

    // Pins drop in.
    for (var i = 0; i < _places.length; i++) {
      final p = pins[i];
      if (p <= 0) continue;
      final tip = at(_places[i].at).translate(0, -(1 - p) * 40);
      final sel = i == selected;
      final color = sel ? H.pink : const Color(0xFFB9B4E0);
      final r = sel ? 11.0 : 8.0;
      final head = tip.translate(0, -r * 1.6);
      canvas.drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(head.dx - r * 0.7, head.dy + r * 0.5)
          ..lineTo(head.dx + r * 0.7, head.dy + r * 0.5)
          ..close(),
        Paint()..color = color.withValues(alpha: p.clamp(0, 1)),
      );
      canvas.drawCircle(head, r, Paint()..color = color.withValues(alpha: p.clamp(0, 1)));
      canvas.drawCircle(head, r * 0.4, Paint()..color = const Color(0xFF15132A));
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => true;
}
