import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/crate_view.dart';
import 'screens/player_view.dart';
import 'theme.dart';
import 'widgets/hifi.dart';
import 'widgets/player_sim.dart';
import 'widgets/record.dart';

/// Vinyl Crate: dig through a crate of records, pull one out and it lands
/// on the turntable, the arm drops the needle. The chevron puts it back;
/// tapping the wordmark returns to the first record.
class VinylCrate extends StatefulWidget {
  const VinylCrate({super.key});

  @override
  State<VinylCrate> createState() => _VinylCrateState();
}

class _VinylCrateState extends State<VinylCrate> with TickerProviderStateMixin {
  final _sim = PlayerSim();
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  final _stackKey = GlobalKey();
  final _sleeveKey = GlobalKey();
  final _recordKey = GlobalKey();

  /// Fractional index of the front record in the crate.
  late final _flip = AnimationController.unbounded(vsync: this);
  var _lastIndex = 0;

  /// 0 = crate, 1 = player. Pull-out, flight and fade all hang off this.
  late final _open = AnimationController(vsync: this, duration: const Duration(milliseconds: 2100));
  Rect? _from, _to;

  // Phases of opening, as fractions of [_open].
  static const _riseEnd = 0.25, _pullEnd = 0.45, _flyEnd = 0.85;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
      _last = elapsed;
      _sim.tick(dt);
    })..start();
    _flip.addListener(() {
      final i = _flip.value.round();
      if (i != _lastIndex && i >= 0 && i < albums.length) {
        _lastIndex = i;
        HapticFeedback.selectionClick();
      }
      setState(() {});
    });
    _open.addListener(() {
      // Measure where the pulled-out disc is, just as it starts to fly.
      if (_from == null && _open.value >= _pullEnd) _from = _discRect();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _flip.dispose();
    _open.dispose();
    _sim.dispose();
    super.dispose();
  }

  int get _current => _flip.value.round().clamp(0, albums.length - 1);

  void _drag(double dx) {
    if (_open.value > 0) return;
    _flip.stop();
    final next = _flip.value - dx / 170;
    _flip.value = next.clamp(-0.35, albums.length - 0.65);
  }

  void _settle(double velocity) {
    final target = (_flip.value - velocity / 2200).round().clamp(0, albums.length - 1);
    _flip.animateTo(target.toDouble(), duration: const Duration(milliseconds: 520), curve: Curves.easeOutCubic);
  }

  void _pick(int i) {
    if (_open.value > 0) return;
    _flip.animateTo(i.toDouble(), duration: const Duration(milliseconds: 520), curve: Curves.easeOutCubic);
  }

  void _home() {
    _flip.animateTo(0, duration: const Duration(milliseconds: 900), curve: Curves.easeInOutCubic);
  }

  /// The disc fully pulled out of the front sleeve, in stack coordinates
  /// (the sleeve is lifted and scaled by then, so map its corners).
  Rect? _discRect() {
    final box = _sleeveKey.currentContext?.findRenderObject() as RenderBox?;
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || stack == null) return null;
    final s = box.size.width;
    final local = Rect.fromLTWH(s * 0.03, s * 0.03 - s * 0.55, s * 0.94, s * 0.94);
    return Rect.fromPoints(
      box.localToGlobal(local.topLeft, ancestor: stack),
      box.localToGlobal(local.bottomRight, ancestor: stack),
    );
  }

  Rect? _rectOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || stack == null) return null;
    return box.localToGlobal(Offset.zero, ancestor: stack) & box.size;
  }

  Future<void> _openRecord() async {
    if (_open.value > 0) return;
    await _flip.animateTo(_current.toDouble(), duration: const Duration(milliseconds: 200));
    final to = _rectOf(_recordKey);
    if (to == null) return;
    _from = null; // measured mid-animation, once the record has risen
    _to = to;
    _sim.load(albums[_current]);
    HapticFeedback.lightImpact();
    await _open.forward();
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    _sim.play();
  }

  Future<void> _close() async {
    if (_open.value < 1) return;
    _sim.pause();
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (!mounted) return;
    await _open.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final v = _open.value;
    final rise = (v / _riseEnd).clamp(0.0, 1.0);
    final pull = Curves.easeOutCubic.transform(((v - _riseEnd) / (_pullEnd - _riseEnd)).clamp(0.0, 1.0));
    final fly = Curves.easeInOutCubic.transform(((v - _pullEnd) / (_flyEnd - _pullEnd)).clamp(0.0, 1.0));

    // Background follows the record in front, then the one playing.
    final p = _flip.value.clamp(0.0, albums.length - 1.0);
    final lo = p.floor(), hi = min(lo + 1, albums.length - 1);
    final crateBg = Color.lerp(albums[lo].bg, albums[hi].bg, p - lo)!;
    final bg = Color.lerp(crateBg, _sim.album.bg, fly)!;

    return Scaffold(
      backgroundColor: bg,
      body: GrainBackground(
        color: bg,
        child: Stack(
          key: _stackKey,
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              ignoring: v > 0,
              child: Opacity(
                opacity: 1 - fly,
                child: Transform.translate(
                  offset: Offset(0, fly * 80),
                  child: CrateView(
                    page: _flip.value,
                    pull: v <= _pullEnd ? pull : 0, // the flying disc takes over after this
                    rise: rise,
                    sleeveKey: _sleeveKey,
                    onDragUpdate: _drag,
                    onDragEnd: _settle,
                    onOpen: _openRecord,
                    onPick: _pick,
                    onHome: _home,
                  ),
                ),
              ),
            ),
            IgnorePointer(
              ignoring: v < 1,
              child: Opacity(
                opacity: fly,
                child: PlayerView(
                  sim: _sim,
                  recordKey: _recordKey,
                  showRecord: v >= _flyEnd,
                  onBack: _close,
                ),
              ),
            ),
            // The disc in flight from the sleeve to the platter.
            if (_from != null && _to != null && v > _pullEnd && v < _flyEnd)
              Positioned.fromRect(
                rect: Rect.lerp(_from, _to, fly)!,
                child: ListenableBuilder(
                  listenable: _sim,
                  builder: (_, _) => Record(art: _sim.album.art, angle: _sim.angle + fly * pi),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
