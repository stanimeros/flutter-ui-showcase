import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Palette and type for the Cinema Tickets concept.
abstract final class C {
  static const bg = Color(0xFF09070D);
  static const panel = Color(0xFF16121D);
  static const text = Color(0xFFF7F3FF);
  static const dim = Color(0x99F7F3FF);
  static const faint = Color(0x33F7F3FF);
  static const paper = Color(0xFFF6F1E9);
  static const ink = Color(0xFF17131D);
  static const gold = Color(0xFFFFC857);

  /// Body text: Inter.
  static TextStyle style(
    double size, {
    FontWeight weight = FontWeight.w600,
    Color color = text,
    double spacing = -0.2,
    double? height,
  }) => GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: spacing,
    height: height,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// Poster-style titles: Bebas Neue (condensed, all caps).
  static TextStyle display(
    double size, {
    Color color = text,
    double spacing = 0.6,
    double height = 0.92,
  }) => GoogleFonts.bebasNeue(
    fontSize: size,
    color: color,
    letterSpacing: spacing,
    height: height,
  );
}

class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.genre,
    required this.runtime,
    required this.rating,
    required this.tagline,
    required this.logline,
    required this.art,
    required this.colors,
    required this.accent,
  });

  final String id;
  final String title;
  final String genre;
  final String runtime;
  final double rating;

  /// Short line printed on the poster.
  final String tagline;

  /// One-sentence story shown under the carousel.
  final String logline;

  /// Which drawn poster to paint (see `PosterPainter`).
  final int art;

  /// Four poster colours, dark → light.
  final List<Color> colors;
  final Color accent;
}

const movies = [
  Movie(
    id: 'gigantic',
    title: 'Gigantic',
    tagline: 'Unsinkable. Probably.',
    logline: 'Two strangers fall in love on the biggest ship ever built. Bring a lifejacket.',
    genre: 'Romance',
    runtime: '3h 14m',
    rating: 8.8,
    art: 0,
    colors: [
      Color(0xFF1A0B3D),
      Color(0xFF7B1E7A),
      Color(0xFFFF5E62),
      Color(0xFFFFC371),
    ],
    accent: Color(0xFFFF4F7B),
  ),
  Movie(
    id: 'interplanetary',
    title: 'Interplanetary',
    tagline: 'Mankind was born on Earth. Its Wi-Fi was not.',
    logline: 'A farmer flies into a black hole to find humanity a new home, and a better signal.',
    genre: 'Sci-fi',
    runtime: '2h 49m',
    rating: 9.1,
    art: 1,
    colors: [
      Color(0xFF040303),
      Color(0xFF1C1208),
      Color(0xFFFF9A3C),
      Color(0xFFFFE9B8),
    ],
    accent: Color(0xFFFFA94D),
  ),
  Movie(
    id: 'la_la_moon',
    title: 'La La Moon',
    tagline: 'Here\'s to the ones who dream. In zero gravity.',
    logline: 'A jazz pianist and an actress fall in love on the moon, where nobody can hear them sing.',
    genre: 'Musical',
    runtime: '2h 08m',
    rating: 8.2,
    art: 2,
    colors: [
      Color(0xFF241A5C),
      Color(0xFF6A4BC4),
      Color(0xFFFFB38A),
      Color(0xFFFFE6D1),
    ],
    accent: Color(0xFFB79CFF),
  ),
  Movie(
    id: 'defrosted',
    title: 'Defrosted',
    tagline: 'Let it thaw.',
    logline: 'A queen with ice powers has one summer to stop her kingdom from melting.',
    genre: 'Animation',
    runtime: '1h 42m',
    rating: 8.4,
    art: 3,
    colors: [
      Color(0xFF0A1E3C),
      Color(0xFF2D6FA8),
      Color(0xFFA8E0FF),
      Color(0xFFFFFFFF),
    ],
    accent: Color(0xFF6FC8FF),
  ),
];

class Booking {
  const Booking({
    required this.movie,
    required this.date,
    required this.time,
    required this.seats,
    required this.total,
  });

  final Movie movie;
  final DateTime date;
  final String time;
  final List<String> seats;
  final double total;
}

const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String money(double v) => '\$${v.toStringAsFixed(2)}';

/// Fade + rise page route, slow enough for the poster hero to read on camera.
Route<void> cinemaRoute(Widget page) => PageRouteBuilder<void>(
  transitionDuration: const Duration(milliseconds: 700),
  reverseTransitionDuration: const Duration(milliseconds: 500),
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (_, a, _, child) {
    final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: c,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(c),
        child: child,
      ),
    );
  },
);
