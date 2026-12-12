import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../brand_assets.dart';
import '../theme.dart';
import 'line_icons.dart';

/// Bag icon with a small count that bumps when the count goes up.
class BagButton extends StatefulWidget {
  const BagButton({super.key, required this.count});

  final int count;

  @override
  State<BagButton> createState() => _BagButtonState();
}

class _BagButtonState extends State<BagButton>
    with SingleTickerProviderStateMixin {
  late final _bump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  @override
  void didUpdateWidget(BagButton old) {
    super.didUpdateWidget(old);
    if (widget.count > old.count) _bump.forward(from: 0);
  }

  @override
  void dispose() {
    _bump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bump,
      builder: (_, child) => Transform.scale(
        scale: 1 + 0.22 * sin(_bump.value * pi) * (1 - _bump.value),
        child: child,
      ),
      child: SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            const LineIconView(LineIcon.bag),
            Positioned(
              top: 6,
              right: 4,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (c, a) => ScaleTransition(
                  scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack),
                  child: c,
                ),
                child: widget.count == 0
                    ? const SizedBox(key: ValueKey(0))
                    : Container(
                        key: ValueKey(widget.count),
                        width: 16,
                        height: 16,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: F.ink,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${widget.count}',
                          style: F.sans(9, weight: FontWeight.w600, color: F.paper),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Plain icon with a generous tap target.
class RoundIcon extends StatelessWidget {
  const RoundIcon({super.key, required this.icon, this.onTap});

  final LineIcon icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(child: LineIconView(icon, size: 22)),
      ),
    );
  }
}

/// Fades and slides a child up during [begin]..[end] of [animation].
class Reveal extends StatelessWidget {
  const Reveal({
    super.key,
    required this.animation,
    required this.begin,
    required this.end,
    required this.child,
  });

  final Animation<double> animation;
  final double begin;
  final double end;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(
      parent: animation,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: curve,
      child: child,
      builder: (_, child) => Opacity(
        opacity: curve.value,
        child: Transform.translate(
          offset: Offset(0, 20 * (1 - curve.value)),
          child: child,
        ),
      ),
    );
  }
}

/// Wordmark ([brandName]): the logo file if present (see `BrandAssets`),
/// otherwise typed in Didot with tight, overlapping letters.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    if (BrandAssets.hasLogo) {
      return Image.asset(BrandAssets.logo, height: size * 0.78);
    }
    return Text(
      brandName,
      style: F.serif(size, height: 1).copyWith(letterSpacing: -size * 0.09),
    );
  }
}
