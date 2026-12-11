import 'package:material_ui/material_ui.dart';

import 'like_burst.dart';
import 'onboarding_flow.dart';

/// One screen animation. Every demo plays on its own and loops, so it can be
/// recorded without touching the screen.
class Demo {
  const Demo({
    required this.id,
    required this.title,
    required this.description,
    required this.builder,
  });

  /// Used with `--dart-define=DEMO=<id>` and `scripts/record.sh <id>`.
  final String id;
  final String title;
  final String description;
  final WidgetBuilder builder;
}

/// Add new demos here (newest first).
final demos = <Demo>[
  Demo(
    id: 'like_burst',
    title: 'Like burst',
    description: 'Heart pop with particles and a rolling counter',
    builder: (_) => const LikeBurst(),
  ),
  Demo(
    id: 'onboarding_flow',
    title: 'Onboarding flow',
    description: 'Auto-advancing pages, color morph, parallax, pill indicator',
    builder: (_) => const OnboardingFlow(),
  ),
];

Demo? demoById(String id) {
  for (final d in demos) {
    if (d.id == id) return d;
  }
  return null;
}
