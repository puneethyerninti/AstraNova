#!/usr/bin/env bash
# Convenience harness to build/run AstraNova and capture controller logs (related: SDLController.cpp, Main.qml).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}" )/.." && pwd)"
BUILD_DIR="$ROOT_DIR/build"
LOG_FILE="$ROOT_DIR/astranova-controls.log"
APP_BIN="$BUILD_DIR/src/launcher/astranova"

cmake -S "$ROOT_DIR" -B "$BUILD_DIR" -G Ninja
cmake --build "$BUILD_DIR" -j

if [[ ! -x "$APP_BIN" ]]; then
    APP_BIN="$BUILD_DIR/astranova"
fi

rm -f "$LOG_FILE"
: > "$LOG_FILE"

export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-wayland}"
export DISPLAY="${DISPLAY:-:0}"
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-0}"

timeout --kill-after=5s 120s "$APP_BIN" >"$LOG_FILE" 2>&1 &
APP_PID=$!
sleep 1
tail -f "$LOG_FILE" &
TAIL_PID=$!

wait $APP_PID || true
sleep 1
kill "$TAIL_PID" >/dev/null 2>&1 || true

echo "Logs written to $LOG_FILE"
