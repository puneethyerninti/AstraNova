#!/usr/bin/env bash
# Convenience script that builds (Ninja) and runs the launcher under WSLg/X11.
export QML2_IMPORT_PATH=/usr/lib/x86_64-linux-gnu/qt6/qml
export QT_PLUGIN_PATH=/usr/lib/x86_64-linux-gnu/qt6/plugins


set -euo pipefail

BUILD_DIR=${BUILD_DIR:-build}
CMAKE_BUILD_TYPE=${CMAKE_BUILD_TYPE:-RelWithDebInfo}

if [[ -z "${DISPLAY:-}" ]]; then
  export DISPLAY=:0
  echo "DISPLAY was unset; defaulted to :0"
fi

cmake -S . -B "$BUILD_DIR" -G Ninja -DCMAKE_BUILD_TYPE="${CMAKE_BUILD_TYPE}" "$@"
cmake --build "$BUILD_DIR"

LAUNCHER_PATH="$BUILD_DIR/src/launcher/astranova"

if [[ ! -x "$LAUNCHER_PATH" ]]; then
  echo "Launcher binary not found at $LAUNCHER_PATH" >&2
  exit 1
fi

echo "Starting $LAUNCHER_PATH"
"$LAUNCHER_PATH"
