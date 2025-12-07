#!/usr/bin/env bash
# Wrapper that prefers mkosi for image creation but falls back to debootstrap helpers.
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
MKOSI_YAML="$ROOT_DIR/linux-setup/mkosi.yaml"

if command -v mkosi >/dev/null 2>&1; then
  echo "mkosi detected; building image via $MKOSI_YAML"
  mkosi --config "$MKOSI_YAML" "$@"
else
  cat <<'MSG'
mkosi is not installed; falling back to the debootstrap workflow.
1. Ensure debootstrap + qemu-user-static packages are installed.
2. Run ci/make_rootfs.sh to build a minimal rootfs under rootfs/.
3. Copy build/src/launcher/astranova into rootfs/usr/bin/astranova and bundle configs.
MSG
  "$ROOT_DIR/ci/make_rootfs.sh"
fi
