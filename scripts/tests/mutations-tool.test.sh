#!/bin/zsh
cd "${0:A:h}/../.."
command -v swift >/dev/null 2>&1 || exec scripts/skip-step.sh "mutations-tool test: no swift, skipped"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
fail=0
mkdir -p $t/Backroom/Core $t/Tests/BackroomCoreTests
print -r -- '// swift-tools-version: 6.2
import PackageDescription
let package = Package(name: "Fixture", targets: [
  .target(name: "BackroomCore", path: "Backroom/Core"),
  .testTarget(name: "BackroomCoreTests", dependencies: ["BackroomCore"], path: "Tests/BackroomCoreTests"),
])' > $t/Package.swift
print -r -- 'func double(_ x: Int) -> Int { x * 2 }
func isAdult(_ age: Int) -> Bool { age >= 18 }' > $t/Backroom/Core/Rules.swift
print -r -- 'import Testing
@testable import BackroomCore
struct RulesTests {
  @Test func doubles() { #expect(double(3) == 6, "three doubles to six") }
  @Test func adults() { #expect(isAdult(30), "thirty is an adult") }
}' > $t/Tests/BackroomCoreTests/RulesTests.swift
row() { print -r -- "Backroom/Core/Rules.swift	$1	$2	RulesTests	$3" }
{ print -r -- "file	original	replacement	suite	why"; row 'x * 2' 'x * 3' 'doubling' } > $t/killed.tsv
out=$(MUTATIONS_ROOT=$t MUTATIONS_LIST=$t/killed.tsv zsh scripts/mutations.sh 2>&1) || { print -r -- "FAIL: a killed plant failed the run: $out"; fail=1 }
[[ $out == *"1 killed, 0 survived, 0 did not build, 0 stale"* ]] || { print -r -- "FAIL: a killed plant is not counted: $out"; fail=1 }
{ print -r -- "file	original	replacement	suite	why"; row 'x * 2' 'x * 3' 'doubling'; row 'age >= 18' 'age > 18' 'the edge age' } > $t/survivor.tsv
out=$(MUTATIONS_ROOT=$t MUTATIONS_LIST=$t/survivor.tsv zsh scripts/mutations.sh 2>&1) && { print -r -- "FAIL: a surviving plant passed the run: $out"; fail=1 }
[[ $out == *"SURVIVED RulesTests"*"the edge age"* && $out == *"1 killed, 1 survived, 0 did not build, 0 stale"* ]] || { print -r -- "FAIL: the survivor is not named: $out"; fail=1 }
{ print -r -- "file	original	replacement	suite	why"; row 'x * 2' 'x * )' 'a plant that does not build' } > $t/unbuilt.tsv
out=$(MUTATIONS_ROOT=$t MUTATIONS_LIST=$t/unbuilt.tsv zsh scripts/mutations.sh 2>&1) && { print -r -- "FAIL: a plant that does not build passed the run: $out"; fail=1 }
[[ $out == *"UNBUILT"*"a plant that does not build"* && $out == *"0 killed, 0 survived, 1 did not build, 0 stale"* ]] || { print -r -- "FAIL: a plant that does not build is counted as killed: $out"; fail=1 }
{ print -r -- "file	original	replacement	suite	why"; row 'x * 5' 'x * 3' 'gone code' } > $t/stale.tsv
out=$(MUTATIONS_ROOT=$t MUTATIONS_LIST=$t/stale.tsv zsh scripts/mutations.sh 2>&1) && { print -r -- "FAIL: a plant whose code is gone passed the run: $out"; fail=1 }
[[ $out == *"STALE (gone code)"* ]] || { print -r -- "FAIL: a stale plant is not named: $out"; fail=1 }
[[ $(<$t/Backroom/Core/Rules.swift) == *"x * 2"*"age >= 18"* ]] || { print "FAIL: the run changed the real files"; fail=1 }
[[ $fail -eq 0 ]] && print "mutations-tool: ok"
exit $fail
