import 'package:material_ui/material_ui.dart';

/// Hairline rail at height [y]: full width, or a short segment between
/// [left] and [right] with tiny end stops.
class RailPainter extends CustomPainter {
  const RailPainter({required this.y, this.left, this.right, this.rods = true});

  final double y;
  final double? left;
  final double? right;

  /// Kept for call-site compatibility; the minimal rail has no rods.
  final bool rods;

  static const _ink = Color(0xFF111111);

  @override
  void paint(Canvas canvas, Size size) {
    final l = left ?? 0;
    final r = right ?? size.width;
    canvas.drawLine(
      Offset(l, y),
      Offset(r, y),
      Paint()
        ..color = _ink.withValues(alpha: 0.7)
        ..strokeWidth = 1.0,
    );
    if (left != null) {
      final stop = Paint()..color = _ink.withValues(alpha: 0.75);
      canvas.drawRect(Rect.fromCenter(center: Offset(l, y), width: 3, height: 3), stop);
      canvas.drawRect(Rect.fromCenter(center: Offset(r, y), width: 3, height: 3), stop);
    }
  }

  @override
  bool shouldRepaint(RailPainter old) =>
      old.y != y || old.left != left || old.right != right;
}
