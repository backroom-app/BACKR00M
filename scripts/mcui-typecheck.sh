#!/bin/zsh
# Typechecks the ported Now Playing files (Views/MCUI) for iPhone with the given -D flags.
# Usage: scripts/mcui-typecheck.sh [FLAG ...]   e.g. scripts/mcui-typecheck.sh MCUI_NEEDS_NPVM
# Prints the error lines; exit 0 = no errors.
set -uo pipefail
cd "${0:A:h}/.."
locks="${${TMPDIR:-/tmp}:A}/mcui-typecheck"
mkdir -p "$locks"
if [[ -z "${MCUI_TC_SLOT:-}" ]]; then
  while true; do
    for i in 1 2; do
      MCUI_TC_SLOT=$i lockf -k -t 0 "$locks/slot$i" "${0:A}" "$@" 2>/dev/null
      rc=$?
      [[ $rc -ne 75 ]] && exit $rc
    done
    sleep 3
  done
fi
snap="$locks/snap$MCUI_TC_SLOT"
mkdir -p "$snap"
sources=(AppleMusicReplica/Views/MCUI/*.swift AppleMusicReplica/Backend/Support/PrivateSymbol.swift)
cp "${sources[@]}" "$snap/"
copies=(); for f in "${sources[@]}"; do copies+=("$snap/${f:t}"); done
D=(); for f in "$@"; do D+=(-D "$f"); done
out=$(taskpolicy -b xcrun swiftc -typecheck -sdk "$(xcrun --sdk iphoneos --show-sdk-path)" -target arm64-apple-ios26.0 \
  -F Stubs -module-name Backroom -parse-as-library -import-objc-header AppleMusicReplica/Vitrine/Vitrine-Bridging-Header.h \
  "${D[@]}" "${copies[@]}" 2>&1 | grep -E "error:" | sed "s|$snap/|AppleMusicReplica/Views/MCUI/|g")
[[ -z "$out" ]] && exit 0
print -r -- "$out"; exit 1
