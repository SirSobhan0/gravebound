#!/usr/bin/env bash
# Export Gravebound to the web build folder.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
godot --headless --path . --export-release "Web" build/index.html
ls -la build
