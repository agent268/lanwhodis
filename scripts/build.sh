#!/usr/bin/env bash
# Build LanWhodis for Linux / SteamOS desktop mode (PyInstaller, one folder + tar.gz).
# Usage: scripts/build.sh [--clean] [--no-tests]
set -euo pipefail
cd "$(dirname "$0")/.."
[ -d .venv ] || python3 -m venv .venv
PY=.venv/bin/python
$PY -m pip install -q -e ".[gui,dev,build]"
[[ " $* " == *" --no-tests "* ]] || $PY -m pytest -q
[[ " $* " == *" --clean "* ]] && rm -rf build dist
$PY -m PyInstaller --noconfirm lanwhodis.spec
dist/LanWhodis/lanwhodis-cli --check-rules >/dev/null
v=$($PY -c "from importlib.metadata import version; print(version('lanwhodis'))")
tar -C dist -czf "dist/LanWhodis-$v-linux64.tar.gz" LanWhodis
echo "built: dist/LanWhodis/LanWhodis  (archive: dist/LanWhodis-$v-linux64.tar.gz)"
