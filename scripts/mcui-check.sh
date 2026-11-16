#!/bin/zsh
# Structure check: our ported MCUI view/modifier bodies must compile to the same type as Apple's MediaCoreUI.
# Ours: compiled for macOS with -D MCUI_CHECK, Body types printed at runtime.
# Apple's: Body witness from the iOS 27 shared cache (reverse/dsc-tools/bodytype.py, needs the local cache + capstone venv).
# Exit 0 = all match. Usage: scripts/mcui-check.sh [path-to-python-with-capstone]
set -euo pipefail
cd "${0:A:h}/.."
PY=${1:-${MCUI_PY:-python3}}
TMP=$(mktemp -d); trap 'rm -rf $TMP' EXIT

xcrun --sdk macosx swiftc -D MCUI_CHECK -module-name MCUICheck -target $(uname -m)-apple-macos14 -Onone \
  AppleMusicReplica/Views/MCUI/MCUIArtwork.swift AppleMusicReplica/Views/MCUI/MCUIArtworkModifiers.swift \
  scripts/mcui-check/main.swift -o $TMP/check
$TMP/check > $TMP/ours.raw

# Drop module/namespace prefixes and private-context markers so both sides use bare type names.
sed -E 's/\(unknown context at \$[0-9a-f]+\)\.//g; s/(MCUICheck|SwiftUI|Swift|CoreGraphics|MCUI)\.//g' $TMP/ours.raw > $TMP/ours
cut -f1 $TMP/ours | xargs "$PY" reverse/dsc-tools/bodytype.py > $TMP/apple

fail=0
while IFS=$'\t' read -r name ours; do
  apple=$(grep "^$name	" $TMP/apple | cut -f2-)
  if [[ "$ours" == "$apple" ]]; then echo "MATCH     $name"
  else echo "MISMATCH  $name"; echo "  apple: $apple"; echo "  ours:  $ours"; fail=1; fi
done < $TMP/ours
exit $fail
