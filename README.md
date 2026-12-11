# flutter-ui-showcase

A gallery of mobile UI pieces built in Flutter: animations, micro-interactions, onboarding
flows, forms and more. Each piece is a single self-contained widget with no assets, so you can
copy it into a real app. The app opens on a gallery screen; tap a piece to see it full screen.

Every piece also auto-plays and loops, so it can be screen-recorded as a reel without touches.

## Run

```bash
flutter run                                   # gallery of all demos (tap one to open it)
flutter run --dart-define=DEMO=like_burst     # one demo full screen, no status bar
scripts/record.sh like_burst 10               # record 10 s on the iOS Simulator → 9:16 reel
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
| `onboarding_flow` | 3 auto-advancing pages, background color morph, parallax text, pill indicator, button that grows into "Get started" |
| `like_burst` | Heart squash and elastic pop, ring + particle burst, rolling like counter |

## Adding a demo

1. `lib/demos/<id>.dart`, one widget, self-contained (no assets or packages unless needed).
   It must **auto-play and loop** (an `AnimationController..repeat()` or a `Timer`); tapping
   may replay it.
2. Register it at the top of `demos` in `lib/demos/registry.dart`.
3. Add a row to the table above.
4. `flutter analyze`, then `flutter run --dart-define=DEMO=<id>` to check it.

The app uses `package:material_ui` (Flutter's split-out Material library), not
`package:flutter/material.dart`. Avoid third-party UI packages built on the old import: they
crash at runtime under `material_ui`.

## License

MIT, see [LICENSE](LICENSE).
