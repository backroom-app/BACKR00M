#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
python3 scripts/code-map.py --write "${CODE_MAP_ROOT:-.}" || exit 1
python3 scripts/design-map.py --write || exit 1
echo "maps written: docs/map/ and docs/DESIGN-MAP.md (generated, not in git)"
