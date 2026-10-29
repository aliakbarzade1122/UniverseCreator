#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if command -v godot >/dev/null 2>&1; then engine=godot
elif command -v godot4 >/dev/null 2>&1; then engine=godot4
else echo 'Godot 4.7.2 Stable Standard not found. Import project.godot in the official editor.' >&2; exit 127
fi
version="$($engine --version)"
if [[ "$version" != 4.7.2.stable* ]]; then
  echo "Expected Godot 4.7.2 Stable, found $version" >&2
  exit 1
fi
exec "$engine" --path . "$@"
