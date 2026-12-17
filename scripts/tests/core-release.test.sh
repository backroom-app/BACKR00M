#!/bin/zsh
here=${0:A:h}/..
command -v swift >/dev/null 2>&1 || exec $here/skip-step.sh "core-release test: no swift, skipped"
t=$(mktemp -d); trap 'rm -rf $t' EXIT
mkdir -p $t/Backroom/Core $t/Tests/MustNotCompile
print -r -- '// swift-tools-version: 6.2
import PackageDescription
let package = Package(name: "T", targets: [
    .target(name: "BackroomCore", path: "Backroom/Core"),
    .testTarget(name: "BackroomCoreTests", dependencies: ["BackroomCore"], path: "Tests/BackroomCoreTests"),
])' > $t/Package.swift
print -r -- '@available(*, unavailable, message: "use b") func a() {}
func b() {}' > $t/Backroom/Core/Rule.swift
print -r -- '#if !DEBUG
func use() { a() }
#endif' > $t/Tests/MustNotCompile/R.swift
print "R.swift\t'a()' is unavailable: use b\trelease" > $t/Tests/MustNotCompile/expected.tsv
AMR_GUARD_ROOT=$t sh $here/core-release.sh > $t/out 2>&1 || { echo "FAIL: a Release-only use of a stopped name was not proven:"; cat $t/out; exit 1 }
print -r -- '#if !DEBUG
func use() { b() }
#endif' > $t/Tests/MustNotCompile/R.swift
AMR_GUARD_ROOT=$t sh $here/core-release.sh > $t/out 2>&1 && { echo "FAIL: a Release snippet that compiles was accepted"; exit 1 }
print -r -- '#if !DEBUG
func broken() -> Int { "x" }
#endif' > $t/Backroom/Core/Broken.swift
AMR_GUARD_ROOT=$t sh $here/core-release.sh > $t/out 2>&1 && { echo "FAIL: Core code that breaks only in Release was accepted"; exit 1 }
grep -q 'does not build the way Release builds it' $t/out || { echo "FAIL: the Release build failure is not explained"; cat $t/out; exit 1 }
echo "core-release: ok"
