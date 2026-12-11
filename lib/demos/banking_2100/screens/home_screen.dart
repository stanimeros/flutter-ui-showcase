import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/glass.dart';
import '../widgets/holo_card.dart';
import '../widgets/scramble_text.dart';

/// Dashboard: balance that scrambles in, the holo card, actions, activity.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.balance,
    required this.onLock,
    required this.onSend,
  });

  final double balance;
  final VoidCallback onLock;
  final VoidCallback onSend;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

typedef _Tx = ({
  IconData icon,
  String title,
  String sub,
  double amount,
  Color color,
});

const _activity = <_Tx>[
  (
    icon: Icons.rocket_launch_rounded,
    title: 'Mars Shuttle · 4A',
    sub: 'Travel · 20:41',
    amount: -1290,
    color: B.magenta,
  ),
  (
    icon: Icons.memory_rounded,
    title: 'Neural Labs',
    sub: 'Salary · 09:00',
    amount: 18400,
    color: B.lime,
  ),
  (
    icon: Icons.bolt_rounded,
    title: 'Fusion Grid',
    sub: 'Energy · Yesterday',
    amount: -42.10,
    color: B.cyan,
  ),
  (
    icon: Icons.local_cafe_rounded,
    title: 'Quantum Café',
    sub: 'Food · Yesterday',
    amount: -6.40,
    color: B.amber,
  ),
];

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final _in = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  Animation<double> _interval(double start, double length) => CurvedAnimation(
    parent: _in,
    curve: Interval(
      start,
      (start + length).clamp(0, 1),
      curve: Curves.easeOutCubic,
    ),
  );

  Widget _stagger(int i, Widget child) {
    final a = _interval((0.1 + i * 0.07).clamp(0, 0.7), 0.4);
    return AnimatedBuilder(
      animation: a,
      builder: (context, child) => Opacity(
        opacity: a.value,
        child: Transform.translate(
          offset: Offset(0, 28 * (1 - a.value)),
          child: child,
        ),
      ),
      child: child,
    );
  }

  /// The card swings up from flat, like it is being pulled out of a slot.
  Widget _cardIn(Widget child) {
    final a = CurvedAnimation(
      parent: _in,
      curve: const Interval(0.15, 0.75, curve: Curves.easeOutBack),
    );
    return AnimatedBuilder(
      animation: a,
      builder: (context, child) => Opacity(
        opacity: a.value.clamp(0, 1),
        child: Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0015)
            ..translateByDouble(0, 80 * (1 - a.value), 0, 1)
            ..rotateX(-1.1 * (1 - a.value)),
          child: child,
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _header()),
            const SizedBox(height: 28),
            _stagger(1, _balance()),
            const SizedBox(height: 26),
            _cardIn(const HoloCard()),
            const SizedBox(height: 30),
            _stagger(3, _actions()),
            const SizedBox(height: 30),
            _stagger(
              4,
              Row(
                children: [
                  Text('Activity', style: B.style(20)),
                  const Spacer(),
                  Text(
                    'See all',
                    style: B.style(14, color: B.cyan, weight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < _activity.length; i++)
              _stagger(5 + i, _TxTile(_activity[i])),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [B.cyan, B.violet, B.magenta]),
          ),
          child: Text(
            'AN',
            style: B.style(15, color: B.bg, weight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good evening',
              style: B.style(13, color: B.dim, weight: FontWeight.w500),
            ),
            Text('Alex Nova', style: B.style(18)),
          ],
        ),
        const Spacer(),
        Pressable(
          onTap: () {},
          child: const Glass(
            width: 46,
            height: 46,
            radius: 23,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.notifications_none_rounded, color: B.text, size: 22),
                Positioned(
                  top: 11,
                  right: 12,
                  child: CircleAvatar(radius: 4, backgroundColor: B.magenta),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Pressable(
          onTap: widget.onLock,
          child: const Glass(
            width: 46,
            height: 46,
            radius: 23,
            child: Icon(Icons.lock_outline_rounded, color: B.text, size: 21),
          ),
        ),
      ],
    );
  }

  Widget _balance() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Total balance',
          style: B.style(15, color: B.dim, weight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        ScrambleText(
          formatMoney(widget.balance),
          delay: const Duration(milliseconds: 200),
          style: B
              .style(46, weight: FontWeight.w700, spacing: -1.5)
              .copyWith(
                shadows: [
                  Shadow(color: B.cyan.withValues(alpha: 0.5), blurRadius: 24),
                ],
              ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: B.lime.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.trending_up_rounded, color: B.lime, size: 16),
              const SizedBox(width: 6),
              Text(
                '+12.4% this orbit',
                style: B.style(13, color: B.lime, spacing: 0),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _Action(
          icon: Icons.north_east_rounded,
          label: 'Send',
          onTap: widget.onSend,
        ),
        _Action(icon: Icons.south_west_rounded, label: 'Receive', onTap: () {}),
        _Action(icon: Icons.swap_horiz_rounded, label: 'Swap', onTap: () {}),
        _Action(icon: Icons.grid_view_rounded, label: 'More', onTap: () {}),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Column(
        children: [
          Glass(
            width: 66,
            height: 66,
            radius: 33,
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [B.cyan, B.magenta],
              ).createShader(r),
              child: Icon(icon, size: 28),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: B.style(
              13,
              color: B.dim,
              weight: FontWeight.w500,
              spacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _TxTile extends StatelessWidget {
  const _TxTile(this.tx);

  final _Tx tx;

  @override
  Widget build(BuildContext context) {
    final positive = tx.amount > 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: tx.color.withValues(alpha: 0.14),
              border: Border.all(color: tx.color.withValues(alpha: 0.35)),
            ),
            child: Icon(tx.icon, color: tx.color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.title, style: B.style(16)),
                const SizedBox(height: 2),
                Text(
                  tx.sub,
                  style: B.style(
                    13,
                    color: B.dim,
                    weight: FontWeight.w500,
                    spacing: 0,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${positive ? '+' : '−'}${formatMoney(tx.amount)}',
            style: B.style(16, color: positive ? B.lime : B.text),
          ),
        ],
      ),
    );
  }
}
