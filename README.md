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
```

## Demos

| id | What it shows |
|---|---|
| `ai_assistant` | AI assistant "Halo": a living, iridescent orb. Hold the mic (or tap the orb) to talk: it swells to the centre and your words appear as you speak; let go and it flies up into the header while it thinks, the answer streams in and builds into cards: weekend forecast + plan timeline, a spending donut with a budget you can set, a map where pins drop and the route draws to the restaurant you pick, then book. Typed questions work too. The pencil or the wordmark starts a new chat |
| `vinyl_crate` | Vintage music player: the library is a wooden crate of parody records you flip through (drag down), tap one and the disc slides out of its sleeve and flies onto a walnut turntable, the platter spins up and the tone arm drops the needle. Scratch the record with a finger, drag the arm to scrub, VU meters bounce with the volume knob, lyrics type out, up-next cassettes. Silent: add music in the edit. Chevron puts the record back, wordmark returns to the first one |
| `cinema_tickets` | Movie tickets: 3D carousel of drawn posters over a blurred backdrop, poster flies into the booking page, pick a date and showtime (taken seats ripple across the hall), tap seats in a curved hall to pop them in the film's colour, pay button morphs to a check, ticket prints out of a slot and the stub tears off when you drag it. ✕ or "Book another film" resets |
| `wardrobe_rail` | E-shop where the catalogue is a clothing rail: swipe it and every hanger swings, tap a piece and it lifts off into its product page (drag to swing, recolour, size, add-to-bag fly), then bag (quantities, swipe to remove, free-shipping meter) and checkout to an order confirmation. Tap the wordmark to reset |
| `neon_bank` | Bank app from 2100: hold-the-orb unlock with flash, holographic card (drag to tilt, tap to flip), balance that scrambles in, contacts orbiting in 3D, keypad, slide to send, success burst |

`cinema_tickets`, `vinyl_crate` and `ai_assistant` use `google_fonts`. The fonts download on first launch,
so the device needs internet once; after that they are cached.

### `wardrobe_rail` brand files

Out of the box it uses a typed wordmark and drawn garments. To use a real logo or product
photos, drop your own files in (transparent PNGs). They are gitignored and never committed:

- `assets/wardrobe_rail/logo.png`: the wordmark, dark on transparent
- `assets/wardrobe_rail/products/<slug>_<colour>.png`: a cut-out per colour (0–3), or
  `<slug>.png` for all colours. Slugs: `coat`, `puffer`, `hoodie`, `tee`, `shirt`,
  `slip_dress`, `knit_dress`

With a single `<slug>.png`, swatch 0 shows the photo as shot and the other swatches recolour it.

To cut garments out of ordinary photos, name the raw files by slug (`coat.jpg`, `tee_2.png` …)
in a folder and run `swift scripts/prep_garments.swift <folder>`. It uses macOS Vision subject
lifting (offline) and writes trimmed transparent PNGs into `assets/wardrobe_rail/products/`.

Then restart the app (a hot reload does not pick up new assets).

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
