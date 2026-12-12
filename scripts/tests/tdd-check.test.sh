#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
fail=0
g() { git -C $t -c user.name=t -c user.email=t@t -c commit.gpgsign=false "$@" >/dev/null 2>&1 }
lists=scripts/gate/portable.txt
since=
green=
check() { AMR_TDD_ROOT=$t AMR_GATE_LISTS=$lists AMR_TDD_SINCE=$since AMR_TDD_GREEN=$green AMR_TDD_BRANCH=${AMR_TDD_BRANCH:-} zsh $here/tdd-check.sh 2>&1 }
red() { AMR_TDD_ROOT=$t zsh $here/tdd-red.sh "$1" 2>&1 }
expect() {
  local want=$1 name=$2 code=$3 out=$4 must=$5
  if [[ $want == pass && $code -ne 0 ]] || [[ $want == fail && $code -eq 0 ]]; then
    print -r -- "FAIL: $name: expected $want, got exit $code: $out"; fail=1
  elif [[ -n $must && $out != *$must* ]]; then
    print -r -- "FAIL: $name: output lacks '$must': $out"; fail=1
  fi
}
newtest() {
  mkdir -p $t/scripts/tests $t/scripts/gate $t/src
  print -r -- "scripts/tests/$1.test.sh" >> $t/scripts/gate/${3:-portable}.txt
  print -r -- "#!/bin/zsh
grep -q $2 \${0:A:h}/../../src/code.txt || { echo 'code.txt lacks $2'; exit 1 }" > $t/scripts/tests/$1.test.sh
  chmod +x $t/scripts/tests/$1.test.sh
}

g init -q
mkdir -p $t/src && print old > $t/src/code.txt
g add -A && g commit -qm start
out=$(check); expect pass "first run" $? "$out"
[[ $(cat $t/.tdd/checked 2>/dev/null) == $(git -C $t rev-parse HEAD) ]] || { print "FAIL: first run did not set the marker to HEAD"; fail=1 }

newtest a fixed-a
out=$(red scripts/tests/a.test.sh); expect pass "red record for a failing test" $? "$out"
[[ -n $(print -r -- $t/.tdd/red/*.txt(N)) ]] || { print "FAIL: no red record written"; fail=1 }
cat $t/.tdd/red/*.txt(N) </dev/null | grep -q 'code.txt lacks fixed-a' || { print "FAIL: red record misses the failure output"; fail=1 }
cat $t/.tdd/red/*.txt(N) </dev/null | grep -q 'scripts/tests/a.test.sh' || { print "FAIL: red record misses the test path"; fail=1 }
print fixed-a > $t/src/code.txt
out=$(red scripts/tests/a.test.sh); expect fail "red refuses a proof while code other than the test differs from HEAD" $? "$out" "differ from HEAD"
g add -A && g commit -qm "fix a"
out=$(red scripts/tests/a.test.sh); expect fail "red refuses a passing test" $? "$out" "not red"
out=$(check); expect pass "test with matching red proof" $? "$out"
[[ $(cat $t/.tdd/checked 2>/dev/null) == $(git -C $t rev-parse HEAD) ]] || { print "FAIL: marker did not advance"; fail=1 }

newtest b fixed-b
print fixed-a fixed-b > $t/src/code.txt
g add -A && g commit -qm "b without proof"
nb=$(git -C $t rev-parse --short HEAD)
out=$(check); expect fail "test without red proof" $? "$out" "scripts/tests/b.test.sh"
[[ $out == *$nb* ]] || { print -r -- "FAIL: message does not name commit $nb: $out"; fail=1 }
[[ $(cat $t/.tdd/checked 2>/dev/null) != $(git -C $t rev-parse HEAD) ]] || { print "FAIL: marker advanced past a failure"; fail=1 }
g commit -q --amend -m "b without proof" -m "Test-edit: reworded only"
nb=$(git -C $t rev-parse --short HEAD)
out=$(check); expect pass "Test-edit trailer accepted" $? "$out" "tdd: $nb Test-edit: reworded only"
chmod -x $t/scripts/tests/b.test.sh; g add -A && g commit -qm "b mode only"
out=$(check); expect pass "mode-only change needs no red proof" $? "$out"

newtest c fixed-c
out=$(red scripts/tests/c.test.sh); expect pass "red record for c" $? "$out"
print -r -- "echo extra" >> $t/scripts/tests/c.test.sh
print fixed-a fixed-b fixed-c > $t/src/code.txt
g add -A && g commit -qm "c edited after proof"
out=$(check); expect fail "test edited after its red proof" $? "$out" "scripts/tests/c.test.sh"

g reset -q --hard HEAD~1
print fixed-a fixed-b > $t/src/code.txt
newtest d fixed-d
out=$(red scripts/tests/d.test.sh); expect pass "red record for d" $? "$out"
g add -A && g commit -qm "d proved red but never fixed"
out=$(check); expect fail "proved test still failing at HEAD" $? "$out" "scripts/tests/d.test.sh"

g reset -q --hard HEAD~1
newtest e fixed-e mac
out=$(red scripts/tests/e.test.sh); expect pass "red record for e" $? "$out"
g add -A && g commit -qm "e proved red, in the Mac list only"
lists="scripts/gate/portable.txt scripts/gate/mac.txt"
out=$(check); expect fail "a Mac-list test still failing is caught where the Mac list runs" $? "$out" "scripts/tests/e.test.sh"
lists=scripts/gate/portable.txt
out=$(check); expect pass "a Mac-list test is not run where only the portable list runs" $? "$out"

g reset -q --hard HEAD~1
base=$(git -C $t rev-parse HEAD)
newtest f fixed-f
print fixed-a fixed-b fixed-f > $t/src/code.txt
g add -A && g commit -qm "f without proof"
rm -f $t/.tdd/checked
out=$(check); expect pass "a clone with no marker only records where it starts" $? "$out"
rm -f $t/.tdd/checked
since=$base
out=$(check); expect fail "CI checks the pushed commits with no marker" $? "$out" "scripts/tests/f.test.sh"
print later > $t/src/later.txt
g add -A && g commit -qm "later change on top of f"
since=0000000000000000000000000000000000000000
out=$(check); expect fail "a new branch's first push checks every commit, not only its newest" $? "$out" "scripts/tests/f.test.sh"
g update-ref refs/remotes/origin/elsewhere HEAD~1
g update-ref refs/remotes/origin/mine HEAD
since=1111111111111111111111111111111111111111
out=$(AMR_TDD_BRANCH=mine check); expect pass "commits another remote branch already has are not checked again" $? "$out"
g update-ref -d refs/remotes/origin/elsewhere
out=$(AMR_TDD_BRANCH=mine check); expect fail "a push whose base is unknown checks every commit no other branch has" $? "$out" "scripts/tests/f.test.sh"
g update-ref -d refs/remotes/origin/mine
since=

g reset -q --hard $base
print -r -- '#!/bin/zsh
grep -q fixed-g ${0:A:h}/../../src/code.txt' > $t/scripts/tests/g.test.sh
out=$(red scripts/tests/g.test.sh); expect pass "red record for g" $? "$out"
print -r -- fixed-a fixed-b fixed-g > $t/src/code.txt
g add -A && g commit -qm "g fixed but its test is in no list"
since=$base
out=$(check); expect fail "a test in no step list never runs" $? "$out" "in no gate step list"
since=
mkdir -p $t/scripts/tests
print -r -- '#!/bin/zsh
scripts/guard-not-written-yet.sh || exit 1' > $t/scripts/tests/missing.test.sh
out=$(red scripts/tests/missing.test.sh); expect fail "red refuses a test that only fails because a script is missing" $? "$out" "not on a missing script"
rm $t/scripts/tests/missing.test.sh
print -r -- '#!/bin/zsh
if [[ 1 -eq 1 ]]; then
  print unfinished' > $t/scripts/tests/unparsed.test.sh
out=$(red scripts/tests/unparsed.test.sh); expect fail "red refuses a test that does not parse" $? "$out" "does not parse"
[[ -n $(grep -lE 'missing.test.sh|unparsed.test.sh' $t/.tdd/red/*.txt(N) </dev/null) ]] && { print "FAIL: a test that never reached its checks got a red record"; fail=1 }
rm -f $t/scripts/tests/unparsed.test.sh

g reset -q --hard $base
newtest k fixed-a
g add -A && g commit -qm "k pins what code.txt already does"
since=$base
out=$(check); expect pass "a commit that only adds a test for existing behavior needs no red proof" $? "$out" "changes tests and no code"
since=

g reset -q --hard $base
newtest h fixed-h
print fixed-a fixed-b fixed-h > $t/src/code.txt
g add -A && g commit -qm "h without proof, on a branch whose gate never passed"
g update-ref refs/remotes/origin/failed HEAD
print later > $t/src/later.txt
g add -A && g commit -qm "new branch from the failed one" -m "Not-a-bug: some owner words, a measure"
green=$base
since=0000000000000000000000000000000000000000
rm -f $t/.tdd/checked
out=$(AMR_TDD_BRANCH=mine check); expect fail "a commit that sits on a branch whose gate never passed is checked" $? "$out" "scripts/tests/h.test.sh"
[[ $out == *"Not-a-bug: some owner words"* ]] || { print -r -- "FAIL: a Not-a-bug trailer is not shown in the check's log: $out"; fail=1 }
green="$(git -C $t rev-parse HEAD~1) 1111111111111111111111111111111111111111"
out=$(AMR_TDD_BRANCH=mine check); expect pass "commits under a green gate head are not checked again, and an unknown green head is ignored" $? "$out"
green=
since=
g update-ref -d refs/remotes/origin/failed

g reset -q --hard $base
if command -v swift >/dev/null 2>&1; then
  print -r -- '// swift-tools-version: 6.2
import PackageDescription
let package = Package(name: "Fixture", targets: [
  .target(name: "BackroomCore", path: "Backroom/Core"),
  .testTarget(name: "BackroomCoreTests", dependencies: ["BackroomCore"], path: "Tests/BackroomCoreTests"),
])' > $t/Package.swift
  mkdir -p $t/Backroom/Core $t/Tests/BackroomCoreTests
  print -r -- 'func answer() -> Int { 41 }' > $t/Backroom/Core/Answer.swift
  print -r -- 'import Testing
@testable import BackroomCore
struct AnswerTests {
  @Test func answerIsFortyTwo() { #expect(answer() == 42) }
}' > $t/Tests/BackroomCoreTests/AnswerTests.swift
  g add Package.swift Backroom && g commit -qm "answer with its bug"
  out=$(red Tests/BackroomCoreTests/AnswerTests.swift); expect pass "red record for a failing Core test" $? "$out"
  cat $t/.tdd/red/*.txt(N) </dev/null | grep -q 'Tests/BackroomCoreTests/AnswerTests.swift' || { print "FAIL: red record misses the Core test path"; fail=1 }
  cat $t/.tdd/red/*.txt(N) </dev/null | grep -q 'answer() → 41' || { print "FAIL: red record misses the Core test's failure"; fail=1 }
  print -r -- 'func answer() -> Int { 42 }' > $t/Backroom/Core/Answer.swift
  g add -A && g commit -qm "answer fixed with a Core test"
  out=$(red Tests/BackroomCoreTests/AnswerTests.swift); expect fail "red refuses a passing Core test" $? "$out" "not red"
  since=$base
  out=$(check); expect pass "Core test with matching red proof" $? "$out"
  print -r -- 'import Testing
@testable import BackroomCore
struct AnswerTests {
  @Test func answerIsFortyTwo() { #expect(answer() == 42) }
  @Test func answerIsEven() { #expect(answer() % 2 == 0) }
}' > $t/Tests/BackroomCoreTests/AnswerTests.swift
  print -r -- 'func answer() -> Int { 40 + 2 }' > $t/Backroom/Core/Answer.swift
  g add -A && g commit -qm "Core test grown with a code change and no proof"
  out=$(check); expect fail "Core test changed without red proof" $? "$out" "Tests/BackroomCoreTests/AnswerTests.swift"
  print -r -- 'import Testing
struct Elsewhere {
  @Test func nothing() { #expect(Bool(false)) }
}' > $t/Tests/BackroomCoreTests/Misnamed.swift
  out=$(red Tests/BackroomCoreTests/Misnamed.swift); expect fail "red refuses a Core file whose suite is not named after it" $? "$out" "struct Misnamed"
  print -r -- 'import Testing
struct Passing {
  @Test func fine() { #expect(Bool(true)) }
}' > $t/Tests/BackroomCoreTests/Unmatched.swift
  out=$(cd $t && zsh $here/test-run.sh Tests/BackroomCoreTests/Unmatched.swift 2>&1); expect fail "a Core file whose suite runs no test fails its run" $? "$out" "no test ran"
  rm $t/Tests/BackroomCoreTests/Unmatched.swift $t/Tests/BackroomCoreTests/Misnamed.swift
  print -r -- 'import Testing
@testable import BackroomCore
struct UnbuiltTests {
  @Test func usesMissing() { #expect(notWrittenYet() == 1) }
}' > $t/Tests/BackroomCoreTests/UnbuiltTests.swift
  out=$(red Tests/BackroomCoreTests/UnbuiltTests.swift); expect fail "red refuses a Core test that does not compile" $? "$out" "must compile"
  [[ -n $(grep -l 'UnbuiltTests' $t/.tdd/red/*.txt(N) </dev/null) ]] && { print "FAIL: a test that does not compile got a red record"; fail=1 }
  rm $t/Tests/BackroomCoreTests/UnbuiltTests.swift
  since=
else
  $here/skip-step.sh "tdd-check test: no swift, Core test cases skipped" || fail=1
fi

[[ $fail -eq 0 ]] && echo "tdd-check: ok"
exit $fail
