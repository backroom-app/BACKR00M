#!/bin/sh
here=$(cd "$(dirname "$0")" && pwd) || exit 1
cd "${AMR_GUARD_ROOT:-$here/..}" || exit 1
command -v swift >/dev/null 2>&1 || exec "$here/skip-step.sh" "must-not-compile: no swift, skipped"
cases=Tests/MustNotCompile
[ -s "$cases/expected.tsv" ] || { echo "must-not-compile: $cases/expected.tsv is missing or empty"; exit 1; }
shadows=Backroom/Core/Shared/Unavailable.swift
if [ -f "$shadows" ]; then
  for name in $(awk '/@available\(\*, unavailable/ { if (match($0, /\) *(func|typealias|var|let) [A-Za-z_][A-Za-z0-9_]*/)) line = substr($0, RSTART); else getline line; if (match(line, /(func|typealias|var|let) [A-Za-z_][A-Za-z0-9_]*/)) { s = substr(line, RSTART, RLENGTH); sub(/^[a-z]+ /, "", s); print s } else print "?unreadable" }' "$shadows"); do
    grep -qE "'$name(\\(\\))?' is unavailable" "$cases/expected.tsv" || { echo "must-not-compile: $name is stopped in $shadows but no row of expected.tsv proves it"; exit 1; }
  done
fi
while IFS='	' read -r name want platform; do
  [ -n "$name" ] || continue
  [ -f "$cases/$name" ] || { echo "must-not-compile: expected.tsv names $name, which is missing"; exit 1; }
done < "$cases/expected.tsv"
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
mkdir -p "$tmpdir/pkg/Backroom" || exit 1
cp Package.swift "$tmpdir/pkg/" && cp -R Backroom/Core "$tmpdir/pkg/Backroom/Core" || exit 1
mkdir -p "$tmpdir/pkg/Backroom/Core/MustNotCompile"
for f in "$cases"/*.swift; do
  name=$(basename "$f")
  grep -q "^$name	" "$cases/expected.tsv" || { echo "must-not-compile: $name has no row in expected.tsv"; exit 1; }
  grep -qE "^$name	.*	(darwin|release)$" "$cases/expected.tsv" && continue
  cp "$f" "$tmpdir/pkg/Backroom/Core/MustNotCompile/$name"
done
cd "$tmpdir/pkg" || exit 1
sed -i.bak '/testTarget/d' Package.swift && rm -f Package.swift.bak
# One compile job for the whole module (-wmo): SwiftPM's default engine on macOS compiles each file
# as its own job and cancels the rest after the first failure, so most snippets' errors went unreported.
swift build --scratch-path "$tmpdir/build" -Xswiftc -wmo > "$tmpdir/build.log" 2>&1 && {
  echo "must-not-compile: Core built with every snippet in Tests/MustNotCompile; each must fail with its named error"
  exit 1
}
# SwiftPM on macOS colours diagnostics even into a file; drop the colour codes so 'error: ' matches.
perl -pi -e 's/\e\[[0-9;]*m//g' "$tmpdir/build.log"
bad=0
grep -E '^/.*: error: ' "$tmpdir/build.log" | grep -v '/MustNotCompile/' | sort -u > "$tmpdir/other"
if [ -s "$tmpdir/other" ]; then
  echo "must-not-compile: errors outside the snippets (Core must build without them):"
  head -20 "$tmpdir/other"; bad=1
fi
linux=0
while IFS='	' read -r name want platform; do
  [ -n "$name" ] || continue
  [ "$platform" = darwin ] || [ "$platform" = release ] && continue
  linux=$((linux + 1))
  [ -f "$OLDPWD/$cases/$name" ] || { echo "must-not-compile: expected.tsv names $name, which is missing"; bad=1; continue; }
  grep -F "/MustNotCompile/$name:" "$tmpdir/build.log" | grep -F "error: $want" >/dev/null || {
    echo "must-not-compile: $name did not fail with: $want"
    grep -F "/MustNotCompile/$name:" "$tmpdir/build.log" | grep 'error:' | head -3
    bad=1
  }
done < "$OLDPWD/$cases/expected.tsv"
[ $bad = 0 ] || exit 1
echo "must-not-compile: $linux snippets fail with their named errors (rows marked darwin run in must-not-compile-ios.sh)"
