import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../catalog.dart';
import '../theme.dart';
import '../widgets/bits.dart';
import '../widgets/garment.dart';
import '../widgets/garment_painter.dart';
import '../widgets/line_icons.dart';
import '../widgets/rail.dart';

/// Route name shared by the pushed screens, so "continue shopping" can pop
/// back to the rack whether the demo runs full screen or from the gallery.
const subRoute = 'wardrobe-sub';

/// Opens the bag over the current screen.
void openBag(BuildContext context, ShopState shop) {
  HapticFeedback.selectionClick();
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      settings: const RouteSettings(name: subRoute),
      transitionDuration: const Duration(milliseconds: 550),
      reverseTransitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, _, _) => BagScreen(shop: shop),
      transitionsBuilder: (_, a, _, child) {
        final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: c,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(c),
            child: child,
          ),
        );
      },
    ),
  );
}

enum _Stage { bag, paying, done }

/// Bag: lines with quantity steppers (swipe to remove), free-shipping meter,
/// animated totals, checkout → processing → order confirmed.
class BagScreen extends StatefulWidget {
  const BagScreen({super.key, required this.shop});

  final ShopState shop;

  @override
  State<BagScreen> createState() => _BagScreenState();
}

class _BagScreenState extends State<BagScreen> with TickerProviderStateMixin {
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..forward();
  late final _pay = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  var _stage = _Stage.bag;
  List<BagLine> _bought = [];
  var _order = '';

  ShopState get shop => widget.shop;

  @override
  void initState() {
    super.initState();
    shop.addListener(_changed);
  }

  @override
  void dispose() {
    shop.removeListener(_changed);
    _intro.dispose();
    _pay.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  Future<void> _checkout() async {
    if (_stage != _Stage.bag || shop.lines.isEmpty) return;
    HapticFeedback.mediumImpact();
    setState(() => _stage = _Stage.paying);
    await _pay.forward(from: 0);
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    _bought = List.of(shop.lines);
    _order = 'Nº ${100000 + Random().nextInt(899999)}';
    shop.clearBag();
    setState(() => _stage = _Stage.done);
  }

  void _continue() {
    HapticFeedback.selectionClick();
    Navigator.of(context).popUntil((r) => r.settings.name != subRoute);
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: F.paper,
      body: Padding(
        padding: EdgeInsets.only(top: pad.top + 10, bottom: max(pad.bottom, 16) + 16),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 700),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (c, a) => FadeTransition(opacity: a, child: c),
          child: _stage == _Stage.done
              ? _Confirmed(
                  key: const ValueKey('done'),
                  lines: _bought,
                  order: _order,
                  onContinue: _continue,
                )
              : KeyedSubtree(key: const ValueKey('bag'), child: _bag()),
        ),
      ),
    );
  }

  Widget _bag() {
    final lines = shop.lines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              RoundIcon(
                icon: LineIcon.back,
                onTap: () => Navigator.of(context).pop(),
              ),
              const Spacer(),
              const Wordmark(size: 28),
              const Spacer(),
              const SizedBox(width: 44),
            ],
          ),
        ),
        const SizedBox(height: 26),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Your '),
                    TextSpan(text: 'bag', style: F.serif(46, style: FontStyle.italic)),
                  ],
                ),
                style: F.serif(46),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${shop.bag} ${shop.bag == 1 ? 'ITEM' : 'ITEMS'}',
                  style: F.label(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Expanded(
          child: lines.isEmpty
              ? _empty()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: lines.length,
                  itemBuilder: (_, i) {
                    final line = lines[i];
                    final begin = min(0.1 * i, 0.5);
                    return Reveal(
                      key: ObjectKey(line),
                      animation: _intro,
                      begin: begin,
                      end: begin + 0.5,
                      child: Dismissible(
                        key: ObjectKey(line),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) {
                          HapticFeedback.mediumImpact();
                          shop.setQty(line, 0);
                        },
                        background: Container(
                          color: F.ink,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          child: Text('REMOVE', style: F.label(color: F.paper)),
                        ),
                        child: _LineTile(
                          line: line,
                          onQty: (q) {
                            HapticFeedback.selectionClick();
                            shop.setQty(line, q);
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
        if (lines.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Reveal(
              animation: _intro,
              begin: 0.35,
              end: 0.9,
              child: _summary(),
            ),
          ),
      ],
    );
  }

  Widget _empty() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Your bag is empty.', style: F.serif(26, color: F.dim)),
        const SizedBox(height: 22),
        GestureDetector(
          onTap: _continue,
          child: Text('CONTINUE SHOPPING  →', style: F.label(color: F.ink)),
        ),
      ],
    );
  }

  Widget _summary() {
    const freeFrom = 150.0;
    final progress = (shop.subtotal / freeFrom).clamp(0.0, 1.0);
    final left = freeFrom - shop.subtotal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          left > 0 ? '${euro(left)} AWAY FROM FREE SHIPPING' : 'FREE SHIPPING UNLOCKED',
          style: F.label(color: left > 0 ? F.dim : F.ink),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (_, c) => Stack(
            children: [
              Container(height: 1.5, color: F.line),
              TweenAnimationBuilder<double>(
                tween: Tween(end: progress),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) =>
                    Container(height: 1.5, width: c.maxWidth * v, color: F.ink),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _row('SUBTOTAL', shop.subtotal),
        const SizedBox(height: 8),
        _row('SHIPPING', shop.shipping, free: shop.shipping == 0),
        const SizedBox(height: 14),
        Container(height: 1, color: F.line),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('TOTAL', style: F.label(color: F.ink)),
            const Spacer(),
            _Money(shop.total, style: F.serif(30)),
          ],
        ),
        const SizedBox(height: 18),
        _checkoutButton(),
      ],
    );
  }

  Widget _row(String label, double value, {bool free = false}) {
    return Row(
      children: [
        Text(label, style: F.label()),
        const Spacer(),
        free
            ? Text('FREE', style: F.label(color: F.ink))
            : _Money(value, style: F.sans(15, weight: FontWeight.w300)),
      ],
    );
  }

  Widget _checkoutButton() {
    final label = F.label(size: 12.5, color: F.paper);
    return GestureDetector(
      onTap: _checkout,
      child: Container(
        height: 58,
        color: F.ink,
        child: Stack(
          children: [
            // Processing: a hairline sweeps across the bottom of the button.
            AnimatedBuilder(
              animation: _pay,
              builder: (_, _) => Align(
                alignment: Alignment.bottomLeft,
                child: FractionallySizedBox(
                  widthFactor: Curves.easeInOut.transform(_pay.value),
                  child: Container(height: 2, color: F.paper),
                ),
              ),
            ),
            Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: _stage == _Stage.paying
                    ? Text('PROCESSING', key: const ValueKey('p'), style: label)
                    : Text(
                        'CHECKOUT  ·  ${euro(shop.total)}',
                        key: const ValueKey('c'),
                        style: label,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Money that rolls to its new value.
class _Money extends StatelessWidget {
  const _Money(this.value, {required this.style});

  final double value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => Text(
        euro((v * 100).round() / 100),
        style: style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      ),
    );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({required this.line, required this.onQty});

  final BagLine line;
  final ValueChanged<int> onQty;

  @override
  Widget build(BuildContext context) {
    final p = line.product;
    final (colourName, colour) = line.colour;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        color: F.paper,
        border: Border(bottom: BorderSide(color: F.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 92,
            height: 122,
            color: tint(colour),
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
            child: FittedBox(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 100,
                height: 166,
                child: GarmentArt(product: p, colorIndex: line.colorIndex, color: colour),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: 122,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.category.toUpperCase(), style: F.label()),
                  const SizedBox(height: 6),
                  Text(p.name, maxLines: 2, style: F.serif(19, height: 1.1)),
                  const SizedBox(height: 6),
                  Text('${colourName.toUpperCase()}  ·  ${line.size}', style: F.label()),
                  const Spacer(),
                  Row(
                    children: [
                      _Stepper(qty: line.qty, onQty: onQty),
                      const Spacer(),
                      _Money(line.total, style: F.sans(15, weight: FontWeight.w300)),
                    ],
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

class _Stepper extends StatelessWidget {
  const _Stepper({required this.qty, required this.onQty});

  final int qty;
  final ValueChanged<int> onQty;

  @override
  Widget build(BuildContext context) {
    Widget button(LineIcon icon, int to) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onQty(to),
      child: SizedBox(
        width: 34,
        height: 32,
        child: Center(child: LineIconView(icon, size: 14, stroke: 1.1)),
      ),
    );
    return Container(
      decoration: BoxDecoration(border: Border.all(color: F.line)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(LineIcon.minus, qty - 1),
          SizedBox(
            width: 22,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (c, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0, 0.5), end: Offset.zero).animate(a),
                  child: c,
                ),
              ),
              child: Text(
                '$qty',
                key: ValueKey(qty),
                textAlign: TextAlign.center,
                style: F.sans(13, weight: FontWeight.w500),
              ),
            ),
          ),
          button(LineIcon.plus, qty + 1),
        ],
      ),
    );
  }
}

/// Order confirmed: the pieces drop onto a hairline rail and swing to rest.
class _Confirmed extends StatefulWidget {
  const _Confirmed({
    super.key,
    required this.lines,
    required this.order,
    required this.onContinue,
  });

  final List<BagLine> lines;
  final String order;
  final VoidCallback onContinue;

  @override
  State<_Confirmed> createState() => _ConfirmedState();
}

class _ConfirmedState extends State<_Confirmed> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  String get _arrives {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final d = DateTime.now().add(const Duration(days: 3));
    return '${days[d.weekday - 1]} ${d.day} ${months[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final shown = widget.lines.take(4).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          const Center(child: Wordmark(size: 28)),
          const Spacer(),
          SizedBox(
            height: 210,
            child: LayoutBuilder(
              builder: (_, c) {
                const railY = 12.0;
                final w = min(110.0, (c.maxWidth - 20) / max(shown.length, 1));
                final h = w / garmentAspect;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: RailPainter(y: railY, left: 0, right: c.maxWidth),
                      ),
                    ),
                    Positioned(
                      top: railY - hookFraction * h,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final (i, l) in shown.indexed)
                            AnimatedBuilder(
                              animation: _c,
                              builder: (_, child) {
                                final t = (_c.value * 3.2 - i * 0.18).clamp(0.0, 3.2);
                                final drop = Curves.easeOutCubic.transform((t / 0.45).clamp(0.0, 1.0));
                                final swing = 0.32 * exp(-2.2 * t) * sin(9 * t + i);
                                return Opacity(
                                  opacity: drop,
                                  child: Transform.translate(
                                    offset: Offset(0, -50 * (1 - drop)),
                                    child: Transform.rotate(
                                      alignment: hookPivot,
                                      angle: t == 0 ? 0 : swing,
                                      child: child,
                                    ),
                                  ),
                                );
                              },
                              child: SizedBox(
                                width: w,
                                height: h,
                                child: GarmentArt(
                                  product: l.product,
                                  colorIndex: l.colorIndex,
                                  color: l.colour.$2,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 26),
          Reveal(
            animation: _c,
            begin: 0.12,
            end: 0.35,
            child: Column(
              children: [
                Text('ORDER CONFIRMED', style: F.label(color: F.ink)),
                const SizedBox(height: 14),
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: 'Thank '),
                      TextSpan(text: 'you.', style: F.serif(56, style: FontStyle.italic)),
                    ],
                  ),
                  style: F.serif(56),
                ),
                const SizedBox(height: 18),
                Text(widget.order, style: F.label()),
                const SizedBox(height: 6),
                Text('ARRIVES ${_arrives.toUpperCase()}', style: F.label()),
              ],
            ),
          ),
          const Spacer(),
          Reveal(
            animation: _c,
            begin: 0.22,
            end: 0.45,
            child: GestureDetector(
              onTap: widget.onContinue,
              child: Container(
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(border: Border.all(color: F.ink)),
                child: Text('CONTINUE SHOPPING', style: F.label(size: 12.5, color: F.ink)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
