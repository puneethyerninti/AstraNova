# AstraNova Launcher

Minimal Qt Quick + SDL2 launcher shell for experimenting with userland UX.

## Requirements
- Qt 6 (Quick, QuickControls2, Qml, Gui)
- SDL2
- Ninja, CMake 3.21+, a C++17 compiler
- (Optional) mkosi + debootstrap + `gh` CLI for packaging and release helpers

Run `scripts/dev_setup.sh` on Ubuntu/WSLg to install typical dependencies.

## Build & Run (WSL/Ubuntu)
```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build
./build/src/launcher/astranova
```
Or invoke `./scripts/run_local.sh` to build and launch with a DISPLAY sanity check.

## Assets
The launcher expects `assets/icons/game_placeholder.png`. Generate it once with ImageMagick:
```bash
convert -size 128x128 xc:gray assets/icons/game_placeholder.png
```

## Packaging Helpers
- `linux-setup/systemd/astranova.service` autostarts the launcher for user `astranova`.
- `linux-setup/mkosi.yaml`, `linux-setup/build_iso.sh`, and `ci/make_rootfs.sh` provide mkosi/debootstrap flows.
- `tools/publish_release.sh` wraps release automation via GitHub CLI.

## CI
`.github/workflows/build-and-release.yml` builds on every push to `main`, uploads artifacts, and publishes releases on tag pushes.
