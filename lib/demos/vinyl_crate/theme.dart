import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Palette and type for the Vinyl Crate concept: record-shop warmth.
abstract final class V {
  static const cream = Color(0xFFF3E9D6);
  static const creamDim = Color(0xB3F3E9D6);
  static const creamFaint = Color(0x33F3E9D6);
  static const ink = Color(0xFF1C1410);
  static const walnut = Color(0xFF6B3F22);
  static const walnutDark = Color(0xFF3E2213);
  static const walnutLight = Color(0xFF9A6236);
  static const red = Color(0xFFE0452B);

  /// Titles: DM Serif Display.
  static TextStyle serif(double size, {Color color = cream, double height = 1}) =>
      GoogleFonts.dmSerifDisplay(fontSize: size, color: color, height: height, letterSpacing: -0.3);

  /// Labels, meta and lyrics: Courier Prime, like a typed record sleeve.
  static TextStyle mono(
    double size, {
    Color color = creamDim,
    FontWeight weight = FontWeight.w400,
    double spacing = 0.5,
  }) => GoogleFonts.courierPrime(
    fontSize: size,
    color: color,
    fontWeight: weight,
    letterSpacing: spacing,
  );

  /// Handwritten cassette labels.
  static TextStyle hand(double size, {Color color = ink}) =>
      GoogleFonts.caveat(fontSize: size, color: color, fontWeight: FontWeight.w700, height: 1);
}

class Track {
  const Track(this.title, this.seconds);

  final String title;
  final int seconds;
}

class Album {
  const Album({
    required this.title,
    required this.artist,
    required this.year,
    required this.art,
    required this.bg,
    required this.accent,
    required this.tracks,
    required this.lyrics,
  });

  final String title;
  final String artist;
  final int year;

  /// Which drawn cover to paint (see `CoverPainter`).
  final int art;
  final Color bg;
  final Color accent;
  final List<Track> tracks;
  final List<String> lyrics;
}

const albums = [
  Album(
    title: 'Bright Side of the Moon',
    artist: 'Pink Lloyd',
    year: 1973,
    art: 0,
    bg: Color(0xFF1E1633),
    accent: Color(0xFFFFC94D),
    tracks: [
      Track('Money (Is Fine)', 236),
      Track('Time, Plenty of It', 251),
      Track('Breathe Easy', 168),
      Track('Us and Also Them', 274),
    ],
    lyrics: [
      'the sun came out, and so did i',
      'the dark side called. i let it ring',
      'every prism needs a little light',
      'turn it up, the moon can take it',
    ],
  ),
  Album(
    title: 'Abbey Lane',
    artist: 'The Beadles',
    year: 1969,
    art: 1,
    bg: Color(0xFF1F3A2B),
    accent: Color(0xFFF2D16B),
    tracks: [
      Track('Come Apart', 259),
      Track('Something Else', 182),
      Track('Here Comes the Fog', 185),
      Track("Octopus's Garage", 171),
    ],
    lyrics: [
      'four of us, one zebra crossing',
      'nobody tell them where the car is',
      'walk barefoot, it is a whole thing',
      'the lane goes on, and so do we',
    ],
  ),
  Album(
    title: 'Purple Drizzle',
    artist: 'The Prinz',
    year: 1984,
    art: 2,
    bg: Color(0xFF34144A),
    accent: Color(0xFFD58BFF),
    tracks: [
      Track("Let's Go Mildly Crazy", 279),
      Track('When Doves Nap', 228),
      Track('Purple Drizzle', 312),
      Track('Take Me With Umbrella', 233),
    ],
    lyrics: [
      'it never pours, it only drizzles',
      'bring the umbrella, the purple one',
      'dance a little, mind the puddles',
      'a light rain is still a love song',
    ],
  ),
  Album(
    title: 'Nevermind the Pool',
    artist: 'Nervana',
    year: 1991,
    art: 3,
    bg: Color(0xFF0D3552),
    accent: Color(0xFFFFB13B),
    tracks: [
      Track('Smells Like Clean Laundry', 301),
      Track("Come As You Aren't", 219),
      Track('Lithium Battery', 257),
      Track('In Bloom, Kind Of', 254),
    ],
    lyrics: [
      'chasing a coin around the deep end',
      'here we are now, please hydrate',
      'a goldfish with a five year plan',
      'the lifeguard said it is fine',
    ],
  ),
  Album(
    title: 'Known Pleasures',
    artist: 'Joy Divider',
    year: 1979,
    art: 4,
    bg: Color(0xFF151313),
    accent: Color(0xFFF3E9D6),
    tracks: [
      Track('Love Will Glue Us Together', 205),
      Track('Disorderly', 210),
      Track("She's Lost Patience", 352),
      Track('Shadowplay-Doh', 236),
    ],
    lyrics: [
      'all the lines, and all the peaks',
      'a pulsar wrote this one for me',
      'known pleasures, well rehearsed',
      'turn the lights down, keep the noise',
    ],
  ),
];

String mmss(double seconds) {
  final s = seconds.floor();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}
