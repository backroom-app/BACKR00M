#!/bin/sh
cd "$(dirname "$0")/../.." || exit 1
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
printf '%s\n' 'while pgrep -f "sign-install|xcodebuild" >/dev/null; do sleep 3; done' > "$t/bad.sh"
scripts/no-build-wait-loops.sh "$t" >/dev/null && { echo "no-build-wait-loops guard missed a pgrep wait"; exit 1; }
printf '%s\n' 'scripts/sign-install.sh' > "$t/bad.sh"
scripts/no-build-wait-loops.sh "$t" >/dev/null || { echo "no-build-wait-loops guard flagged a plain install"; exit 1; }
exit 0
