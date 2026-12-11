import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'demos/registry.dart';

/// `--dart-define=DEMO=<id>` opens one demo full screen (recording mode).
/// Without it the app shows the gallery of all demos.
const _demoId = String.fromEnvironment('DEMO');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (_demoId.isNotEmpty) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }
  runApp(const DemoApp());
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final demo = _demoId.isEmpty ? null : demoById(_demoId);
    return MaterialApp(
      title: 'Flutter UI Showcase',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF6C5CE7),
      ),
      home: demo != null ? Builder(builder: demo.builder) : const Gallery(),
    );
  }
}

class Gallery extends StatelessWidget {
  const Gallery({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demos')),
      body: demos.isEmpty
          ? const Center(child: Text('No demos yet — see IDEAS.md'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: demos.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final demo = demos[i];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    title: Text(demo.title),
                    subtitle: Text('${demo.id} · ${demo.description}'),
                    trailing: const Icon(Icons.play_arrow_rounded),
                    onTap: () =>
                        Navigator.of(context)
                            .push(MaterialPageRoute(builder: demo.builder)),
                  ),
                );
              },
            ),
    );
  }
}
