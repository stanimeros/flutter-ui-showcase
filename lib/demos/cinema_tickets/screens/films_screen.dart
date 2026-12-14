import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/line_icon.dart';
import '../widgets/poster.dart';
import 'seats_screen.dart';

/// Now showing: a 3D carousel of drawn posters over a blurred backdrop that
/// takes the colour of the film in front.
class FilmsScreen extends StatefulWidget {
  const FilmsScreen({super.key});

  @override
  State<FilmsScreen> createState() => _FilmsScreenState();
}

class _FilmsScreenState extends State<FilmsScreen> {
  final _pc = PageController(viewportFraction: 0.72);
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _pc.addListener(() => setState(() => _page = _pc.page ?? 0));
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  int get _current => _page.round().clamp(0, movies.length - 1);

  void _book(Movie m) =>
      Navigator.of(context).push(cinemaRoute(SeatsScreen(movie: m)));

  @override
  Widget build(BuildContext context) {
    final m = movies[_current];
    return Stack(
      fit: StackFit.expand,
      children: [
        // Blurred backdrop of the current poster.
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 700),
          child: ImageFiltered(
            key: ValueKey(m.id),
            imageFilter: ui.ImageFilter.blur(sigmaX: 60, sigmaY: 60),
            child: CustomPaint(
              painter: PosterPainter(art: m.art, colors: m.colors),
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x5509070D), Color(0x9909070D), C.bg],
              stops: [0, 0.55, 0.95],
            ),
          ),
        ),
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _pc.animateToPage(
                        0,
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                      ),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'LUMEN',
                              style: C.display(28, spacing: 3),
                            ),
                            TextSpan(
                              text: ' CINEMAS',
                              style: C.display(28, color: m.accent, spacing: 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    _RoundIcon(glyph: Glyph.search),
                    const SizedBox(width: 10),
                    _RoundIcon(glyph: Glyph.user),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text('NOW SHOWING', style: C.display(54)),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Odeon Ares · Hall 3 · IMAX laser',
                  style: C.style(14, weight: FontWeight.w500, color: C.dim, spacing: 0),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: PageView.builder(
                  controller: _pc,
                  // Let the poster glow spill over the header and the info below.
                  clipBehavior: Clip.none,
                  itemCount: movies.length,
                  itemBuilder: (context, i) {
                    final d = i - _page;
                    final transform = Matrix4.identity()
                      ..setEntry(3, 2, 0.0012)
                      ..rotateY(-d * 0.45)
                      ..scaleByDouble(1 - d.abs() * 0.12, 1 - d.abs() * 0.12, 1, 1);
                    return Transform(
                      alignment: Alignment.center,
                      transform: transform,
                      child: Opacity(
                        opacity: (1 - d.abs() * 0.4).clamp(0.0, 1.0),
                        child: GestureDetector(
                          onTap: () => i == _current
                              ? _book(movies[i])
                              : _pc.animateToPage(
                                  i,
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeOutCubic,
                                ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: movies[i].accent.withValues(
                                      alpha: 0.4 * (1 - d.abs()).clamp(0, 1),
                                    ),
                                    blurRadius: 70,
                                    spreadRadius: -6,
                                  ),
                                ],
                              ),
                              child: Hero(
                                tag: 'poster-${movies[i].id}',
                                child: Poster(movie: movies[i], shift: d),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              _Dots(count: movies.length, page: _page, color: m.accent),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.25), end: Offset.zero)
                        .animate(a),
                    child: child,
                  ),
                ),
                child: Column(
                  key: ValueKey(m.id),
                  children: [
                    _Meta(movie: m),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 36),
                      child: Text(
                        m.logline,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: C.style(15, weight: FontWeight.w500, color: C.dim, spacing: 0, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: GestureDetector(
                  onTap: () => _book(m),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    height: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      gradient: LinearGradient(colors: [m.accent, m.colors[2]]),
                      boxShadow: [
                        BoxShadow(
                          color: m.accent.withValues(alpha: 0.5),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('GET TICKETS', style: C.display(26, color: C.ink, spacing: 1.5)),
                        const SizedBox(width: 10),
                        const LineIcon(Glyph.forward, color: C.ink, size: 24, stroke: 2.2),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    Widget pill(String s, {Color? color}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color ?? C.faint),
      ),
      child: Text(
        s,
        style: C.style(13, weight: FontWeight.w600, color: color ?? C.dim, spacing: 0),
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const LineIcon(Glyph.star, color: C.gold, size: 18),
        const SizedBox(width: 4),
        Text(movie.rating.toStringAsFixed(1), style: C.display(24, height: 1)),
        const SizedBox(width: 14),
        pill(movie.genre),
        const SizedBox(width: 8),
        pill(movie.runtime),
        const SizedBox(width: 8),
        pill('IMAX', color: movie.accent),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.page, required this.color});

  final int count;
  final double page;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Builder(
            builder: (_) {
              final t = (1 - (page - i).abs()).clamp(0.0, 1.0);
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 6 + 20 * t,
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: Color.lerp(C.faint, color, t),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.glyph});

  final Glyph glyph;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0x14FFFFFF),
        border: Border.all(color: C.faint),
      ),
      child: Center(child: LineIcon(glyph, color: C.text, size: 20)),
    );
  }
}
