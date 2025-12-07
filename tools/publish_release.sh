#!/usr/bin/env bash
# Uses the GitHub CLI to create a release and upload launcher artifacts.
set -euo pipefail

if ! command -v gh >/dev/null 2>&1; then
  echo "gh CLI not found. Install it from https://cli.github.com/" >&2
  exit 1
fi

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <tag> <artifact-path>" >&2
  exit 1
fi

TAG=$1
ARTIFACT=$2
shift 2

if [[ ! -f "$ARTIFACT" ]]; then
  echo "Artifact $ARTIFACT does not exist." >&2
  exit 1
fi

gh release view "$TAG" >/dev/null 2>&1 || gh release create "$TAG" "$ARTIFACT" "$@" --title "AstraNova $TAG" --notes "Automated release"
gh release upload "$TAG" "$ARTIFACT" "$@" --clobber
