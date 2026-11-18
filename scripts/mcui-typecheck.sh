#!/bin/zsh
# Typechecks the ported Now Playing files (Views/MCUI) for iPhone with the given -D flags.
# Usage: scripts/mcui-typecheck.sh [FLAG ...]   e.g. scripts/mcui-typecheck.sh MCUI_NEEDS_NPVM
# Prints the error lines; exit 0 = no errors.
set -uo pipefail
cd "${0:A:h}/.."
D=(); for f in "$@"; do D+=(-D "$f"); done
out=$(taskpolicy -b xcrun swiftc -typecheck -sdk "$(xcrun --sdk iphoneos --show-sdk-path)" -target arm64-apple-ios26.0 \
  -F Stubs -module-name Backroom -parse-as-library -import-objc-header AppleMusicReplica/Vitrine/Vitrine-Bridging-Header.h \
  "${D[@]}" AppleMusicReplica/Views/MCUI/*.swift 2>&1 | grep -E "error:")
[[ -z "$out" ]] && exit 0
print -r -- "$out"; exit 1
