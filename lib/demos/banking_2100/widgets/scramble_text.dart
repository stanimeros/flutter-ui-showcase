import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Digits flicker through random values, then lock in left to right.
/// Replays whenever [text] changes.
class ScrambleText extends StatefulWidget {
  const ScrambleText(
    this.text, {
    super.key,
    required this.style,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 1400),
  });

  final String text;
  final TextStyle style;
  final Duration delay;
  final Duration duration;

  @override
  State<ScrambleText> createState() => _ScrambleTextState();
}

class _ScrambleTextState extends State<ScrambleText>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: widget.duration);

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void didUpdateWidget(ScrambleText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  static final _digit = RegExp(r'\d');

  bool _isDigit(String ch) => _digit.hasMatch(ch);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value;
        final frame = (t * 40).floor();
        final chars = widget.text.split('');
        final buf = StringBuffer();
        for (var i = 0; i < chars.length; i++) {
          final lockAt = 0.2 + 0.8 * i / chars.length;
          if (!_isDigit(chars[i]) || t >= lockAt) {
            buf.write(chars[i]);
          } else {
            buf.write(Random(frame * 31 + i).nextInt(10));
          }
        }
        return Text(buf.toString(), style: widget.style);
      },
    );
  }
}
