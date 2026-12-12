#!/bin/sh
here=$(cd "$(dirname "$0")" && pwd) || exit 1
cd "${AMR_GUARD_ROOT:-$here/..}" || exit 1
command -v xcrun >/dev/null 2>&1 || exec "$here/skip-step.sh" "must-not-compile-ios: no xcrun, skipped"
cases=Tests/MustNotCompile
shadows=Backroom/Core/Shared/Unavailable.swift
sdk=$(xcrun --sdk iphonesimulator --show-sdk-path) || { echo "must-not-compile-ios: no iOS Simulator SDK"; exit 1; }
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
xcrun --sdk iphonesimulator swiftc -typecheck -swift-version 6 -sdk "$sdk" -target arm64-apple-ios26.0-simulator "$shadows" > "$tmpdir/clean.log" 2>&1 || {
  echo "must-not-compile-ios: $shadows does not typecheck against the iOS SDK:"; cat "$tmpdir/clean.log"; exit 1
}
bad=0
while IFS='	' read -r name want platform; do
  [ -n "$name" ] || continue
  [ "$platform" = release ] || [ "$platform" = core ] && continue
  xcrun --sdk iphonesimulator swiftc -typecheck -swift-version 6 -sdk "$sdk" -target arm64-apple-ios26.0-simulator "$shadows" "$cases/$name" > "$tmpdir/$name.log" 2>&1 && {
    echo "must-not-compile-ios: $name compiled against the iOS SDK; it must fail with: $want"; bad=1; continue
  }
  grep -F "$name:" "$tmpdir/$name.log" | grep -F "error: $want" >/dev/null || {
    echo "must-not-compile-ios: $name did not fail with: $want"; grep 'error:' "$tmpdir/$name.log" | head -3; bad=1
  }
done < "$cases/expected.tsv"
[ $bad = 0 ] || exit 1
echo "must-not-compile-ios: $(grep -cvE '	(release|core)$' "$cases/expected.tsv") snippets fail against the iOS SDK with their named errors"
