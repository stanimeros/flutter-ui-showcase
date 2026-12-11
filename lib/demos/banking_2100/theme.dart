import 'package:material_ui/material_ui.dart';

/// Palette and type for the Banking 2100 concept.
abstract final class B {
  static const bg = Color(0xFF05060A);
  static const cyan = Color(0xFF3DF2FF);
  static const violet = Color(0xFF8B5CFF);
  static const magenta = Color(0xFFFF4FD8);
  static const lime = Color(0xFFB8FF5C);
  static const amber = Color(0xFFFFB84D);
  static const text = Color(0xFFF2F4FF);
  static const dim = Color(0x99F2F4FF);

  static TextStyle style(
    double size, {
    FontWeight weight = FontWeight.w600,
    Color color = text,
    double spacing = -0.3,
  }) => TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: spacing,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// `1234.5` → `$1,234.50`.
String formatMoney(double value) {
  final parts = value.abs().toStringAsFixed(2).split('.');
  final whole = parts[0];
  final buf = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buf.write(',');
    buf.write(whole[i]);
  }
  return '\$$buf.${parts[1]}';
}
