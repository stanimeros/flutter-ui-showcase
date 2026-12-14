import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/cover.dart';
import '../widgets/hifi.dart';
import '../widgets/record.dart';

/// The library: records standing in a row in a wooden crate. Swipe sideways
/// to dig, the one in the middle faces you and rises;
/// tap it to pull it out.
class CrateView extends StatelessWidget {
  const CrateView({
    super.key,
    required this.page,
    required this.pull,
    required this.rise,
    required this.sleeveKey,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onOpen,
    required this.onPick,
    required this.onHome,
  });

  /// Index of the front record, fractional while flipping.
  final double page;

  /// 0…1: how far the disc has slid out of the front sleeve.
  final double pull;

  /// 0…1: the selected record lifting all the way out of the crate.
  final double rise;

  final GlobalKey sleeveKey;
  final ValueChanged<double> onDragUpdate;
  final ValueChanged<double> onDragEnd;
  final VoidCallback onOpen;
  final ValueChanged<int> onPick;
  final VoidCallback onHome;

  int get current => page.round().clamp(0, albums.length - 1);

  @override
  Widget build(BuildContext context) {
    final a = albums[current];
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: onHome,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: 'Groove', style: V.serif(30)),
                        TextSpan(text: '  records', style: V.mono(14, color: a.accent)),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${(current + 1).toString().padLeft(2, '0')} / ${albums.length.toString().padLeft(2, '0')}',
                  style: V.mono(14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text('Dig the crate', style: V.serif(46)),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text('swipe to dig · tap to play', style: V.mono(13)),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (d) => onDragUpdate(d.delta.dx),
              onHorizontalDragEnd: (d) => onDragEnd(d.velocity.pixelsPerSecond.dx),
              child: LayoutBuilder(builder: (context, box) => _crate(box.biggest)),
            ),
          ),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, an) => FadeTransition(
              opacity: an,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.2), end: Offset.zero).animate(an),
                child: child,
              ),
            ),
            child: Column(
              key: ValueKey(current),
              children: [
                Text(a.title, textAlign: TextAlign.center, style: V.serif(32)),
                const SizedBox(height: 6),
                Text('${a.artist.toUpperCase()} · ${a.year}', style: V.mono(13, spacing: 2)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: GestureDetector(
              onTap: onOpen,
              child: Container(
                height: 58,
                padding: const EdgeInsets.symmetric(horizontal: 28),
                decoration: BoxDecoration(
                  color: V.cream,
                  borderRadius: BorderRadius.circular(29),
                  boxShadow: [
                    BoxShadow(color: a.accent.withValues(alpha: 0.35), blurRadius: 26, offset: const Offset(0, 8)),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const GlyphIcon(Glyph.play, color: V.ink, size: 22),
                    const SizedBox(width: 8),
                    Text('PLAY RECORD', style: V.mono(16, color: V.ink, weight: FontWeight.w700, spacing: 2)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _crate(Size box) {
    final w = box.width, h = box.height;
    final s = min(w * 0.6, h * 0.72);
    final base = h - 22; // bottom of the records, inside the crate
    final cx = w / 2;
    final panelH = s * 0.3;
    final children = <Widget>[];

    // Back wall of the crate.
    children.add(
      Positioned(
        left: 6,
        right: 6,
        top: base - s * 0.5,
        bottom: 0,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: V.walnutDark,
            borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
          ),
        ),
      ),
    );

    Widget record(int i, double d) {
      final album = albums[i];
      final isFront = i == current;
      return SizedBox(
        key: isFront ? sleeveKey : null,
        width: s,
        height: s,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (isFront && pull > 0)
              Positioned(
                left: s * 0.03,
                top: s * 0.03 - pull * s * 0.55,
                width: s * 0.94,
                height: s * 0.94,
                child: Record(art: album.art, angle: 0),
              ),
            Positioned.fill(child: Sleeve(album: album)),
            if (d.abs() > 0.01)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(color: Colors.black.withValues(alpha: (d.abs() * 0.28).clamp(0, 0.75))),
                ),
              ),
          ],
        ),
      );
    }

    final order = [
      for (var i = 0; i < albums.length; i++)
        if ((i - page).abs() < 4) i,
    ]..sort((a, b) => (b - page).abs().compareTo((a - page).abs()));

    final riseT = Curves.easeOutCubic.transform(rise);
    for (final i in order) {
      final d = i - page;
      final ad = d.abs();
      final isSel = i == current;
      final dx = ad <= 1 ? d * s * 0.6 : d.sign * (s * 0.6 + (ad - 1) * s * 0.18);
      final lift = max(0.0, 1 - ad) * s * 0.16 + (isSel ? riseT * s * 0.34 : 0);
      final scale = (1 - min(ad, 3) * 0.08) * (isSel ? 1 + riseT * 0.06 : 1);
      final sink = isSel ? 0.0 : riseT * s * 0.25;
      children.add(
        Positioned(
          left: cx - s / 2 + dx,
          top: base - s - lift + sink,
          child: Opacity(
            opacity: isSel ? 1 : 1 - riseT,
            child: GestureDetector(
              onTap: () => isSel ? onOpen() : onPick(i),
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0011)
                  ..rotateY(-d.clamp(-1.0, 1.0) * 0.9)
                  ..scaleByDouble(scale, scale, 1, 1),
                child: record(i, d),
              ),
            ),
          ),
        ),
      );
    }

    // Front panel of the crate, in front of everything but the record you pulled.
    final panel = Positioned(
      left: 0,
      right: 0,
      top: h - panelH,
      height: panelH,
      child: Opacity(opacity: 1 - riseT * 0.6, child: _CrateFront()),
    );
    if (riseT > 0.35) {
      children.insert(children.length - 1, panel);
    } else {
      children.add(panel);
    }

    return Stack(clipBehavior: Clip.none, children: children);
  }
}

class _CrateFront extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CratePainter(),
      child: Align(
        alignment: const Alignment(0, 0.55),
        child: Text(
          'GROOVE RECORDS · EST. 1972',
          style: V.mono(10, color: V.cream.withValues(alpha: 0.55), weight: FontWeight.w700, spacing: 2.5),
        ),
      ),
    );
  }
}

class _CratePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect, const Radius.circular(8));
    canvas.drawRRect(
      rr.shift(const Offset(0, 10)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [V.walnutLight, V.walnut],
        ).createShader(rect),
    );
    canvas.save();
    canvas.clipRRect(rr);
    final rnd = Random(8);
    for (var i = 0; i < 18; i++) {
      final y0 = rnd.nextDouble() * size.height;
      final path = Path()..moveTo(0, y0);
      for (var x = 0.0; x <= size.width; x += 6) {
        path.lineTo(x, y0 + sin(x * 0.02 + i) * 2.5);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = V.walnutDark.withValues(alpha: 0.35),
      );
    }
    // Plank seam.
    canvas.drawLine(
      Offset(0, size.height * 0.5),
      Offset(size.width, size.height * 0.5),
      Paint()
        ..color = V.walnutDark.withValues(alpha: 0.6)
        ..strokeWidth = 1.5,
    );
    canvas.restore();
    // Handle slot.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(size.width / 2, size.height * 0.27), width: size.width * 0.26, height: size.height * 0.16),
        Radius.circular(size.height * 0.08),
      ),
      Paint()..color = const Color(0xFF1E0F07),
    );
    canvas.drawRRect(
      rr.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.15),
    );
  }

  @override
  bool shouldRepaint(_CratePainter old) => false;
}
