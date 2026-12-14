import 'package:material_ui/material_ui.dart';

import 'screens/films_screen.dart';
import 'theme.dart';

/// Cinema tickets: films carousel → date, time and seats → ticket.
/// "Book another film" (or the ✕ on the ticket) returns to the start;
/// tapping the wordmark spins the carousel back to the first film.
class CinemaTickets extends StatefulWidget {
  const CinemaTickets({super.key});

  @override
  State<CinemaTickets> createState() => _CinemaTicketsState();
}

class _CinemaTicketsState extends State<CinemaTickets> {
  // A nested navigator needs its own hero controller for the poster flight.
  final _heroes = HeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: HeroControllerScope(
        controller: _heroes,
        child: Navigator(
          onGenerateRoute: (_) => cinemaRoute(const FilmsScreen()),
        ),
      ),
    );
  }
}
