import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Drag the thumb past 85% to confirm; otherwise it springs back.
class SlideToSend extends StatefulWidget {
  const SlideToSend({
    super.key,
    required this.label,
    required this.enabled,
    required this.onComplete,
  });

  final String label;
  final bool enabled;
  final VoidCallback onComplete;

  @override
  State<SlideToSend> createState() => _SlideToSendState();
}

class _SlideToSendState extends State<SlideToSend>
    with TickerProviderStateMixin {
  late final _shimmer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat();
  late final AnimationController _snap = AnimationController(vsync: this)
    ..addListener(() {
      setState(
        () => _x = _from + (_to - _from) * _curve.transform(_snap.value),
      );
    });

  var _x = 0.0;
  var _from = 0.0;
  var _to = 0.0;
  Curve _curve = Curves.linear;
  var _done = false;

  @override
  void dispose() {
    _shimmer.dispose();
    _snap.dispose();
    super.dispose();
  }

  Future<void> _animateTo(double to, Curve curve, int ms) {
    _from = _x;
    _to = to;
    _curve = curve;
    _snap.duration = Duration(milliseconds: ms);
    return _snap.forward(from: 0);
  }

  void _end() {
    if (_done) return;
    if (_x > 0.85) {
      _done = true;
      HapticFeedback.heavyImpact();
      _animateTo(1, Curves.easeOut, 160).then((_) {
        Future.delayed(const Duration(milliseconds: 220), widget.onComplete);
      });
    } else {
      _animateTo(0, Curves.easeOutBack, 450);
    }
  }

  @override
  Widget build(BuildContext context) {
    const h = 72.0, thumb = 60.0, pad = 6.0;
    return LayoutBuilder(
      builder: (context, c) {
        final travel = c.maxWidth - thumb - pad * 2;
        final x = _x.clamp(0.0, 1.0);
        return AnimatedOpacity(
          opacity: widget.enabled ? 1 : 0.4,
          duration: const Duration(milliseconds: 250),
          child: GestureDetector(
            onHorizontalDragStart: (_) => _snap.stop(),
            onHorizontalDragUpdate: widget.enabled && !_done
                ? (d) => setState(
                    () => _x = (_x + d.delta.dx / travel).clamp(0, 1),
                  )
                : null,
            onHorizontalDragEnd: (_) => _end(),
            child: Container(
              height: h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(h / 2),
                color: Colors.white.withValues(alpha: 0.07),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: thumb + pad * 2 + x * travel,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(h / 2),
                        gradient: LinearGradient(
                          colors: [
                            B.cyan.withValues(alpha: 0.15),
                            B.violet.withValues(alpha: 0.55),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Opacity(
                      opacity: (1 - x * 1.6).clamp(0, 1),
                      child: AnimatedBuilder(
                        animation: _shimmer,
                        builder: (context, child) {
                          final v = _shimmer.value * 3;
                          return ShaderMask(
                            blendMode: BlendMode.srcIn,
                            shaderCallback: (r) => LinearGradient(
                              begin: Alignment(-2 + v, 0),
                              end: Alignment(-1 + v, 0),
                              colors: const [B.dim, Colors.white, B.dim],
                            ).createShader(r),
                            child: child,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: thumb),
                          child: Text(
                            widget.label,
                            style: B.style(17, spacing: 0),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: pad + x * travel,
                    top: pad,
                    child: Container(
                      width: thumb,
                      height: thumb,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [B.cyan, B.violet],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: B.cyan.withValues(alpha: 0.5),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          _done
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                          key: ValueKey(_done),
                          color: B.bg,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
