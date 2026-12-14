import 'package:material_ui/material_ui.dart';

import 'banking_2100/banking_2100.dart';
import 'cinema_tickets/cinema_tickets.dart';
import 'wardrobe_2050/wardrobe_2050.dart';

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
    id: 'cinema_tickets',
    title: 'Cinema Tickets',
    description: '3D poster carousel, seat map, ticket you tear off',
    builder: (_) => const CinemaTickets(),
  ),
  Demo(
    id: 'wardrobe_2050',
    title: 'Wardrobe 2050',
    description: 'Clothing rail shop: swinging hangers, hero lift, add to bag',
    builder: (_) => const Wardrobe2050(),
  ),
  Demo(
    id: 'banking_2100',
    title: 'Banking 2100',
    description: 'Orb unlock, holo card, orbit contacts, slide to send',
    builder: (_) => const Banking2100(),
  ),
];

Demo? demoById(String id) {
  for (final d in demos) {
    if (d.id == id) return d;
  }
  return null;
}
