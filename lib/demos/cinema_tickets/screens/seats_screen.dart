import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/line_icon.dart';
import '../widgets/poster.dart';
import '../widgets/seat_map.dart';
import 'ticket_screen.dart';

const _times = ['14:30', '17:15', '19:45', '22:30'];

enum _Pay { idle, loading, done }

/// Date, showtime and seats in a curved hall. Changing the showtime ripples
/// the taken seats across the hall.
class SeatsScreen extends StatefulWidget {
  const SeatsScreen({super.key, required this.movie});

  final Movie movie;

  @override
  State<SeatsScreen> createState() => _SeatsScreenState();
}

class _SeatsScreenState extends State<SeatsScreen> with SingleTickerProviderStateMixin {
  late final _days = List.generate(7, (i) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + i);
  });
  var _day = 0;
  var _time = 2;
  late var _taken = _generate();
  late var _prevTaken = _taken;
  final _selected = <String>[];
  var _pay = _Pay.idle;

  late final _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  Set<String> _generate() {
    final rnd = Random(widget.movie.art * 1000 + _day * 37 + _time * 7);
    final taken = <String>{};
    for (var r = 0; r < seatRows.length; r++) {
      final chance = r < 2 ? 0.2 : (r < 6 ? 0.45 : 0.3);
      for (var c = 0; c < seatCols; c++) {
        if (rnd.nextDouble() < chance) taken.add('${seatRows[r]}${c + 1}');
      }
    }
    return taken;
  }

  void _reshuffle(VoidCallback change) {
    setState(() {
      change();
      _prevTaken = _taken;
      _taken = _generate();
      _selected.removeWhere(_taken.contains);
    });
    _wave.forward(from: 0);
  }

  void _toggle(String seat) {
    if (_taken.contains(seat) || _pay != _Pay.idle) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (!_selected.remove(seat)) _selected.add(seat);
    });
  }

  double get _total => _selected.fold(0, (sum, s) => sum + seatPrice(s));

  Future<void> _checkout() async {
    if (_selected.isEmpty || _pay != _Pay.idle) return;
    final booking = Booking(
      movie: widget.movie,
      date: _days[_day],
      time: _times[_time],
      seats: [..._selected]..sort(compareSeats),
      total: _total,
    );
    setState(() => _pay = _Pay.loading);
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() => _pay = _Pay.done);
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;
    await Navigator.of(context).push(cinemaRoute(TicketScreen(booking: booking)));
    if (mounted) setState(() => _pay = _Pay.idle);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.movie;
    return Scaffold(
      backgroundColor: C.bg,
      body: Stack(
        children: [
          Positioned(
            top: -160,
            left: -80,
            right: -80,
            height: 420,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [m.accent.withValues(alpha: 0.28), m.accent.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _header(m),
                const SizedBox(height: 18),
                _dates(m),
                const SizedBox(height: 12),
                _timesRow(m),
                const SizedBox(height: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: AnimatedBuilder(
                      animation: _wave,
                      builder: (_, _) => SeatMap(
                        accent: m.accent,
                        taken: _taken,
                        prevTaken: _prevTaken,
                        wave: _wave.value,
                        selected: _selected,
                        onTap: _toggle,
                      ),
                    ),
                  ),
                ),
                _legend(m),
                const SizedBox(height: 14),
                _bottomPanel(m),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(Movie m) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
    child: Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0x14FFFFFF),
              border: Border.all(color: C.faint),
            ),
            child: const Center(child: LineIcon(Glyph.back, color: C.text, size: 22)),
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 48,
          height: 68,
          child: Hero(
            tag: 'poster-${m.id}',
            child: Poster(movie: m, radius: 10, showTitle: false),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                m.title,
                style: C.display(32, height: 1),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                'Hall 3 · IMAX · ${m.runtime}',
                style: C.style(13, weight: FontWeight.w500, color: C.dim, spacing: 0),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _dates(Movie m) => SizedBox(
    height: 70,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _days.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (_, i) {
        final d = _days[i];
        final on = i == _day;
        return GestureDetector(
          onTap: () => on ? null : _reshuffle(() => _day = i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            width: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: on ? m.accent : const Color(0x0FFFFFFF),
              border: Border.all(color: on ? m.accent : C.faint),
              boxShadow: [
                if (on)
                  BoxShadow(
                    color: m.accent.withValues(alpha: 0.45),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  i == 0 ? 'Today' : weekdays[d.weekday - 1],
                  style: C.style(11, weight: FontWeight.w600, color: on ? C.ink : C.dim, spacing: 0),
                ),
                const SizedBox(height: 4),
                Text('${d.day}', style: C.display(28, color: on ? C.ink : C.text, height: 1)),
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget _timesRow(Movie m) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      children: [
        for (var i = 0; i < _times.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: () => i == _time ? null : _reshuffle(() => _time = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: i == _time ? m.accent.withValues(alpha: 0.16) : Colors.transparent,
                  border: Border.all(color: i == _time ? m.accent : C.faint, width: 1.4),
                ),
                child: Text(
                  _times[i],
                  style: C.style(15, color: i == _time ? m.accent : C.dim, spacing: 0),
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _legend(Movie m) {
    Widget item(Color fill, String label, {Color? border}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(4),
            border: border == null ? null : Border.all(color: border),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: C.style(12, weight: FontWeight.w500, color: C.dim, spacing: 0)),
      ],
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        item(seatFree, 'Free'),
        const SizedBox(width: 16),
        item(seatTaken, 'Taken'),
        const SizedBox(width: 16),
        item(C.gold.withValues(alpha: 0.3), 'Recliner', border: C.gold),
        const SizedBox(width: 16),
        item(m.accent, 'Yours'),
      ],
    );
  }

  Widget _bottomPanel(Movie m) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final n = _selected.length;
    return Container(
      padding: EdgeInsets.fromLTRB(22, 18, 22, 16 + bottomInset),
      decoration: BoxDecoration(
        color: C.panel,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: const Border(top: BorderSide(color: C.faint)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n == 0 ? 'Pick your seats' : '$n seat${n == 1 ? '' : 's'}',
                      style: C.style(13, weight: FontWeight.w500, color: C.dim, spacing: 0),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 28,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final s in [..._selected]..sort(compareSeats))
                            TweenAnimationBuilder<double>(
                              key: ValueKey(s),
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutBack,
                              builder: (_, t, child) => Transform.scale(scale: t, child: child),
                              child: Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: m.accent.withValues(alpha: 0.18),
                                ),
                                child: Text(s, style: C.style(13, color: m.accent, spacing: 0)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Total', style: C.style(13, weight: FontWeight.w500, color: C.dim, spacing: 0)),
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: _total),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => Text(money(v), style: C.display(40, height: 1)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          _PayButton(
            state: _pay,
            enabled: n > 0,
            label: n > 0 ? 'PAY ${money(_total)}' : 'SELECT SEATS',
            color: m.accent,
            onTap: _checkout,
          ),
        ],
      ),
    );
  }
}

class _PayButton extends StatelessWidget {
  const _PayButton({
    required this.state,
    required this.enabled,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final _Pay state;
  final bool enabled;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final round = state != _Pay.idle;
        return Center(
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeInOutCubic,
              width: round ? 62 : box.maxWidth,
              height: 62,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(31),
                color: enabled ? (state == _Pay.done ? const Color(0xFF3CE08A) : color) : const Color(0x14FFFFFF),
                boxShadow: [
                  if (enabled)
                    BoxShadow(
                      color: color.withValues(alpha: 0.45),
                      blurRadius: 26,
                      offset: const Offset(0, 8),
                    ),
                ],
              ),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                child: switch (state) {
                  _Pay.idle => Text(
                    label,
                    key: ValueKey(label),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    softWrap: false,
                    style: C.display(26, color: enabled ? C.ink : C.dim, spacing: 1.5),
                  ),
                  _Pay.loading => const SizedBox(
                    key: ValueKey('loading'),
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(strokeWidth: 3, color: C.ink),
                  ),
                  _Pay.done => const LineIcon(
                    Glyph.check,
                    key: ValueKey('done'),
                    color: C.ink,
                    size: 30,
                    stroke: 3,
                  ),
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
