# flutter-ui-showcase

Modern mobile UI concepts built in Flutter, made to be shown off: reels and posts for social
media, and a portfolio to present our work. Concepts range from single components to short
multi-screen flows (banking, onboarding, sign-up/login, micro-interactions…). Each one is
self-contained with no assets. The app opens on a gallery screen; tap a concept to open it.

Concepts are recorded by using them for real on the simulator or a device, so they are fully
interactive. Backlog of concepts: [IDEAS.md](IDEAS.md).

## Run

```bash
flutter run                                   # gallery of all demos (tap one to open it)
flutter run --dart-define=DEMO=<id>           # one demo full screen, no status bar
scripts/record.sh <id> 10                     # record 10 s on the iOS Simulator → 9:16 reel
```

`record.sh` boots the simulator (`DEVICE`, default `iPhone 17`), launches the demo, records with
`simctl io recordVideo`, and writes to `recordings/` (gitignored):

- `<id>_<time>_raw.mp4` — the full simulator screen
- `<id>_<time>_reel.mp4` — 1080×1920, 60 fps, center-cropped. The crop trims ~10% from the top
  and bottom, so keep important content away from the screen edges.

The raw file can go straight into a phone mockup in [reelwright](../reelwright) for captions,
music and SFX.

## Demos

| id | What it shows |
|---|---|
| `banking_2100` | Bank app from 2100: hold-the-orb unlock with flash, holographic card (drag to tilt, tap to flip), balance that scrambles in, contacts orbiting in 3D, keypad, slide to send, success burst |

## Adding a demo

1. `lib/demos/<id>/` — one folder per mini project. The entry widget lives in
   `lib/demos/<id>/<id>.dart`; its screens and components go next to it
   (e.g. `screens/`, `widgets/`). Self-contained: no imports from other demo folders, no
   assets or packages unless needed.
   It should be fully interactive. Auto-play is optional (handy for single animations that are
   recorded hands-free).
2. Register it at the top of `demos` in `lib/demos/registry.dart`.
3. Add a row to the table above.
4. `flutter analyze`, then `flutter run --dart-define=DEMO=<id>` to check it.

The app uses `package:material_ui` (Flutter's split-out Material library), not
`package:flutter/material.dart`. Avoid third-party UI packages built on the old import: they
crash at runtime under `material_ui`.

## License

MIT, see [LICENSE](LICENSE).
