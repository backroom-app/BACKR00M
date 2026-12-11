#!/bin/sh
here=$(cd "$(dirname "$0")" && pwd) || exit 1
cd "${AMR_GUARD_ROOT:-$here/..}" || exit 1
command -v swiftc >/dev/null 2>&1 || exec "$here/skip-step.sh" "swift-parse: no swiftc, skipped"
out=$(find Backroom -name '*.swift' -print0 | xargs -0 -n 40 -P 8 swiftc -parse 2>&1)
code=$?
errors=$(printf '%s\n' "$out" | grep -E '^[^ ].*: error: ')
if [ $code -ne 0 ] || [ -n "$errors" ]; then
  echo "Every Swift file under Backroom must parse (swiftc -parse):"
  printf '%s\n' "${errors:-$out}" | head -40
  exit 1
fi
