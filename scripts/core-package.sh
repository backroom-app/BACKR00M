#!/bin/sh
here=$(cd "$(dirname "$0")" && pwd) || exit 1
cd "${AMR_GUARD_ROOT:-$here/..}" || exit 1
command -v swift >/dev/null 2>&1 || exec "$here/skip-step.sh" "core-package: no swift, skipped"
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
swift build --scratch-path "$tmpdir" -Xswiftc -warnings-as-errors > "$tmpdir/build.log" 2>&1 || {
  echo "Backroom/Core must build with Foundation alone (swift build):"
  grep -E 'error:' "$tmpdir/build.log" | sort -u | head -40
  tail -5 "$tmpdir/build.log"
  exit 1
}
