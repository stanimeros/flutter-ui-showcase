import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/glass.dart';
import '../widgets/slide_to_send.dart';

typedef _Contact = ({String name, Color color});

const _contacts = <_Contact>[
  (name: 'Mira', color: B.magenta),
  (name: 'Kai', color: B.cyan),
  (name: 'Juno', color: B.lime),
  (name: 'Orion', color: B.violet),
  (name: 'Lyra', color: B.amber),
];

/// Pick someone from the orbit, type an amount, slide to send.
class SendScreen extends StatefulWidget {
  const SendScreen({super.key, required this.onBack, required this.onSent});

  final VoidCallback onBack;
  final ValueChanged<double> onSent;

  @override
  State<SendScreen> createState() => _SendScreenState();
}

class _SendScreenState extends State<SendScreen>
    with SingleTickerProviderStateMixin {
  late final _orbit = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 20),
  )..repeat();

  var _selected = 0;
  var _amount = '';
  var _sent = false;

  double get _value => double.tryParse(_amount) ?? 0;

  @override
  void dispose() {
    _orbit.dispose();
    super.dispose();
  }

  void _key(String k) {
    HapticFeedback.selectionClick();
    setState(() {
      if (k == '<') {
        if (_amount.isNotEmpty) {
          _amount = _amount.substring(0, _amount.length - 1);
        }
        return;
      }
      final dot = _amount.indexOf('.');
      if (k == '.' && dot >= 0) return;
      if (dot >= 0 && _amount.length - dot > 2) return;
      if (_amount.replaceAll('.', '').length >= 6) return;
      if (_amount.isEmpty && k == '.') {
        _amount = '0.';
      } else if (_amount == '0' && k != '.') {
        _amount = k;
      } else {
        _amount += k;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        switchInCurve: Curves.easeOutCubic,
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: ScaleTransition(
            scale: Tween(begin: 0.94, end: 1.0).animate(a),
            child: child,
          ),
        ),
        child: _sent
            ? _Success(
                key: const ValueKey('success'),
                amount: _value,
                contact: _contacts[_selected],
                onDone: widget.onBack,
              )
            : _form(),
      ),
    );
  }

  Widget _form() {
    final contact = _contacts[_selected];
    return Padding(
      key: const ValueKey('form'),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        children: [
          Row(
            children: [
              Pressable(
                onTap: widget.onBack,
                child: const Glass(
                  width: 46,
                  height: 46,
                  radius: 23,
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: B.text,
                    size: 18,
                  ),
                ),
              ),
              const Spacer(),
              Text('Send', style: B.style(19)),
              const Spacer(),
              const SizedBox(width: 46),
            ],
          ),
          SizedBox(height: 210, child: _orbitView()),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              'to ${contact.name}',
              key: ValueKey(contact.name),
              style: B.style(
                17,
                color: contact.color,
                weight: FontWeight.w500,
                spacing: 0,
              ),
            ),
          ),
          const SizedBox(height: 6),
          _AmountDisplay(_amount),
          const Spacer(),
          _Keypad(onKey: _key),
          const SizedBox(height: 14),
          SlideToSend(
            label: 'Slide to send',
            enabled: _value > 0,
            onComplete: () {
              widget.onSent(_value);
              setState(() => _sent = true);
            },
          ),
        ],
      ),
    );
  }

  /// Contacts circle the selected one on a tilted ellipse; the ones in front
  /// are bigger and brighter. Tap one to swap it into the center.
  Widget _orbitView() {
    return AnimatedBuilder(
      animation: _orbit,
      builder: (context, _) => LayoutBuilder(
        builder: (context, c) {
          final center = Offset(c.maxWidth / 2, c.maxHeight / 2);
          final others = [
            for (var i = 0; i < _contacts.length; i++)
              if (i != _selected) i,
          ];
          final placed = <(double depth, Widget w)>[];
          for (var k = 0; k < others.length; k++) {
            final a = _orbit.value * 2 * pi + k * 2 * pi / others.length;
            final depth = sin(a); // -1 back … 1 front
            final scale = 0.7 + 0.3 * (depth + 1) / 2;
            const size = 50.0;
            final p = center + Offset(cos(a) * 140, depth * 56);
            final i = others[k];
            placed.add((
              depth,
              Positioned(
                key: ValueKey(i),
                left: p.dx - size / 2,
                top: p.dy - size / 2,
                child: Opacity(
                  opacity: 0.45 + 0.55 * (depth + 1) / 2,
                  child: Transform.scale(
                    scale: scale,
                    child: Pressable(
                      onTap: () => setState(() => _selected = i),
                      child: _Avatar(_contacts[i], size: size),
                    ),
                  ),
                ),
              ),
            ));
          }
          placed.sort((x, y) => x.$1.compareTo(y.$1));
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: CustomPaint(painter: _OrbitRing())),
              for (final (d, w) in placed)
                if (d < 0) w,
              Positioned(
                left: center.dx - 46,
                top: center.dy - 46,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  switchInCurve: Curves.easeOutBack,
                  transitionBuilder: (child, a) => ScaleTransition(
                    scale: a,
                    child: FadeTransition(opacity: a, child: child),
                  ),
                  child: _Avatar(
                    _contacts[_selected],
                    key: ValueKey(_selected),
                    size: 92,
                    glow: true,
                  ),
                ),
              ),
              for (final (d, w) in placed)
                if (d >= 0) w,
            ],
          );
        },
      ),
    );
  }
}

class _OrbitRing extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: 280,
        height: 112,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.12),
    );
  }

  @override
  bool shouldRepaint(_OrbitRing old) => false;
}

class _Avatar extends StatelessWidget {
  const _Avatar(
    this.contact, {
    super.key,
    required this.size,
    this.glow = false,
  });

  final _Contact contact;
  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [contact.color, Color.lerp(contact.color, B.bg, 0.6)!],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.35),
          width: glow ? 2 : 1,
        ),
        boxShadow: [
          if (glow)
            BoxShadow(
              color: contact.color.withValues(alpha: 0.6),
              blurRadius: 40,
            ),
        ],
      ),
      child: Text(
        contact.name[0],
        style: B.style(size * 0.4, color: B.bg, weight: FontWeight.w800),
      ),
    );
  }
}

/// Each digit slides up as it is typed.
class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay(this.amount);

  final String amount;

  @override
  Widget build(BuildContext context) {
    final s = amount.isEmpty ? '0' : amount;
    final style = B.style(
      68,
      weight: FontWeight.w700,
      spacing: -2,
      color: amount.isEmpty ? B.dim : B.text,
    );
    return SizedBox(
      height: 84,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('\$', style: style.copyWith(fontSize: 40, color: B.dim)),
          const SizedBox(width: 4),
          for (var i = 0; i < s.length; i++)
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutBack,
              transitionBuilder: (child, a) => SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.6),
                  end: Offset.zero,
                ).animate(a),
                child: FadeTransition(opacity: a, child: child),
              ),
              child: Text(s[i], key: ValueKey('$i${s[i]}'), style: style),
            ),
        ],
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onKey});

  final ValueChanged<String> onKey;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['.', '0', '<'],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final row in _rows)
          Row(
            children: [
              for (final k in row)
                Expanded(
                  child: Pressable(
                    scale: 0.8,
                    onTap: () => onKey(k),
                    child: SizedBox(
                      height: 60,
                      child: Center(
                        child: k == '<'
                            ? const Icon(
                                Icons.backspace_outlined,
                                color: B.dim,
                                size: 24,
                              )
                            : Text(
                                k,
                                style: B.style(30, weight: FontWeight.w400),
                              ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Success extends StatefulWidget {
  const _Success({
    super.key,
    required this.amount,
    required this.contact,
    required this.onDone,
  });

  final double amount;
  final _Contact contact;
  final VoidCallback onDone;

  @override
  State<_Success> createState() => _SuccessState();
}

class _SuccessState extends State<_Success>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.4, 0.9, curve: Curves.easeOutCubic),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Spacer(flex: 2),
          AnimatedBuilder(
            animation: _c,
            builder: (context, _) => CustomPaint(
              size: const Size.square(220),
              painter: _SuccessPainter(_c.value),
            ),
          ),
          const SizedBox(height: 36),
          AnimatedBuilder(
            animation: text,
            builder: (context, child) => Opacity(
              opacity: text.value,
              child: Transform.translate(
                offset: Offset(0, 24 * (1 - text.value)),
                child: child,
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Sent',
                  style: B.style(17, color: B.dim, weight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                Text(
                  formatMoney(widget.amount),
                  style: B
                      .style(52, weight: FontWeight.w700, spacing: -1.5)
                      .copyWith(
                        shadows: [
                          Shadow(
                            color: B.lime.withValues(alpha: 0.6),
                            blurRadius: 30,
                          ),
                        ],
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'to ${widget.contact.name} · arrived in 0.002 s',
                  style: B.style(
                    16,
                    color: B.dim,
                    weight: FontWeight.w500,
                    spacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(flex: 3),
          Pressable(
            onTap: widget.onDone,
            child: Glass(
              height: 64,
              radius: 32,
              child: Center(child: Text('Done', style: B.style(18))),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Disc pops in, check draws itself, rings and sparks fly out.
class _SuccessPainter extends CustomPainter {
  _SuccessPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final base = size.width * 0.3;

    for (var i = 0; i < 2; i++) {
      final p = ((t - i * 0.12) / 0.7).clamp(0.0, 1.0);
      if (p == 0 || p == 1) continue;
      canvas.drawCircle(
        c,
        base * (1 + p * 1.1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - p)
          ..color = (i == 0 ? B.lime : B.cyan).withValues(alpha: 1 - p),
      );
    }

    final spark = Curves.easeOutCubic.transform((t / 0.8).clamp(0.0, 1.0));
    if (spark > 0 && spark < 1) {
      const n = 14;
      final colors = [B.cyan, B.magenta, B.lime, B.violet];
      for (var i = 0; i < n; i++) {
        final a = i * 2 * pi / n;
        final d = base * (1.1 + spark * 1.3);
        canvas.drawCircle(
          c + Offset(cos(a), sin(a)) * d,
          3.5 * (1 - spark),
          Paint()..color = colors[i % colors.length],
        );
      }
    }

    final pop = Curves.elasticOut.transform((t / 0.55).clamp(0.0, 1.0));
    final r = base * pop;
    if (r > 0) {
      canvas.drawCircle(
        c,
        r * 1.4,
        Paint()
          ..shader = RadialGradient(
            colors: [
              B.lime.withValues(alpha: 0.45),
              B.lime.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: c, radius: r * 1.4)),
      );
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [B.lime, B.cyan],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    final check = Curves.easeOutCubic.transform(
      ((t - 0.3) / 0.35).clamp(0.0, 1.0),
    );
    if (check > 0) {
      final path = Path()
        ..moveTo(c.dx - base * 0.42, c.dy + base * 0.02)
        ..lineTo(c.dx - base * 0.1, c.dy + base * 0.34)
        ..lineTo(c.dx + base * 0.46, c.dy - base * 0.3);
      final metric = path.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * check),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = B.bg,
      );
    }
  }

  @override
  bool shouldRepaint(_SuccessPainter old) => old.t != t;
}
