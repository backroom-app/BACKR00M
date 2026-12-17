#!/bin/sh
here=$(cd "$(dirname "$0")" && pwd) || exit 1
cd "${AMR_GUARD_ROOT:-$here/..}" || exit 1
command -v swift >/dev/null 2>&1 || exec "$here/skip-step.sh" "core-package: no swift, skipped"
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
scratch=${AMR_CORE_SCRATCH:-$tmpdir/build}
swift build --scratch-path "$scratch" -Xswiftc -warnings-as-errors > "$tmpdir/build.log" 2>&1 || {
  echo "Backroom/Core must build with Foundation alone (swift build):"
  grep -E 'error:' "$tmpdir/build.log" | sort -u | head -40
  tail -5 "$tmpdir/build.log"
  exit 1
}
[ -d Tests/BackroomCoreTests ] || exit 0
swift test --scratch-path "$scratch" -Xswiftc -warnings-as-errors > "$tmpdir/test.log" 2>&1
code=$?
ran=$(sed -n 's/.*Test run with \([0-9][0-9]*\) tests\{0,1\} .*/\1/p' "$tmpdir/test.log" | tail -1)
if [ $code -ne 0 ] || [ "${ran:-0}" -eq 0 ]; then
  echo "Backroom/Core tests (swift test) failed or ran nothing:"
  grep -E 'error:|recorded an issue|✘|^ *↳ ' "$tmpdir/test.log" | grep -vE '↳ (Testing Library Version|Target Platform)' | head -60
  tail -5 "$tmpdir/test.log"
  exit 1
fi
echo "core-package: $ran tests passed"
