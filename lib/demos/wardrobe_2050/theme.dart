import 'package:material_ui/material_ui.dart';

/// Palette and type for the Wardrobe 2050 concept: paper, ink, hairlines.
/// Didot for display, a light tracked sans for everything else.
abstract final class F {
  static const paper = Color(0xFFF5F3EF);
  static const ink = Color(0xFF111111);
  static const dim = Color(0x8C111111);
  static const line = Color(0x24111111);

  /// Editorial serif (Didot on iOS, with fallbacks elsewhere).
  static TextStyle serif(
    double size, {
    Color color = ink,
    FontStyle style = FontStyle.normal,
    double height = 1,
  }) => TextStyle(
    fontFamily: 'Didot',
    fontFamilyFallback: const ['Bodoni 72', 'Georgia', 'serif'],
    fontSize: size,
    height: height,
    color: color,
    fontStyle: style,
    letterSpacing: -0.3,
    fontWeight: FontWeight.w400,
  );

  /// Small uppercase label: write the text in capitals yourself.
  static TextStyle label({Color color = dim, double size = 10.5}) =>
      sans(size, weight: FontWeight.w500, color: color, spacing: 2.2);

  static TextStyle sans(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = ink,
    double spacing = 0,
  }) => TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: spacing,
  );
}

/// Brand name shown in the wordmark. This concept is an unofficial redesign
/// of Zara, made for a personal showcase video; not affiliated with Inditex.
const brandName = 'ZARA';

/// `4990` → `€4,990`, `29.95` → `€29.95`.
String euro(double v) {
  if (v != v.roundToDouble()) return '€${v.toStringAsFixed(2)}';
  final s = v.round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return '€$buf';
}

/// Muted version of a garment colour, for the product panel and backdrops.
Color tint(Color c, [double k = 0.72]) => Color.lerp(c, F.paper, k)!;
