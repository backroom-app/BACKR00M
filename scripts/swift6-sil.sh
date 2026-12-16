#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
command -v swiftc >/dev/null 2>&1 || exec sh scripts/skip-step.sh "SKIP (no compiler): swift6-sil needs swiftc"
exec python3 scripts/swift6-sil/check.py . "$@"
