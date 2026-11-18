#!/bin/zsh
# Typechecks the ported Now Playing files (Views/MCUI) for iPhone with the given -D flags.
# Usage: scripts/mcui-typecheck.sh [FLAG ...]   e.g. scripts/mcui-typecheck.sh MCUI_NEEDS_NPVM
# Prints the error lines; exit 0 = no errors.
set -uo pipefail
cd "${0:A:h}/.."
D=(); for f in "$@"; do D+=(-D "$f"); done
locks="${TMPDIR:-/tmp}/mcui-typecheck-slots"; mkdir -p "$locks"
slot=""
until [[ -n "$slot" ]]; do
  for i in 1 2 3 4; do
    if mkdir "$locks/$i" 2>/dev/null; then slot="$locks/$i"; break; fi
  done
  [[ -z "$slot" ]] && sleep 3
done
snap=$(mktemp -d)
trap 'rmdir "$slot" 2>/dev/null; rm -rf "$snap"' EXIT INT TERM
cp AppleMusicReplica/Views/MCUI/*.swift "$snap/"
out=$(taskpolicy -b xcrun swiftc -typecheck -sdk "$(xcrun --sdk iphoneos --show-sdk-path)" -target arm64-apple-ios26.0 \
  -F Stubs -module-name Backroom -parse-as-library -import-objc-header AppleMusicReplica/Vitrine/Vitrine-Bridging-Header.h \
  "${D[@]}" "$snap"/*.swift 2>&1 | grep -E "error:" | sed "s|$snap/|AppleMusicReplica/Views/MCUI/|g")
[[ -z "$out" ]] && exit 0
print -r -- "$out"; exit 1
