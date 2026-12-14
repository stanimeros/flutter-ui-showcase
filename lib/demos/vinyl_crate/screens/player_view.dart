import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/hifi.dart';
import '../widgets/player_sim.dart';
import '../widgets/turntable.dart';

const _tapeColors = [Color(0xFFE0452B), Color(0xFF2F6F8F), Color(0xFFE8B33A), Color(0xFF5E7D4A)];

/// Now spinning: turntable, meters, volume, typed lyrics, cassettes up next.
class PlayerView extends StatelessWidget {
  const PlayerView({
    super.key,
    required this.sim,
    required this.recordKey,
    required this.showRecord,
    required this.onBack,
  });

  final PlayerSim sim;
  final GlobalKey recordKey;
  final bool showRecord;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                GestureDetector(
                  onTap: onBack,
                  child: Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: V.creamFaint),
                    ),
                    child: const GlyphIcon(Glyph.down, size: 22),
                  ),
                ),
                Expanded(
                  child: Text(
                    'NOW SPINNING',
                    textAlign: TextAlign.center,
                    style: V.mono(13, spacing: 3, weight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 42),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: Center(
                child: Turntable(sim: sim, recordKey: recordKey, showRecord: showRecord),
              ),
            ),
            const SizedBox(height: 18),
            ListenableBuilder(
              listenable: sim,
              builder: (context, _) => _Details(sim: sim),
            ),
          ],
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.sim});

  final PlayerSim sim;

  @override
  Widget build(BuildContext context) {
    final a = sim.album;
    final t = sim.current;
    final progress = (sim.position / t.seconds).clamp(0.0, 1.0);

    // Typewriter lyric: a new line every 4 s of song, typed over ~2 s.
    final idx = (sim.position / 4).floor() % a.lyrics.length;
    final line = a.lyrics[idx];
    final typed = (((sim.position % 4) / 2.2) * line.length).clamp(0, line.length).floor();
    final cursorOn = (sim.time * 2).floor().isEven;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            t.title,
            key: ValueKey('${a.title}${sim.track}'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: V.serif(30),
          ),
        ),
        const SizedBox(height: 4),
        Text('${a.artist} — ${a.title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: V.mono(13)),
        const SizedBox(height: 14),
        Row(
          children: [
            Text(mmss(sim.position), style: V.mono(12)),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  height: 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const ColoredBox(color: V.creamFaint),
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: progress,
                        child: ColoredBox(color: a.accent),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(mmss(t.seconds.toDouble()), style: V.mono(12)),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 76,
          child: Row(
            children: [
              Expanded(child: VuMeter(level: sim.vuL, label: 'L')),
              const SizedBox(width: 8),
              Expanded(child: VuMeter(level: sim.vuR, label: 'R')),
              const SizedBox(width: 10),
              SizedBox(
                width: 76,
                child: Knob(value: sim.volume, onChanged: (v) => sim.volume = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 22,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: sim.needleDown ? line.substring(0, typed) : ''),
                  TextSpan(text: cursorOn ? '▌' : ' ', style: TextStyle(color: a.accent)),
                ],
              ),
              style: V.mono(16, color: V.cream),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Tap(
              onTap: () => sim.skip(-1),
              child: const Padding(padding: EdgeInsets.all(14), child: GlyphIcon(Glyph.prev, size: 26)),
            ),
            const SizedBox(width: 22),
            _Tap(
              onTap: () => sim.playing ? sim.pause() : sim.play(),
              child: Container(
                width: 66,
                height: 66,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: V.cream,
                  boxShadow: [BoxShadow(color: a.accent.withValues(alpha: 0.4), blurRadius: 22)],
                ),
                child: GlyphIcon(sim.playing ? Glyph.pause : Glyph.play, color: V.ink, size: 28),
              ),
            ),
            const SizedBox(width: 22),
            _Tap(
              onTap: () => sim.skip(1),
              child: const Padding(padding: EdgeInsets.all(14), child: GlyphIcon(Glyph.next, size: 26)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: Text('UP NEXT', style: V.mono(11, spacing: 3, weight: FontWeight.w700)),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 62,
          child: Row(
            children: [
              for (var k = 1; k <= 3; k++) ...[
                if (k > 1) const SizedBox(width: 10),
                Expanded(
                  child: _Tap(
                    onTap: () => sim.jumpTo((sim.track + k) % a.tracks.length),
                    child: Cassette(
                      label: a.tracks[(sim.track + k) % a.tracks.length].title,
                      color: _tapeColors[(sim.track + k) % _tapeColors.length],
                      reel: sim.playing ? sim.time * 2 : 0,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _Tap extends StatefulWidget {
  const _Tap({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<_Tap> createState() => _TapState();
}

class _TapState extends State<_Tap> {
  var _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _down ? 0.9 : 1,
        duration: Duration(milliseconds: _down ? 80 : 280),
        curve: _down ? Curves.easeOut : Curves.elasticOut,
        child: widget.child,
      ),
    );
  }
}
