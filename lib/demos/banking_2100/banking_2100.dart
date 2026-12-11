import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/send_screen.dart';
import 'screens/unlock_screen.dart';
import 'theme.dart';
import 'widgets/aurora_background.dart';

enum _Stage { lock, home, send }

/// Banking 2100: unlock → home → send → success → home.
/// The lock button on home returns to the start for another take.
class Banking2100 extends StatefulWidget {
  const Banking2100({super.key});

  @override
  State<Banking2100> createState() => _Banking2100State();
}

class _Banking2100State extends State<Banking2100> {
  var _stage = _Stage.lock;
  var _balance = 248210.21;

  void _go(_Stage s) => setState(() => _stage = s);

  @override
  Widget build(BuildContext context) {
    final screen = switch (_stage) {
      _Stage.lock => UnlockScreen(
        key: const ValueKey(_Stage.lock),
        onUnlocked: () => _go(_Stage.home),
      ),
      _Stage.home => HomeScreen(
        key: const ValueKey(_Stage.home),
        balance: _balance,
        onLock: () => _go(_Stage.lock),
        onSend: () => _go(_Stage.send),
      ),
      _Stage.send => SendScreen(
        key: const ValueKey(_Stage.send),
        onBack: () => _go(_Stage.home),
        onSent: (amount) => _balance -= amount,
      ),
    };
    return Scaffold(
      backgroundColor: B.bg,
      body: AuroraBackground(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 600),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(
              scale: Tween(begin: 1.05, end: 1.0).animate(a),
              child: child,
            ),
          ),
          child: screen,
        ),
      ),
    );
  }
}
