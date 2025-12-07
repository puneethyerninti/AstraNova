#!/usr/bin/env bash
set -euo pipefail

# applied-by-copilot-fix-mkosi-boot

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
CONFIG="$ROOT_DIR/linux-setup/mkosi.yaml"

if [[ ! -f "$CONFIG" ]]; then
    echo "Cannot find $CONFIG" >&2
    exit 1
fi

timestamp=$(date -u +%Y%m%dT%H%M%SZ)
backup="$CONFIG.bak.$timestamp"
cp "$CONFIG" "$backup"

tmp=$(mktemp)
cleanup() {
    rm -f "$tmp"
}
trap cleanup EXIT

python3 - "$CONFIG" "$tmp" <<'PY'
from __future__ import annotations
import sys
from pathlib import Path

config_path = Path(sys.argv[1])
tmp_path = Path(sys.argv[2])

lines = config_path.read_text().splitlines()

def remove_tools_section(data):
    out = []
    i = 0
    while i < len(data):
        line = data[i]
        stripped = line.strip()
        if stripped.startswith('[') and stripped.endswith(']'):
            name = stripped[1:-1].strip().lower()
            if name == 'tools':
                j = i + 1
                has_tools_tree = False
                while j < len(data):
                    next_line = data[j]
                    next_stripped = next_line.strip()
                    if next_stripped.startswith('[') and next_stripped.endswith(']'):
                        break
                    if next_stripped.lower().startswith('toolstree='):
                        has_tools_tree = True
                    j += 1
                if has_tools_tree:
                    i = j
                    while i < len(data) and data[i].strip() == '':
                        i += 1
                    continue
        out.append(line)
        i += 1
    return out


def ensure_section_bounds(data, section):
    section = section.lower()
    start = None
    end = None
    for idx, line in enumerate(data):
        stripped = line.strip()
        if stripped.startswith('[') and stripped.endswith(']'):
            name = stripped[1:-1].strip().lower()
            if start is None:
                if name == section:
                    start = idx
            else:
                end = idx
                break
    if start is not None and end is None:
        end = len(data)
    return start, end


lines = remove_tools_section(lines)


def ensure_output_settings(data):
    start, end = ensure_section_bounds(data, 'output')
    if start is None:
        insertion = ['[Output]', 'Bootable=no', 'BootableSystemd=false', '']
        return insertion + data
    body = data[start + 1:end]
    trailing = []
    while body and body[-1].strip() == '':
        trailing.insert(0, body.pop())
    filtered = [ln for ln in body if not ln.strip().lower().startswith(('bootable=', 'bootablesystemd='))]
    filtered += ['Bootable=no', 'BootableSystemd=false']
    filtered += trailing
    return data[:start + 1] + filtered + data[end:]


lines = ensure_output_settings(lines)


def ensure_bootloader(data):
    start, end = ensure_section_bounds(data, 'bootloader')
    if start is None:
        if data and data[-1].strip() != '':
            data = data + ['']
        data = data + ['[Bootloader]', 'Enabled=no', '']
        return data
    body = data[start + 1:end]
    trailing = []
    while body and body[-1].strip() == '':
        trailing.insert(0, body.pop())
    found = False
    new_body = []
    for line in body:
        stripped = line.strip()
        if stripped.lower().startswith('enabled='):
            if not found:
                new_body.append('Enabled=no')
                found = True
            continue
        new_body.append(line)
    if not found:
        new_body.insert(0, 'Enabled=no')
    new_body += trailing
    return data[:start + 1] + new_body + data[end:]


lines = ensure_bootloader(lines)

signature = '# applied-by-copilot-fix-mkosi-boot'
if signature not in lines:
    if lines and lines[-1].strip() != '':
        lines.append('')
    lines.append(signature)

tmp_path.write_text('\n'.join(lines) + '\n')
PY

mv "$tmp" "$CONFIG"

echo "Diff against backup:"
diff -u "$backup" "$CONFIG" || true

pushd "$ROOT_DIR/linux-setup" >/dev/null
mkosi build |& tee "$ROOT_DIR/mkosi-build.log"
popd >/dev/null

if grep -qi 'ukify' "$ROOT_DIR/mkosi-build.log"; then
    echo "mkosi build output still references ukify" >&2
    exit 2
fi

echo "mkosi build completed without ukify references."
