import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'cards.dart';
import 'orb.dart';

class UserBubble extends StatelessWidget {
  const UserBubble({super.key, required this.text, this.animate = true});

  final String text;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: animate ? 0 : 1, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0, 1),
        child: Transform.scale(scale: 0.8 + 0.2 * v, alignment: Alignment.bottomRight, child: child),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(22),
              topRight: Radius.circular(22),
              bottomLeft: Radius.circular(22),
              bottomRight: Radius.circular(6),
            ),
            gradient: LinearGradient(
              colors: [H.violet.withValues(alpha: 0.55), H.pink.withValues(alpha: 0.4)],
            ),
          ),
          child: Text(text, style: H.body(16, weight: FontWeight.w600)),
        ),
      ),
    );
  }
}

enum _Phase { thinking, streaming, cards, done }

/// An answer: "thinking" shimmer, then the text streams in, then the cards
/// build themselves one after another. Reports what the orb should do.
class AiMessage extends StatefulWidget {
  const AiMessage({
    super.key,
    required this.scenario,
    required this.finished,
    required this.onMode,
    required this.onFinished,
  });

  /// Null for an answer to something the demo has no script for.
  final Scenario? scenario;

  /// Already played: show the final state straight away, quietly.
  final bool finished;
  final ValueChanged<OrbMode> onMode;
  final VoidCallback onFinished;

  @override
  State<AiMessage> createState() => _AiMessageState();
}

class _AiMessageState extends State<AiMessage> with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  // Stay alive when scrolled off screen, so cards keep what you tapped.
  @override
  bool get wantKeepAlive => true;

  var _phase = _Phase.thinking;
  var _cards = 0;
  late final _shimmer = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
  late final AnimationController _stream;
  final _timers = <Timer>[];

  String get _text =>
      widget.scenario?.answer ??
      "I'm a demo, so I only know a few tricks. Try asking about your weekend, your spending, or sushi nearby.";

  List<Widget> get _cardWidgets => switch (widget.scenario?.topic) {
    Topic.weekend => const [ForecastCard(), PlanCard()],
    Topic.spending => const [SpendCard(), BudgetCard()],
    Topic.sushi => const [NearbyCard()],
    null => const [],
  };

  @override
  void initState() {
    super.initState();
    _stream = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (_text.length / 55 * 1000).round()),
    )..addListener(() => setState(() {}));
    if (widget.finished) {
      _phase = _Phase.done;
      _cards = _cardWidgets.length;
      _stream.value = 1;
      return;
    }
    widget.onMode(OrbMode.thinking);
    _later(1300, () {
      setState(() => _phase = _Phase.streaming);
      widget.onMode(OrbMode.speaking);
      _stream.forward().whenComplete(_showCards);
    });
  }

  void _later(int ms, VoidCallback f) {
    _timers.add(Timer(Duration(milliseconds: ms), () {
      if (mounted) f();
    }));
  }

  void _showCards() {
    if (!mounted) return;
    final n = _cardWidgets.length;
    setState(() => _phase = n == 0 ? _Phase.done : _Phase.cards);
    for (var i = 0; i < n; i++) {
      _later(250 + i * 700, () => setState(() => _cards = i + 1));
    }
    _later(250 + n * 700, () {
      setState(() => _phase = _Phase.done);
      widget.onFinished();
      widget.onMode(OrbMode.idle);
    });
    if (n == 0) {
      widget.onFinished();
      widget.onMode(OrbMode.idle);
    }
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _shimmer.dispose();
    _stream.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_phase == _Phase.thinking) {
      return Align(
        alignment: Alignment.centerLeft,
        child: AnimatedBuilder(
          animation: _shimmer,
          builder: (_, _) => ShaderMask(
            shaderCallback: (r) => LinearGradient(
              colors: const [H.dim, Colors.white, H.dim],
              stops: const [0.3, 0.5, 0.7],
              transform: _Slide(_shimmer.value),
            ).createShader(r),
            child: Text('Thinking…', style: H.body(17, weight: FontWeight.w600, color: Colors.white)),
          ),
        ),
      );
    }
    final shown = (_text.length * _stream.value).round();
    final streaming = _phase == _Phase.streaming;
    final cards = _cardWidgets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: _text.substring(0, shown)),
              if (streaming) const TextSpan(text: ' ●', style: TextStyle(color: H.cyan, fontSize: 12)),
            ],
          ),
          style: H.body(18, weight: FontWeight.w500, height: 1.45),
        ),
        for (var i = 0; i < _cards; i++)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (_, v, child) => Opacity(
                opacity: v,
                child: Transform.translate(offset: Offset(0, (1 - v) * 24), child: child),
              ),
              child: cards[i],
            ),
          ),
      ],
    );
  }
}

class _Slide extends GradientTransform {
  const _Slide(this.t);

  final double t;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (t * 2 - 1), 0, 0);
}
