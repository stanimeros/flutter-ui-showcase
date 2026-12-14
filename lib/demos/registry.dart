import 'package:material_ui/material_ui.dart';

import 'ai_assistant/ai_assistant.dart';
import 'cinema_tickets/cinema_tickets.dart';
import 'neon_bank/neon_bank.dart';
import 'vinyl_crate/vinyl_crate.dart';
import 'wardrobe_rail/wardrobe_rail.dart';

/// One screen animation. Every demo plays on its own and loops, so it can be
/// recorded without touching the screen.
class Demo {
  const Demo({
    required this.id,
    required this.title,
    required this.description,
    required this.builder,
  });

  /// Used with `--dart-define=DEMO=<id>`.
  final String id;
  final String title;
  final String description;
  final WidgetBuilder builder;
}

/// Add new demos here (newest first).
final demos = <Demo>[
  Demo(
    id: 'ai_assistant',
    title: 'AI Assistant',
    description: 'Living orb, hold to talk, answers that build into cards',
    builder: (_) => const AiAssistant(),
  ),
  Demo(
    id: 'vinyl_crate',
    title: 'Vinyl Crate',
    description: 'Flip a record crate, needle drop, scratch, VU meters',
    builder: (_) => const VinylCrate(),
  ),
  Demo(
    id: 'cinema_tickets',
    title: 'Cinema Tickets',
    description: '3D poster carousel, seat map, ticket you tear off',
    builder: (_) => const CinemaTickets(),
  ),
  Demo(
    id: 'wardrobe_rail',
    title: 'Wardrobe Rail',
    description: 'Clothing rail shop: swinging hangers, hero lift, add to bag',
    builder: (_) => const WardrobeRail(),
  ),
  Demo(
    id: 'neon_bank',
    title: 'Neon Bank',
    description: 'Orb unlock, holo card, orbit contacts, slide to send',
    builder: (_) => const NeonBank(),
  ),
];

Demo? demoById(String id) {
  for (final d in demos) {
    if (d.id == id) return d;
  }
  return null;
}
