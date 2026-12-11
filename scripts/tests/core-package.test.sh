#!/bin/zsh
cd "${0:A:h}/../.."
command -v swift >/dev/null 2>&1 || exec scripts/skip-step.sh "core-package test: no swift, skipped"
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
mkdir -p $tmpdir/Backroom
mkdir -p $tmpdir/Backroom/Resources
cp Package.swift $tmpdir/ && cp -R Backroom/Core $tmpdir/Backroom/ && cp -R Tests $tmpdir/ && cp Backroom/Resources/PlaceNames.tsv $tmpdir/Backroom/Resources/ || exit 1
for module in SwiftUI UIKit Combine AVFoundation; do
  print -r -- "import $module" > $tmpdir/Backroom/Core/ZZProbe.swift
  AMR_GUARD_ROOT=$tmpdir scripts/core-package.sh >/dev/null 2>&1 && { print "core-package let a Core file import $module"; exit 1 }
done
rm $tmpdir/Backroom/Core/ZZProbe.swift
AMR_GUARD_ROOT=$tmpdir scripts/core-package.sh >/dev/null || { print "core-package failed on an unchanged copy of Core"; exit 1 }
print -r -- 'import Testing
struct ZZProbeTests {
  @Test func fails() { #expect(1 == 2, "a planted failing test") }
}' > $tmpdir/Tests/BackroomCoreTests/ZZProbeTests.swift
out=$(AMR_GUARD_ROOT=$tmpdir scripts/core-package.sh 2>&1) && { print "core-package passed with a failing Core test"; exit 1 }
[[ $out == *"a planted failing test"* ]] || { print -r -- "core-package did not show the failing test: $out"; exit 1 }
