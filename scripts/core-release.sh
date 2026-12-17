#!/bin/sh
here=$(cd "$(dirname "$0")" && pwd) || exit 1
cd "${AMR_GUARD_ROOT:-$here/..}" || exit 1
command -v swift >/dev/null 2>&1 || exec "$here/skip-step.sh" "core-release: no swift, skipped"
cases=Tests/MustNotCompile
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
mkdir -p "$tmpdir/pkg/Backroom" || exit 1
cp Package.swift "$tmpdir/pkg/" && cp -R Backroom/Core "$tmpdir/pkg/Backroom/Core" || exit 1
root=$PWD
cd "$tmpdir/pkg" || exit 1
sed -i.bak '/testTarget/d' Package.swift && rm -f Package.swift.bak
# SwiftPM on macOS colours diagnostics even into a file; drop the colour codes so 'error: ' matches.
nocolour() { perl -pi -e 's/\e\[[0-9;]*m//g' "$1"; }
swift build -c release --scratch-path "$tmpdir/build" -Xswiftc -warnings-as-errors > "$tmpdir/clean.log" 2>&1 || {
  echo "core-release: Backroom/Core does not build the way Release builds it (-c release, no DEBUG):"
  nocolour "$tmpdir/clean.log"
  grep -E 'error:' "$tmpdir/clean.log" | sort -u | head -20; exit 1
}
rows=$(awk -F'\t' '$3 == "release" { print $1 }' "$root/$cases/expected.tsv" 2>/dev/null)
[ -n "$rows" ] || { echo "core-release: expected.tsv has no release row, so nothing proves a stopped name in Release-only code fails"; exit 1; }
mkdir -p Backroom/Core/MustNotCompile
for name in $rows; do
  [ -f "$root/$cases/$name" ] || { echo "core-release: expected.tsv names $name, which is missing"; exit 1; }
  cp "$root/$cases/$name" Backroom/Core/MustNotCompile/
done
swift build -c release --scratch-path "$tmpdir/build" > "$tmpdir/snippets.log" 2>&1 && { echo "core-release: Core built in Release with the release snippets; each must fail"; exit 1; }
nocolour "$tmpdir/snippets.log"
bad=0
for name in $rows; do
  want=$(awk -F'\t' -v n="$name" '$1 == n { print $2 }' "$root/$cases/expected.tsv")
  grep -F "/MustNotCompile/$name:" "$tmpdir/snippets.log" | grep -F "error: $want" >/dev/null || { echo "core-release: $name did not fail in Release with: $want"; bad=1; }
done
[ $bad = 0 ] || exit 1
echo "core-release: Core builds in Release; $(echo $rows | wc -w | tr -d ' ') Release-only snippets fail with their named errors"
