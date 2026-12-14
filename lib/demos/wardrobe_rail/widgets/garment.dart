import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../brand_assets.dart';
import '../catalog.dart';
import 'garment_painter.dart';

/// A garment on its hanger: the product photo if one was dropped in,
/// otherwise the drawn version. Colour changes cross-fade either way.
class GarmentArt extends StatelessWidget {
  const GarmentArt({
    super.key,
    required this.product,
    required this.colorIndex,
    required this.color,
  });

  final Product product;
  final int colorIndex;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final photo = BrandAssets.product(product.slug, colorIndex);
    if (photo == null) {
      return TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: color),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOut,
        builder: (_, c, _) => CustomPaint(
          painter: GarmentPainter(type: product.type, color: c ?? color),
        ),
      );
    }
    return LayoutBuilder(
      builder: (_, box) => Stack(
        fit: StackFit.expand,
        children: [
          // Shouldered pieces hang over the wooden bar; strappy dresses
          // hang straight from the hook.
          if (product.bar) const CustomPaint(painter: HangerPainter(front: false)),
          Positioned.fill(
            top: box.maxHeight * ((product.bar ? 25 : 21) + photoLift) / 166,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: KeyedSubtree(
                key: ValueKey('${photo.path}#$colorIndex'),
                child: _tinted(
                  Image.asset(
                    photo.path,
                    fit: BoxFit.contain,
                    alignment: Alignment.topCenter,
                  ),
                  // Swatch 0 is the photo as shot; others recolour it.
                  photo.exact || colorIndex == 0 ? null : color,
                ),
              ),
            ),
          ),
          const CustomPaint(painter: HangerPainter(front: true)),
        ],
      ),
    );
  }
}

/// Recolours a photo: luminance times [color], keeping folds and shadows.
Widget _tinted(Widget photo, Color? color) {
  if (color == null) return photo;
  const k = 1.35;
  final r = color.r * k, g = color.g * k, b = color.b * k;
  return ColorFiltered(
    colorFilter: ColorFilter.matrix([
      0.2126 * r, 0.7152 * r, 0.0722 * r, 0, 0,
      0.2126 * g, 0.7152 * g, 0.0722 * g, 0, 0,
      0.2126 * b, 0.7152 * b, 0.0722 * b, 0, 0,
      0, 0, 0, 1, 0,
    ]),
    child: photo,
  );
}

/// [GarmentArt] shared between the rack and the product page with a Hero.
/// In flight it lifts off with a little swing.
class GarmentHero extends StatelessWidget {
  const GarmentHero({
    super.key,
    required this.index,
    required this.colorIndex,
    required this.color,
    required this.width,
  });

  final int index;
  final int colorIndex;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'garment-$index',
      flightShuttleBuilder: _shuttle,
      child: SizedBox(
        width: width,
        height: width / garmentAspect,
        child: GarmentArt(
          product: catalog[index],
          colorIndex: colorIndex,
          color: color,
        ),
      ),
    );
  }

  /// Swings on the way. Always flies the product page's garment (push: the
  /// destination, pop: the source): it has the latest colour, while the rack
  /// below may not have repainted yet.
  static Widget _shuttle(
    BuildContext _,
    Animation<double> a,
    HeroFlightDirection direction,
    BuildContext from,
    BuildContext to,
  ) {
    final product = direction == HeroFlightDirection.push ? to : from;
    final child = (product.widget as Hero).child;
    return AnimatedBuilder(
      animation: a,
      child: child,
      builder: (_, child) => Transform.rotate(
        alignment: hookPivot,
        angle: -0.2 * sin(a.value * pi),
        child: child,
      ),
    );
  }
}
