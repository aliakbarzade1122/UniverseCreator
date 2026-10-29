#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 tests/source_check.py
python3 tests/audit_test.py
if command -v godot >/dev/null 2>&1; then engine=godot
elif command -v godot4 >/dev/null 2>&1; then engine=godot4
else echo 'SKIP: Godot 4.7.2 Stable standard binary not found; no runtime tests executed.'; exit 0
fi
version="$($engine --version)"
if [[ "$version" != 4.7.2.stable* ]]; then
  echo "ERROR: Expected Godot 4.7.2 Stable, got $version" >&2
  exit 1
fi
"$engine" --headless --path . --editor --quit
"$engine" --headless --path . --script res://tests/workflow_test.gd
"$engine" --headless --path . --script res://tests/v2_workflow_test.gd
