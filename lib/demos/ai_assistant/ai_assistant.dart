import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'widgets/messages.dart';
import 'widgets/orb.dart';

class _Msg {
  _Msg.user(this.text) : scenario = null, ai = false;
  _Msg.ai(this.scenario) : text = '', ai = true;

  final String text;
  final Scenario? scenario;
  final bool ai;
  final key = UniqueKey();

  /// Set once the answer has fully played, so it never replays.
  bool finished = false;
}

/// AI Assistant ("Halo"): a living orb. Hold the mic (or tap the orb) to talk:
/// the orb swells to the centre and your words appear; let go and it flies up
/// while the answer streams in and turns into cards. The pencil or the wordmark starts
/// a new chat.
class AiAssistant extends StatefulWidget {
  const AiAssistant({super.key});

  @override
  State<AiAssistant> createState() => _AiAssistantState();
}

class _AiAssistantState extends State<AiAssistant> with SingleTickerProviderStateMixin {
  final _orb = OrbSim();
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  final _msgs = <_Msg>[];
  final _input = TextEditingController();
  final _focus = FocusNode();
  var _busy = false;

  // Voice.
  var _listening = false;
  Scenario? _heard;
  var _shown = 0;
  Timer? _typing;
  var _nextVoice = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
      _last = elapsed;
      _orb.tick(dt);
    })..start();
    _input.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _typing?.cancel();
    _ticker.dispose();
    _orb.dispose();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onMode(OrbMode m) {
    if (_listening) return;
    _orb.mode = m;
    if (m == OrbMode.idle) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _busy = false);
      });
    }
  }

  void _send(String text, Scenario? s) {
    if (text.trim().isEmpty) return;
    HapticFeedback.lightImpact();
    _focus.unfocus();
    _input.clear();
    setState(() {
      _busy = true;
      _msgs
        ..add(_Msg.user(text.trim()))
        ..add(_Msg.ai(s));
      // Earlier user bubbles shouldn't pop in again if they get rebuilt.
      for (final m in _msgs.take(_msgs.length - 2)) {
        m.finished = true;
      }
    });
  }

  // ── Voice: fake dictation of the next scripted question. ──

  void _startListening({required bool auto}) {
    if (_busy || _listening) return;
    HapticFeedback.mediumImpact();
    _focus.unfocus();
    final s = scenarios[_nextVoice % scenarios.length];
    _nextVoice++;
    setState(() {
      _listening = true;
      _heard = s;
      _shown = 0;
    });
    _orb.mode = OrbMode.listening;
    _typing?.cancel();
    // Reveal word by word, like live transcription.
    final words = s.prompt.split(' ');
    var i = 0;
    _typing = Timer.periodic(const Duration(milliseconds: 230), (t) {
      i++;
      setState(() => _shown = min(i, words.length));
      if (i >= words.length) {
        t.cancel();
        if (auto) Timer(const Duration(milliseconds: 600), _stopListening);
      }
    });
  }

  void _stopListening() {
    if (!_listening || !mounted) return;
    _typing?.cancel();
    final s = _heard!;
    setState(() {
      _shown = s.prompt.split(' ').length;
      _listening = false;
    });
    _orb.mode = OrbMode.thinking;
    Timer(const Duration(milliseconds: 250), () {
      if (mounted) _send(s.prompt, s);
    });
  }

  void _reset() {
    _typing?.cancel();
    _focus.unfocus();
    _input.clear();
    _orb.mode = OrbMode.idle;
    setState(() {
      _msgs.clear();
      _busy = false;
      _listening = false;
      _nextVoice = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final chat = _msgs.isNotEmpty;
    final bigOrb = !chat || _listening;
    return Scaffold(
      backgroundColor: H.bg,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: AuroraPainter(_orb))),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth, h = box.maxHeight;
                final bigSize = min(w * 0.66, h * 0.34);
                final bigRect = Rect.fromCenter(center: Offset(w / 2, h * 0.27), width: bigSize, height: bigSize);
                const smallRect = Rect.fromLTWH(14, 4, 44, 44);
                final below = bigRect.bottom + 8;
                return Stack(
                  children: [
                    Column(
                      children: [
                        _topBar(),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 450),
                            child: chat ? _chat() : _welcome(below - 52),
                          ),
                        ),
                        _chips(chat),
                        _inputBar(),
                      ],
                    ),
                    // Listening: dim the chat, show the words under the orb.
                    Positioned.fill(
                      bottom: 84,
                      child: IgnorePointer(
                        ignoring: !_listening,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 350),
                          opacity: _listening ? 1 : 0,
                          child: GestureDetector(
                            onTap: _stopListening,
                            child: Container(
                              color: chat ? H.bg.withValues(alpha: 0.85) : Colors.transparent,
                              padding: EdgeInsets.fromLTRB(28, below + 6, 28, 0),
                              alignment: Alignment.topCenter,
                              child: _transcript(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    AnimatedPositioned.fromRect(
                      rect: bigOrb ? bigRect : smallRect,
                      duration: const Duration(milliseconds: 750),
                      curve: Curves.easeInOutCubic,
                      child: GestureDetector(
                        onTap: () => _listening ? _stopListening() : _startListening(auto: true),
                        child: Orb(sim: _orb),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar() => SizedBox(
    height: 52,
    child: Row(
      children: [
        const SizedBox(width: 64),
        GestureDetector(
          onTap: _reset,
          child: Text('Halo', style: H.serif(28)),
        ),
        const Spacer(),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: _msgs.isEmpty ? 0 : 1,
          child: GestureDetector(
            onTap: _reset,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: H.faint)),
              child: const Icon(Icons.edit_outlined, color: H.text, size: 18),
            ),
          ),
        ),
        const SizedBox(width: 16),
      ],
    ),
  );

  Widget _welcome(double top) {
    return Padding(
      key: const ValueKey('welcome'),
      padding: EdgeInsets.fromLTRB(24, max(0, top), 24, 0),
      child: Column(
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: _listening ? 0 : 1,
            child: Column(
              children: [
                Text(greeting(), style: H.serif(44)),
                const SizedBox(height: 6),
                Text('Hold the mic or tap me to talk', style: H.body(15, color: H.dim)),
              ],
            ),
          ),
          const Spacer(),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: _listening ? 0 : 1,
            child: Column(
              children: [
                for (final s in scenarios)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GestureDetector(
                      onTap: () => _send(s.prompt, s),
                      child: Container(
                        height: 56,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: H.cardBox(radius: 18),
                        child: Row(
                          children: [
                            Icon(s.icon, color: H.dim, size: 20),
                            const SizedBox(width: 12),
                            Expanded(child: Text(s.prompt, style: H.body(15, weight: FontWeight.w600))),
                            const Icon(Icons.arrow_outward_rounded, color: H.dim, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chat() {
    final items = _msgs.reversed.toList();
    // Messages fade out under the header instead of being cut by it, and
    // softly at the bottom above the chips.
    return ShaderMask(
      key: const ValueKey('chat'),
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0x00000000), Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
        stops: [0, 56 / r.height, 1 - 16 / r.height, 1],
      ).createShader(r),
      child: _chatList(items),
    );
  }

  Widget _chatList(List<_Msg> items) {
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(18, 40, 18, 12),
      itemCount: items.length,
      // New messages shift every index; match old ones by key so they keep
      // their state instead of starting over.
      findChildIndexCallback: (key) {
        final i = items.indexWhere((m) => m.key == key);
        return i < 0 ? null : i;
      },
      itemBuilder: (_, i) {
        final m = items[i];
        return Padding(
          key: m.key,
          padding: const EdgeInsets.only(bottom: 18),
          child: m.ai
              ? AiMessage(
                  scenario: m.scenario,
                  finished: m.finished,
                  onMode: _onMode,
                  onFinished: () => m.finished = true,
                )
              : UserBubble(text: m.text, animate: !m.finished),
        );
      },
    );
  }

  Widget _transcript() {
    final words = _heard?.prompt.split(' ') ?? const <String>[];
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < words.length; i++)
            TextSpan(
              text: '${words[i]} ',
              style: TextStyle(color: i < _shown ? H.text : H.text.withValues(alpha: 0)),
            ),
        ],
      ),
      textAlign: TextAlign.center,
      style: H.serif(34),
    );
  }

  Widget _chips(bool chat) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      child: chat && !_busy && !_listening
          ? SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                children: [
                  for (final s in scenarios)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => _send(s.prompt, s),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: H.cardBox(radius: 20),
                          child: Row(
                            children: [
                              Icon(s.icon, color: H.dim, size: 16),
                              const SizedBox(width: 6),
                              Text(s.chip, style: H.body(13, weight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            )
          : const SizedBox(width: double.infinity),
    );
  }

  Widget _inputBar() {
    final typing = _input.text.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
      child: Container(
        height: 60,
        padding: const EdgeInsets.only(left: 20, right: 7),
        decoration: BoxDecoration(
          color: const Color(0x1AFFFFFF),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: _listening ? H.cyan.withValues(alpha: 0.6) : H.cardBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: _listening
                  ? Row(
                      children: [
                        ListenableBuilder(
                          listenable: _orb,
                          builder: (_, _) => _Wave(energy: _orb.energy, time: _orb.time),
                        ),
                        const SizedBox(width: 12),
                        Text('Listening…', style: H.body(15, color: H.dim)),
                      ],
                    )
                  : TextField(
                      controller: _input,
                      focusNode: _focus,
                      enabled: !_busy,
                      cursorColor: H.cyan,
                      style: H.body(16),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (t) => _send(t, matchScenario(t)),
                      decoration: InputDecoration(
                        hintText: _busy ? 'Halo is answering…' : 'Ask Halo anything',
                        hintStyle: H.body(16, color: H.dim),
                        border: InputBorder.none,
                        isCollapsed: true,
                      ),
                    ),
            ),
            GestureDetector(
              onTap: typing ? () => _send(_input.text, matchScenario(_input.text)) : () => _startListening(auto: true),
              onLongPressStart: typing ? null : (_) => _startListening(auto: false),
              onLongPressEnd: typing ? null : (_) => _stopListening(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: typing ? H.text : null,
                  gradient: typing ? null : const LinearGradient(colors: [H.violet, H.cyan]),
                  boxShadow: [
                    if (_listening) BoxShadow(color: H.cyan.withValues(alpha: 0.6), blurRadius: 18),
                  ],
                ),
                child: Icon(
                  typing ? Icons.arrow_upward_rounded : Icons.mic_none_rounded,
                  color: typing ? H.bg : Colors.white,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Wave extends StatelessWidget {
  const _Wave({required this.energy, required this.time});

  final double energy;
  final double time;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 14; i++)
          Container(
            width: 3,
            height: 4 + 22 * energy * (0.4 + 0.6 * sin(time * 12 + i * 0.9).abs()),
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: Color.lerp(H.violet, H.cyan, i / 13),
            ),
          ),
      ],
    );
  }
}
