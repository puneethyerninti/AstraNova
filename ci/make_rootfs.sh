#!/usr/bin/env bash
# Builds a minimal Ubuntu rootfs using debootstrap and stages the launcher binary.
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
ROOTFS_DIR=${ROOT_DIR}/rootfs
SUITE=${DEBOOTSTRAP_SUITE:-noble}
MIRROR=${DEBOOTSTRAP_MIRROR:-http://archive.ubuntu.com/ubuntu}
LAUNCHER_BIN=${ROOT_DIR}/build/src/launcher/astranova

if [[ ! -x "$LAUNCHER_BIN" ]]; then
  echo "Launcher not found at $LAUNCHER_BIN. Build it first." >&2
  exit 1
fi

if [[ ! -d "$ROOTFS_DIR" ]]; then
  sudo debootstrap --variant=minbase "$SUITE" "$ROOTFS_DIR" "$MIRROR"
else
  echo "Rootfs already exists at $ROOTFS_DIR; reusing."
fi

sudo chroot "$ROOTFS_DIR" apt-get update
sudo chroot "$ROOTFS_DIR" apt-get install -y --no-install-recommends \
  libqt6qml6 libqt6quick6 libqt6quickcontrols2-6 libqt6gui6 libsdl2-2.0-0 ca-certificates

sudo install -Dm755 "$LAUNCHER_BIN" "$ROOTFS_DIR/usr/bin/astranova"
sudo install -Dm644 "$ROOT_DIR/linux-setup/systemd/astranova.service" "$ROOTFS_DIR/lib/systemd/system/astranova.service"
sudo chroot "$ROOTFS_DIR" systemctl enable astranova.service || true

echo "Rootfs ready under $ROOTFS_DIR"
