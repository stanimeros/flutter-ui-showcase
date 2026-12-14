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

/// Product page. The garment hangs on its own rail: drag it to swing it.
/// Pick a colour (panel and garment recolour), a size, then add to bag:
/// a copy of the garment flies into the bag icon.
class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.shop, required this.index});

  final ShopState shop;
  final int index;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen>
    with TickerProviderStateMixin {
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final _fly = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  late final Ticker _ticker;
  final _garmentKey = GlobalKey();
  final _bagKey = GlobalKey();
  OverlayEntry? _flyEntry;

  var _angle = 0.0;
  var _vel = 0.0;
  var _dragging = false;
  var _time = 0.0;
  var _lastT = Duration.zero;
  var _size = 2;
  var _added = false;

  Product get _p => catalog[widget.index];
  Color get _color => widget.shop.color(widget.index);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    _intro.forward();
  }

  @override
  void dispose() {
    _flyEntry?.remove();
    _ticker.dispose();
    _intro.dispose();
    _fly.dispose();
    super.dispose();
  }

  void _tick(Duration elapsed) {
    final dt = ((elapsed - _lastT).inMicroseconds / 1e6).clamp(0.0, 1 / 30);
    _lastT = elapsed;
    _time = elapsed.inMicroseconds / 1e6;
    if (!_dragging) {
      _vel += (-30 * _angle - 1.5 * _vel) * dt;
      _angle += _vel * dt;
    }
    setState(() {});
  }

  void _pickColor(int k) {
    final old = widget.shop.colorOf[widget.index];
    if (k == old) return;
    HapticFeedback.selectionClick();
    widget.shop.pick(widget.index, k);
    _vel += (k > old ? -1 : 1) * 1.3;
  }

  void _pickSize(int k) {
    if (k == _size) return;
    HapticFeedback.selectionClick();
    _vel += (k > _size ? -1 : 1) * 0.5;
    setState(() => _size = k);
  }

  void _add() {
    if (_fly.isAnimating) return;
    final g = _garmentKey.currentContext?.findRenderObject() as RenderBox?;
    final b = _bagKey.currentContext?.findRenderObject() as RenderBox?;
    if (g == null || b == null) return;
    HapticFeedback.mediumImpact();
    final from = g.localToGlobal(g.size.center(Offset.zero));
    final to = b.localToGlobal(b.size.center(Offset.zero));
    final size = g.size;
    final product = _p;
    final colorIndex = widget.shop.colorOf[widget.index];
    final color = _color;
    final ctrl = Offset(from.dx + (to.dx - from.dx) * 0.15, min(from.dy, to.dy) - 40);

    _flyEntry?.remove();
    _flyEntry = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: AnimatedBuilder(
          animation: _fly,
          builder: (_, _) {
            final t = _fly.value;
            final e = Curves.easeInOutCubic.transform(t);
            final u = 1 - e;
            final pos = from * (u * u) + ctrl * (2 * u * e) + to * (e * e);
            final s = 1 - 0.9 * Curves.easeInCubic.transform(t);
            final w = size.width * s;
            final h = size.height * s;
            return Stack(
              children: [
                Positioned(
                  left: pos.dx - w / 2,
                  top: pos.dy - h / 2,
                  width: w,
                  height: h,
                  child: Opacity(
                    opacity: t > 0.88 ? (1 - t) / 0.12 : 1,
                    child: Transform.rotate(
                      angle: e * 0.9,
                      child: GarmentArt(
                        product: product,
                        colorIndex: colorIndex,
                        color: color,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
    Overlay.of(context).insert(_flyEntry!);
    setState(() => _added = true);
    _fly.forward(from: 0).whenComplete(() {
      _flyEntry?.remove();
      _flyEntry = null;
      if (!mounted) return;
      widget.shop.add(widget.index, colorIndex, sizes[_size]);
      HapticFeedback.lightImpact();
    });
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _added = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final pad = mq.padding;
    final screen = mq.size;
    final panelH = screen.height * 0.54;
    final railY = pad.top + 86;
    final canvasH = (panelH - 10 - railY) / (1 - hookFraction);
    final canvasW = canvasH * garmentAspect;
    final angle = _angle + 0.02 * sin(_time * 1.25);
    final color = _color;
    final p = _p;

    return Scaffold(
      backgroundColor: F.paper,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: panelH,
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: tint(color)),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
              builder: (_, c, _) => DecoratedBox(
                decoration: BoxDecoration(color: c),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: railY + 40,
            child: Reveal(
              animation: _intro,
              begin: 0.2,
              end: 0.7,
              child: FittedBox(
                child: Text(
                  p.word,
                  style: F.serif(220, color: Colors.white.withValues(alpha: 0.45)),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: panelH,
            child: CustomPaint(
              painter: RailPainter(
                y: railY,
                left: screen.width * 0.14,
                right: screen.width * 0.86,
                rods: false,
              ),
            ),
          ),
          // Drag anywhere on the panel to swing the garment.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: panelH,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (_) => _dragging = true,
              onPanUpdate: (d) => _angle = (_angle - d.delta.dx / 230).clamp(-0.7, 0.7),
              onPanEnd: (d) {
                _dragging = false;
                _vel = (-d.velocity.pixelsPerSecond.dx / 230 * 0.5).clamp(-5.0, 5.0);
              },
            ),
          ),
          Positioned(
            top: railY - hookFraction * canvasH,
            left: (screen.width - canvasW) / 2,
            width: canvasW,
            height: canvasH,
            child: IgnorePointer(
              child: Transform(
                alignment: hookPivot,
                transform: Matrix4.rotationZ(angle),
                child: SizedBox(
                  key: _garmentKey,
                  child: GarmentHero(
                    index: widget.index,
                    colorIndex: widget.shop.colorOf[widget.index],
                    color: color,
                    width: canvasW,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: pad.top + 14,
            left: 20,
            right: 20,
            child: Row(
              children: [
                RoundIcon(
                  icon: LineIcon.back,
                  onTap: () => Navigator.of(context).pop(),
                ),
                const Spacer(),
                const Wordmark(size: 28),
                const Spacer(),
                GestureDetector(
                  onTap: () => openBag(context, widget.shop),
                  child: BagButton(key: _bagKey, count: widget.shop.bag),
                ),
              ],
            ),
          ),
          Positioned(
            top: panelH + 24,
            left: 24,
            right: 24,
            bottom: max(pad.bottom, 16) + 16,
            child: _details(p),
          ),
        ],
      ),
    );
  }

  Widget _details(Product p) {
    final picked = widget.shop.colorOf[widget.index];
    Widget reveal(double begin, Widget child) =>
        Reveal(animation: _intro, begin: begin, end: begin + 0.42, child: child);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        reveal(
          0.25,
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(p.name, maxLines: 1, style: F.serif(30)),
                ),
              ),
              const SizedBox(width: 12),
              Text(euro(p.price), style: F.sans(18, weight: FontWeight.w300)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        reveal(0.3, Text(p.tagline, style: F.sans(14, weight: FontWeight.w300, color: F.dim))),
        const SizedBox(height: 18),
        reveal(
          0.36,
          Row(
            children: [
              Text('COLOUR', style: F.label()),
              const SizedBox(width: 12),
              Text(p.colors[picked].$1.toUpperCase(), style: F.label(color: F.ink)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        reveal(
          0.4,
          Row(
            children: [
              for (final (k, (_, c)) in p.colors.indexed)
                GestureDetector(
                  onTap: () => _pickColor(k),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.only(right: 10),
                    width: 34,
                    height: 34,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: k == picked ? F.ink : Colors.transparent,
                        width: 1,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(color: F.line),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        reveal(
          0.46,
          Text('SIZE', style: F.label()),
        ),
        const SizedBox(height: 10),
        reveal(0.5, _sizePicker()),
        const Spacer(),
        reveal(0.56, _addButton(p)),
      ],
    );
  }

  Widget _sizePicker() {
    return LayoutBuilder(
      builder: (_, c) {
        final cell = c.maxWidth / sizes.length;
        return SizedBox(
          height: 44,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(border: Border.all(color: F.line)),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
                left: _size * cell,
                top: 0,
                bottom: 0,
                width: cell,
                child: DecoratedBox(
                  decoration: const BoxDecoration(color: F.ink),
                ),
              ),
              Row(
                children: [
                  for (final (k, s) in sizes.indexed)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _pickSize(k),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 250),
                            style: F.label(
                              size: 12,
                              color: k == _size ? F.paper : F.ink,
                            ),
                            child: Text(s),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _addButton(Product p) {
    final label = F.label(size: 12.5, color: F.paper);
    return GestureDetector(
      onTap: _add,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
        height: 58,
        color: F.ink,
        alignment: Alignment.center,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          transitionBuilder: (c, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(a),
              child: c,
            ),
          ),
          child: _added
              ? Row(
                  key: const ValueKey('added'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const LineIconView(LineIcon.check, size: 16, color: F.paper),
                    const SizedBox(width: 10),
                    Text('ADDED TO BAG', style: label),
                  ],
                )
              : Row(
                  key: const ValueKey('add'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('ADD TO BAG', style: label),
                    const SizedBox(width: 14),
                    Container(width: 18, height: 1, color: F.paper.withValues(alpha: 0.5)),
                    const SizedBox(width: 14),
                    Text('${euro(p.price)}  ·  ${sizes[_size]}', style: label),
                  ],
                ),
        ),
      ),
    );
  }
}
