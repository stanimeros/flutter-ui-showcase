#!/usr/bin/env bash
# Record one demo on the iOS Simulator and export a 1080x1920 (9:16) reel.
#
#   scripts/record.sh <demo-id> [seconds]      e.g. scripts/record.sh banking_2100 10
#
# Env: DEVICE (simulator name, default "iPhone 17").
# Output: recordings/<id>_<timestamp>_raw.mp4 (full simulator screen)
#         recordings/<id>_<timestamp>_reel.mp4 (scaled to 1080 wide, center-cropped to 1920)
set -euo pipefail
cd "$(dirname "$0")/.."

DEMO="${1:?usage: scripts/record.sh <demo-id> [seconds]}"
SECS="${2:-10}"
DEVICE="${DEVICE:-iPhone 17}"
STAMP="$(date +%Y%m%d-%H%M%S)"
RAW="recordings/${DEMO}_${STAMP}_raw.mp4"
REEL="recordings/${DEMO}_${STAMP}_reel.mp4"
LOG="$(mktemp -t flutter-ui-showcase-run)"
mkdir -p recordings

if ! grep -q "id: '$DEMO'" lib/demos/registry.dart; then
  echo "Unknown demo '$DEMO'. Known ids:" >&2
  grep -o "id: '[a-z0-9_]*'" lib/demos/registry.dart | sed "s/id: /  /; s/'//g" >&2
  exit 1
fi

UDID="$(xcrun simctl list devices available | grep -F "$DEVICE (" | head -1 | grep -oE '[0-9A-F-]{36}')"
[ -n "$UDID" ] || { echo "Simulator '$DEVICE' not found" >&2; exit 1; }
xcrun simctl boot "$UDID" 2>/dev/null || true
open -a Simulator 2>/dev/null || true # window is optional, recording is headless
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 \
  --cellularBars 4 --wifiBars 3 >/dev/null 2>&1 || true

echo "Launching ${DEMO} on ${DEVICE}…"
flutter run -d "$UDID" --dart-define=DEMO="$DEMO" >"$LOG" 2>&1 &
FLUTTER_PID=$!
cleanup() { kill "$FLUTTER_PID" 2>/dev/null || true; rm -f "$LOG"; }
trap cleanup EXIT

for _ in $(seq 1 300); do
  grep -q "Flutter run key commands" "$LOG" && break
  if ! kill -0 "$FLUTTER_PID" 2>/dev/null; then cat "$LOG" >&2; exit 1; fi
  sleep 1
done
sleep 2 # let the first frames settle

echo "Recording ${SECS}s…"
xcrun simctl io "$UDID" recordVideo --codec h264 --force "$RAW" >/dev/null 2>&1 &
REC_PID=$!
sleep 1
sleep "$SECS"
kill -INT "$REC_PID"
wait "$REC_PID" 2>/dev/null || true

# Constant 60 fps, 1080 wide, center 9:16 crop (trims status bar and home indicator).
ffmpeg -loglevel error -y -i "$RAW" \
  -vf "fps=60,scale=1080:-2:flags=lanczos,crop=1080:1920" \
  -c:v libx264 -preset slow -crf 16 -pix_fmt yuv420p -movflags +faststart -an "$REEL"

echo "Raw:  $RAW"
echo "Reel: $REEL"
