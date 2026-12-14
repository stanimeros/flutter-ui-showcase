import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Everything that moves on the turntable, stepped once per frame: platter
/// speed and angle, scratching, tone arm, song position and the VU needles.
class PlayerSim extends ChangeNotifier {
  static const rpm33 = 33.3 * 2 * pi / 60;

  Album album = albums.first;
  int track = 0;
  double position = 0;
  bool playing = false;
  double _playingFor = 0;

  double angle = 0;
  double omega = 0;
  bool scratching = false;
  double _scratchSpeed = 0;

  /// Tone arm: 0 = resting, 1 = needle down. [arm] is song progress 0…1,
  /// smoothed so the arm glides when you skip.
  double drop = 0;
  double arm = 0;
  bool armDragging = false;

  double volume = 0.7;
  double vuL = 0, vuR = 0;
  double _vL = 0, _vR = 0;
  double time = 0;
  final _rnd = Random();

  Track get current => album.tracks[track];
  bool get needleDown => drop > 0.97;

  void load(Album a) {
    album = a;
    track = 0;
    position = 0;
    arm = 0;
  }

  void play() {
    if (!playing) _playingFor = 0;
    playing = true;
  }

  void pause() => playing = false;

  void skip(int by) {
    track = (track + by) % album.tracks.length;
    position = 0;
  }

  void jumpTo(int i) {
    track = i;
    position = 0;
  }

  /// Scratch: the finger turned the disc by [delta] radians in [dt] seconds.
  void scratchBy(double delta, double dt) {
    angle += delta;
    _scratchSpeed = dt > 0 ? delta / dt : 0;
    omega = _scratchSpeed;
  }

  void seek(double progress) {
    arm = progress.clamp(0, 1);
    position = arm * current.seconds;
  }

  void tick(double dt) {
    time += dt;
    if (playing) _playingFor += dt;

    // Platter spins up first, then the needle goes down.
    final dropWant = playing && _playingFor > 0.5 ? 1.0 : 0.0;
    drop += (dropWant - drop) * min(1, dt * (dropWant > drop ? 3.2 : 6));

    if (!scratching) {
      final want = playing ? rpm33 : 0.0;
      omega += (want - omega) * min(1, dt * (want > omega ? 1.8 : 1.4));
      angle += omega * dt;
      _scratchSpeed *= exp(-8 * dt);
    }

    if (playing && needleDown && !armDragging && !scratching) {
      position += dt * (omega / rpm33).clamp(0.0, 1.0);
      if (position >= current.seconds) skip(1);
    }
    if (!armDragging) {
      arm += (position / current.seconds - arm) * min(1, dt * 5);
    }

    // VU needles: a fake signal shaped like music, scaled by volume.
    final on = needleDown && !armDragging ? (omega / rpm33).clamp(0.0, 1.3) : 0.0;
    final beat = pow(max(0, sin(time * 2 * pi * 2.05)), 6).toDouble();
    double signal(double phase) =>
        (0.38 + 0.22 * beat + 0.12 * sin(time * 7.3 + phase) + 0.1 * sin(time * 17.1 + phase * 2) + _rnd.nextDouble() * 0.08) *
            volume *
            1.25 *
            on +
        min(0.6, _scratchSpeed.abs() * 0.04);
    _vL += (120 * (signal(0) - vuL) - 14 * _vL) * dt;
    _vR += (120 * (signal(1.3) - vuR) - 14 * _vR) * dt;
    vuL = (vuL + _vL * dt).clamp(0.0, 1.05);
    vuR = (vuR + _vR * dt).clamp(0.0, 1.05);

    notifyListeners();
  }
}
