import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../catalog.dart';
import '../theme.dart';
import '../widgets/bits.dart';
import '../widgets/garment.dart';
import '../widgets/garment_painter.dart';
import '../widgets/line_icons.dart';
import '../widgets/rail.dart';
import 'bag_screen.dart';
import 'product_screen.dart';

/// The shop floor: garments hang on a brass rail. Drag or fling the rail and
/// every hanger swings like a pendulum; tap a piece to open it.
class RackScreen extends StatefulWidget {
  const RackScreen({super.key, required this.shop});

  final ShopState shop;

  @override
  State<RackScreen> createState() => _RackScreenState();
}

class _RackScreenState extends State<RackScreen>
    with SingleTickerProviderStateMixin {
  static const _railY = 34.0;

  final _scroll = ScrollController();
  late final Ticker _ticker;
  final _swing = [
    for (var i = 0; i < catalog.length; i++) _Pendulum(0.88 + 0.12 * (i % 3)),
  ];
  var _slot = 0.0;
  double? _lastPx;
  var _lastVel = 0.0;
  var _lastT = Duration.zero;
  var _time = 0.0;
  var _ready = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    // Repaint on colour picks even while the product page covers the rack
    // (its ticker is paused then), so the garment lands in the right colour.
    widget.shop.addListener(_changed);
    WidgetsBinding.instance.addPostFrameCallback((_) => _intro());
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    widget.shop.removeListener(_changed);
    _ticker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Opening shot: the rail slides in from the far end and settles.
  void _intro() {
    if (!mounted || !_scroll.hasClients) return;
    _scroll.jumpTo(_scroll.position.maxScrollExtent);
    _lastPx = null;
    setState(() => _ready = true);
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 1700),
      curve: Curves.easeOutCubic,
    );
  }

  void _reset() {
    HapticFeedback.mediumImpact();
    widget.shop.reset();
    for (final s in _swing) {
      s.angle = 0;
      s.vel = 0;
    }
    _intro();
  }

  void _tick(Duration elapsed) {
    final dt = ((elapsed - _lastT).inMicroseconds / 1e6).clamp(0.0, 1 / 30);
    _lastT = elapsed;
    _time = elapsed.inMicroseconds / 1e6;
    if (dt == 0) return;
    final px = _scroll.hasClients ? _scroll.position.pixels : 0.0;
    if (_lastPx == null) {
      _lastPx = px;
      _lastVel = 0;
    }
    final vel = (px - _lastPx!) / dt;
    _lastPx = px;
    // Hooks move at -vel on screen. A change in their speed kicks each
    // garment the other way (it lags behind, then swings through).
    final kick = -(vel - _lastVel) / 700;
    _lastVel = vel;
    for (final s in _swing) {
      s.step(dt, kick);
    }
    setState(() {});
  }

  void _goTo(int index) {
    if (!_scroll.hasClients || _slot == 0) return;
    HapticFeedback.selectionClick();
    final from = _scroll.position.pixels / _slot;
    final pages = (index - from).abs();
    _scroll.animateTo(
      index * _slot,
      duration: Duration(milliseconds: 650 + (140 * pages).round()),
      curve: Curves.easeInOutCubic,
    );
  }

  void _open(int i) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: subRoute),
        transitionDuration: const Duration(milliseconds: 750),
        reverseTransitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, _, _) => ProductScreen(shop: widget.shop, index: i),
        transitionsBuilder: (_, a, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = catalog.length;
    final px = _scroll.hasClients ? _scroll.position.pixels : 0.0;
    final page = _slot == 0 ? 0.0 : (px / _slot).clamp(0.0, n - 1.0);
    final center = page.round();
    final i0 = page.floor();
    final i1 = min(i0 + 1, n - 1);
    final tintColor = Color.lerp(
      widget.shop.color(i0),
      widget.shop.color(i1),
      page - i0,
    )!;
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: F.paper,
      // Soft glow in the colour of the piece in the middle of the rail; it
      // blends between neighbours as the rail moves.
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, 0.25),
            radius: 0.95,
            colors: [
              Color.lerp(F.paper, tintColor, 0.34)!,
              Color.lerp(F.paper, tintColor, 0.12)!,
              Color.lerp(F.paper, tintColor, 0.04)!,
            ],
            stops: const [0, 0.55, 1],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(top: pad.top + 18, bottom: pad.bottom + 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _reset,
                      child: const Wordmark(size: 38),
                    ),
                    const Spacer(),
                    const LineIconView(LineIcon.search),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => openBag(context, widget.shop),
                      child: BagButton(count: widget.shop.bag),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('AUTUMN / WINTER', style: F.label()),
                    const SizedBox(height: 12),
                    Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: 'New '),
                          TextSpan(
                            text: 'arrivals',
                            style: F.serif(52, style: FontStyle.italic),
                          ),
                        ],
                      ),
                      style: F.serif(52),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _Chips(
                active: catalog[center].category,
                onTap: (c) => _goTo(catalog.indexWhere((p) => p.category == c)),
              ),
              Expanded(
                child: Opacity(
                  opacity: _ready ? 1 : 0,
                  child: LayoutBuilder(builder: (_, c) => _rack(c, px)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _Info(index: center),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rack(BoxConstraints c, double px) {
    final w = c.maxWidth;
    var canvasW = w * 0.58;
    var canvasH = canvasW / garmentAspect;
    final maxH = (c.maxHeight - 14 - _railY) / (1 - hookFraction);
    if (canvasH > maxH) {
      canvasH = maxH;
      canvasW = canvasH * garmentAspect;
    }
    final slot = canvasW * 0.8;
    _slot = slot;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(painter: const RailPainter(y: _railY)),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: _railY - hookFraction * canvasH,
          height: canvasH,
          child: ListView.builder(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            physics: _SnapPhysics(
              extent: slot,
              parent: const BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.symmetric(horizontal: (w - slot) / 2),
            itemExtent: slot,
            itemCount: catalog.length,
            itemBuilder: (_, i) => _item(i, px, slot, canvasW),
          ),
        ),
      ],
    );
  }

  Widget _item(int i, double px, double slot, double canvasW) {
    final d = ((i * slot - px) / slot).abs().clamp(0.0, 1.0);
    final s = 1 - 0.2 * Curves.easeOut.transform(d);
    final angle = _swing[i].angle + 0.018 * sin(_time * 1.3 + i * 1.9);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _open(i),
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minWidth: canvasW,
        maxWidth: canvasW,
        child: Transform(
          alignment: hookPivot,
          transform: Matrix4.diagonal3Values(s, s, 1)..rotateZ(angle),
          child: GarmentHero(
            index: i,
            colorIndex: widget.shop.colorOf[i],
            color: widget.shop.color(i),
            width: canvasW,
          ),
        ),
      ),
    );
  }
}

/// Damped pendulum for one hanger. [k] varies its natural frequency so the
/// rack doesn't swing in lockstep.
class _Pendulum {
  _Pendulum(this.k);

  final double k;
  var angle = 0.0;
  var vel = 0.0;

  void step(double dt, double kick) {
    vel += kick * k;
    vel += (-38 * k * k * angle - 2.4 * vel) * dt;
    angle += vel * dt;
    if (angle.abs() > 0.5) {
      angle = angle.clamp(-0.5, 0.5);
      vel *= -0.3;
    }
  }
}

/// Snaps a fling to the nearest hanger.
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics({required this.extent, super.parent});

  final double extent;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnapPhysics(extent: extent, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if (position.outOfRange) {
      return super.createBallisticSimulation(position, velocity);
    }
    final free = super.createBallisticSimulation(position, velocity);
    final end = free?.x(double.infinity) ?? position.pixels;
    final target = ((end / extent).round() * extent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final tol = toleranceFor(position);
    if ((target - position.pixels).abs() < tol.distance &&
        velocity.abs() < tol.velocity) {
      return null;
    }
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tol,
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.active, required this.onTap});

  final String active;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          for (final c in categories)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(c),
              child: Padding(
                padding: const EdgeInsets.only(right: 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 260),
                      style: F.label(
                        size: 11.5,
                        color: c == active ? F.ink : F.dim,
                      ),
                      child: Text(c.toUpperCase()),
                    ),
                    const SizedBox(height: 7),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      height: 1.2,
                      width: c == active ? 22 : 0,
                      color: F.ink,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Name and price of the piece in the middle of the rail.
class _Info extends StatelessWidget {
  const _Info({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final p = catalog[index];
    final n = catalog.length;
    return SizedBox(
      height: 86,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 380),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.bottomLeft,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.35),
              end: Offset.zero,
            ).animate(a),
            child: child,
          ),
        ),
        child: Row(
          key: ValueKey(index),
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${'${index + 1}'.padLeft(2, '0')} — ${'$n'.padLeft(2, '0')}',
                    style: F.label(),
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(p.name, maxLines: 1, style: F.serif(30)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(euro(p.price), style: F.sans(17, weight: FontWeight.w300)),
                const SizedBox(height: 8),
                Text('VIEW  →', style: F.label(color: F.ink)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
