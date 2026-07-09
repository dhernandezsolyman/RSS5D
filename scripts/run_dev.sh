#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if command -v godot >/dev/null 2>&1; then
  exec godot --path "$ROOT_DIR" "$@"
fi

if command -v godot4 >/dev/null 2>&1; then
  exec godot4 --path "$ROOT_DIR" "$@"
fi

if [[ -x "/Applications/Godot.app/Contents/MacOS/Godot" ]]; then
  exec "/Applications/Godot.app/Contents/MacOS/Godot" --path "$ROOT_DIR" "$@"
fi

echo "Godot 4 was not found. Install it from https://godotengine.org/download/" >&2
exit 1
