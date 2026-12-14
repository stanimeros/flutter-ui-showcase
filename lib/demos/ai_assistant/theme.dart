import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Palette and type for the AI Assistant concept ("Halo").
abstract final class H {
  static const bg = Color(0xFF07060D);
  static const text = Color(0xFFF4F2FF);
  static const dim = Color(0x99F4F2FF);
  static const faint = Color(0x24F4F2FF);
  static const card = Color(0x12FFFFFF);
  static const cardBorder = Color(0x1FFFFFFF);

  static const violet = Color(0xFF7B5CFF);
  static const cyan = Color(0xFF2FD4FF);
  static const pink = Color(0xFFFF5FA2);
  static const amber = Color(0xFFFFB14D);
  static const green = Color(0xFF4BE3A0);

  static TextStyle body(
    double size, {
    Color color = text,
    FontWeight weight = FontWeight.w500,
    double spacing = -0.2,
    double height = 1.35,
  }) => GoogleFonts.inter(
    fontSize: size,
    color: color,
    fontWeight: weight,
    letterSpacing: spacing,
    height: height,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// Greeting and big numbers: Instrument Serif.
  static TextStyle serif(double size, {Color color = text, bool italic = false}) => GoogleFonts.instrumentSerif(
    fontSize: size,
    color: color,
    height: 1.05,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
  );

  static BoxDecoration cardBox({double radius = 22}) => BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: cardBorder),
  );
}

enum Topic { weekend, spending, sushi }

class Scenario {
  const Scenario({
    required this.topic,
    required this.prompt,
    required this.chip,
    required this.icon,
    required this.answer,
  });

  final Topic topic;
  final String prompt;
  final String chip;
  final IconData icon;
  final String answer;
}

const scenarios = [
  Scenario(
    topic: Topic.weekend,
    prompt: 'Plan my weekend in Athens',
    chip: 'Plan my weekend',
    icon: Icons.wb_sunny_outlined,
    answer:
        'Sunny with a light breeze, perfect for walking. Here is a plan that keeps you out of the midday heat.',
  ),
  Scenario(
    topic: Topic.spending,
    prompt: 'How did I spend my money this month?',
    chip: 'My spending this month',
    icon: Icons.pie_chart_outline_rounded,
    answer:
        'You spent €1,284 in November, 12% less than October. Dining out is the one category that went up.',
  ),
  Scenario(
    topic: Topic.sushi,
    prompt: 'Find a good sushi place near me',
    chip: 'Sushi near me',
    icon: Icons.ramen_dining_outlined,
    answer: 'Three good spots within 10 minutes. Kumo has the best reviews and a free table at 20:30.',
  ),
];

/// Picks a scenario for typed text, or null if nothing matches.
Scenario? matchScenario(String text) {
  final t = text.toLowerCase();
  bool any(List<String> words) => words.any(t.contains);
  if (any(['weekend', 'weather', 'athens', 'plan', 'trip'])) return scenarios[0];
  if (any(['spend', 'money', 'budget', 'month', 'expens'])) return scenarios[1];
  if (any(['sushi', 'food', 'eat', 'dinner', 'restaurant', 'near'])) return scenarios[2];
  return null;
}

String greeting() {
  final h = DateTime.now().hour;
  if (h < 5) return 'Up late?';
  if (h < 12) return 'Good morning';
  if (h < 18) return 'Good afternoon';
  return 'Good evening';
}
